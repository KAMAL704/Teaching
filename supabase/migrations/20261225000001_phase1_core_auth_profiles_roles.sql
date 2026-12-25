-- =============================================================================
-- Smart Coaching Platform - Phase 1 Migration
-- Core Authentication, Profiles, Roles, Security Triggers, Audit Logs, and RLS
-- =============================================================================

-- Ensure required extensions exist
create extension if not exists "pgcrypto";

-- =============================================================================
-- 1. ENUMS
-- =============================================================================
do $$
begin
  if not exists (select 1 from pg_type where typname = 'user_role') then
    create type public.user_role as enum ('student', 'teacher', 'admin');
  end if;
end $$;

-- =============================================================================
-- 2. TABLES
-- =============================================================================

-- Core user profile linked 1:1 with auth.users
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null check (char_length(trim(full_name)) between 2 and 120),
  email text not null unique check (email = lower(email)),
  phone text check (phone is null or phone ~ '^\+?[0-9]{7,15}$'),
  role public.user_role not null default 'student',
  avatar_url text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

comment on table public.profiles is
  'Application user profiles linked 1:1 with auth.users. Role and account status are strictly protected against client-side privilege escalation.';

create index if not exists idx_profiles_role on public.profiles (role);
create index if not exists idx_profiles_is_active on public.profiles (is_active) where deleted_at is null;
create index if not exists idx_profiles_email on public.profiles (email);

-- Student-specific extension table
create table if not exists public.student_profiles (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  student_code text not null unique check (char_length(trim(student_code)) >= 4),
  guardian_name text check (guardian_name is null or char_length(trim(guardian_name)) <= 120),
  guardian_phone text check (guardian_phone is null or guardian_phone ~ '^\+?[0-9]{7,15}$'),
  academic_session text check (academic_session is null or char_length(trim(academic_session)) <= 32),
  enrollment_date date not null default current_date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

comment on table public.student_profiles is
  'Extended academic metadata for users with role = student.';

create index if not exists idx_student_profiles_academic_session
  on public.student_profiles (academic_session);

-- Teacher-specific extension table
create table if not exists public.teacher_profiles (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  employee_code text not null unique check (char_length(trim(employee_code)) >= 4),
  qualification text check (qualification is null or char_length(trim(qualification)) <= 200),
  specialization text check (specialization is null or char_length(trim(specialization)) <= 200),
  joining_date date not null default current_date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

comment on table public.teacher_profiles is
  'Extended employment metadata for users with role = teacher.';

-- Immutable security and administration audit log
create table if not exists public.audit_logs (
  id uuid primary key default gen_random_uuid(),
  actor_id uuid references auth.users(id) on delete set null,
  action text not null check (char_length(trim(action)) > 0),
  table_name text not null,
  record_id uuid,
  old_data jsonb,
  new_data jsonb,
  ip_address text,
  user_agent text,
  created_at timestamptz not null default now()
);

comment on table public.audit_logs is
  'Append-only audit trail for security-sensitive actions (role changes, account suspension, profile administration).';

create index if not exists idx_audit_logs_actor_id on public.audit_logs (actor_id);
create index if not exists idx_audit_logs_table_record on public.audit_logs (table_name, record_id);
create index if not exists idx_audit_logs_created_at on public.audit_logs (created_at desc);

-- Sequence helpers for deterministic human-readable codes
create sequence if not exists public.student_code_seq start with 1001 increment by 1;
create sequence if not exists public.teacher_code_seq start with 101 increment by 1;

-- =============================================================================
-- 3. UTILITY & AUTHORIZATION FUNCTIONS
-- =============================================================================

create or replace function public.handle_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

-- Returns true if the calling JWT belongs to an active, non-deleted user.
create or replace function public.is_active_user()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.profiles p
    where p.id = auth.uid()
      and p.is_active = true
      and p.deleted_at is null
  );
$$;

-- Returns the active user's role, or NULL if unauthenticated or inactive.
create or replace function public.current_user_role()
returns public.user_role
language sql
stable
security definer
set search_path = public
as $$
  select p.role
  from public.profiles p
  where p.id = auth.uid()
    and p.is_active = true
    and p.deleted_at is null
  limit 1;
$$;

-- Returns true if the calling user is an active admin.
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.profiles p
    where p.id = auth.uid()
      and p.role = 'admin'
      and p.is_active = true
      and p.deleted_at is null
  );
$$;

-- Returns true if the calling user is an active teacher.
create or replace function public.is_teacher()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.profiles p
    where p.id = auth.uid()
      and p.role = 'teacher'
      and p.is_active = true
      and p.deleted_at is null
  );
$$;

-- Returns true if the calling user is an active student.
create or replace function public.is_student()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.profiles p
    where p.id = auth.uid()
      and p.role = 'student'
      and p.is_active = true
      and p.deleted_at is null
  );
$$;

-- Generate unique human-readable codes
create or replace function public.generate_student_code()
returns text
language sql
as $$
  select 'STU-' || to_char(now(), 'YYYY') || '-' || lpad(nextval('public.student_code_seq')::text, 5, '0');
$$;

create or replace function public.generate_teacher_code()
returns text
language sql
as $$
  select 'TCH-' || to_char(now(), 'YYYY') || '-' || lpad(nextval('public.teacher_code_seq')::text, 4, '0');
$$;

-- =============================================================================
-- 4. SECURITY TRIGGERS
-- =============================================================================

-- Keep updated_at current
drop trigger if exists trg_profiles_updated_at on public.profiles;
create trigger trg_profiles_updated_at
  before update on public.profiles
  for each row execute function public.handle_updated_at();

drop trigger if exists trg_student_profiles_updated_at on public.student_profiles;
create trigger trg_student_profiles_updated_at
  before update on public.student_profiles
  for each row execute function public.handle_updated_at();

drop trigger if exists trg_teacher_profiles_updated_at on public.teacher_profiles;
create trigger trg_teacher_profiles_updated_at
  before update on public.teacher_profiles
  for each row execute function public.handle_updated_at();

-- Automatically provision a student profile on auth.users insert.
-- SECURITY: Always forces role = 'student'. NEVER trusts client-supplied metadata for roles.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_full_name text;
  v_email text;
  v_phone text;
  v_session text;
begin
  v_email := lower(coalesce(new.email, ''));
  if v_email = '' then
    raise exception 'User email is required to create a profile';
  end if;

  v_full_name := trim(coalesce(new.raw_user_meta_data->>'full_name', split_part(v_email, '@', 1)));
  if char_length(v_full_name) < 2 then
    v_full_name := 'Student User';
  end if;
  if char_length(v_full_name) > 120 then
    v_full_name := left(v_full_name, 120);
  end if;

  v_phone := nullif(trim(coalesce(new.phone, new.raw_user_meta_data->>'phone', '')), '');
  if v_phone is not null and v_phone !~ '^\+?[0-9]{7,15}$' then
    v_phone := null;
  end if;

  v_session := to_char(now(), 'YYYY') || '-' || (extract(year from now())::int + 1)::text;

  insert into public.profiles (id, full_name, email, phone, role, is_active)
  values (new.id, v_full_name, v_email, v_phone, 'student', true)
  on conflict (id) do nothing;

  insert into public.student_profiles (user_id, student_code, academic_session)
  values (new.id, public.generate_student_code(), v_session)
  on conflict (user_id) do nothing;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Prevent privilege escalation & unauthorized field edits on public.profiles
create or replace function public.protect_profile_columns()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_jwt_role text := coalesce(current_setting('request.jwt.claim.role', true), '');
  v_is_trusted_backend boolean := (
    v_jwt_role = 'service_role'
    or (v_jwt_role = '' and current_user in ('postgres', 'supabase_admin'))
  );
begin
  -- Always normalize email
  new.email := lower(trim(new.email));

  -- Trusted backend (Edge Functions with service_role, migrations, SQL admin)
  if v_is_trusted_backend then
    return new;
  end if;

  -- Active admins may modify allowed administrative columns, except changing their own role/active status
  if public.is_admin() then
    if new.id is distinct from old.id then
      raise exception 'Profile ID cannot be changed';
    end if;
    if new.email is distinct from old.email then
      raise exception 'Email must be changed through Supabase Auth';
    end if;
    if new.created_at is distinct from old.created_at then
      raise exception 'created_at cannot be modified';
    end if;
    if old.id = auth.uid() and (new.role is distinct from old.role or new.is_active is distinct from old.is_active) then
      raise exception 'Admins cannot change their own role or deactivate themselves';
    end if;
    return new;
  end if;

  -- All other authenticated users (students, teachers) can ONLY edit safe self-profile fields
  if new.id is distinct from old.id then
    raise exception 'Profile ID cannot be changed';
  end if;
  if new.role is distinct from old.role then
    raise exception 'Unauthorized: role cannot be changed by user';
  end if;
  if new.is_active is distinct from old.is_active then
    raise exception 'Unauthorized: account status cannot be changed by user';
  end if;
  if new.email is distinct from old.email then
    raise exception 'Email must be changed through Supabase Auth';
  end if;
  if new.deleted_at is distinct from old.deleted_at then
    raise exception 'Unauthorized: deleted_at cannot be changed by user';
  end if;
  if new.created_at is distinct from old.created_at then
    raise exception 'created_at cannot be modified';
  end if;

  return new;
end;
$$;

drop trigger if exists trg_profiles_protect_columns on public.profiles;
create trigger trg_profiles_protect_columns
  before update on public.profiles
  for each row execute function public.protect_profile_columns();

-- Prevent students from modifying administrative student_profiles columns
create or replace function public.protect_student_profile_columns()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_jwt_role text := coalesce(current_setting('request.jwt.claim.role', true), '');
  v_is_trusted_backend boolean := (
    v_jwt_role = 'service_role'
    or (v_jwt_role = '' and current_user in ('postgres', 'supabase_admin'))
  );
begin
  if v_is_trusted_backend or public.is_admin() then
    return new;
  end if;

  if new.user_id is distinct from old.user_id
     or new.student_code is distinct from old.student_code
     or new.academic_session is distinct from old.academic_session
     or new.enrollment_date is distinct from old.enrollment_date
     or new.created_at is distinct from old.created_at then
    raise exception 'Unauthorized: only guardian details can be updated by student';
  end if;

  return new;
end;
$$;

drop trigger if exists trg_student_profiles_protect_columns on public.student_profiles;
create trigger trg_student_profiles_protect_columns
  before update on public.student_profiles
  for each row execute function public.protect_student_profile_columns();

-- Prevent teachers from modifying administrative teacher_profiles columns
create or replace function public.protect_teacher_profile_columns()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_jwt_role text := coalesce(current_setting('request.jwt.claim.role', true), '');
  v_is_trusted_backend boolean := (
    v_jwt_role = 'service_role'
    or (v_jwt_role = '' and current_user in ('postgres', 'supabase_admin'))
  );
begin
  if v_is_trusted_backend or public.is_admin() then
    return new;
  end if;

  if new.user_id is distinct from old.user_id
     or new.employee_code is distinct from old.employee_code
     or new.joining_date is distinct from old.joining_date
     or new.created_at is distinct from old.created_at then
    raise exception 'Unauthorized: administrative teacher fields cannot be modified';
  end if;

  return new;
end;
$$;

drop trigger if exists trg_teacher_profiles_protect_columns on public.teacher_profiles;
create trigger trg_teacher_profiles_protect_columns
  before update on public.teacher_profiles
  for each row execute function public.protect_teacher_profile_columns();

-- Audit security-sensitive changes to public.profiles
create or replace function public.audit_profile_changes()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if tg_op = 'INSERT' then
    insert into public.audit_logs (actor_id, action, table_name, record_id, new_data)
    values (
      auth.uid(),
      'profile.created',
      'profiles',
      new.id,
      jsonb_build_object(
        'email', new.email,
        'role', new.role,
        'is_active', new.is_active
      )
    );
    return new;
  elsif tg_op = 'UPDATE' then
    if new.role is distinct from old.role
       or new.is_active is distinct from old.is_active
       or new.deleted_at is distinct from old.deleted_at then
      insert into public.audit_logs (actor_id, action, table_name, record_id, old_data, new_data)
      values (
        auth.uid(),
        case
          when new.role is distinct from old.role then 'profile.role_changed'
          when new.deleted_at is distinct from old.deleted_at then 'profile.soft_deleted'
          else 'profile.status_changed'
        end,
        'profiles',
        new.id,
        jsonb_build_object(
          'role', old.role,
          'is_active', old.is_active,
          'deleted_at', old.deleted_at
        ),
        jsonb_build_object(
          'role', new.role,
          'is_active', new.is_active,
          'deleted_at', new.deleted_at
        )
      );
    end if;
    return new;
  end if;
  return null;
end;
$$;

drop trigger if exists trg_profiles_audit on public.profiles;
create trigger trg_profiles_audit
  after insert or update on public.profiles
  for each row execute function public.audit_profile_changes();

-- =============================================================================
-- 5. ROW LEVEL SECURITY (RLS)
-- =============================================================================

alter table public.profiles enable row level security;
alter table public.student_profiles enable row level security;
alter table public.teacher_profiles enable row level security;
alter table public.audit_logs enable row level security;

-- Force RLS even for table owners where appropriate (except definer functions/service_role)
alter table public.profiles force row level security;
alter table public.student_profiles force row level security;
alter table public.teacher_profiles force row level security;
alter table public.audit_logs force row level security;

-- ---------- profiles policies ----------
-- Users can read their own profile (even if suspended, so the app can render the
-- "Account Suspended" screen and sign them out cleanly). Admins can read all.
drop policy if exists "profiles_select_own_or_admin" on public.profiles;
create policy "profiles_select_own_or_admin"
  on public.profiles for select
  to authenticated
  using (id = auth.uid() or public.is_admin());

-- Active users can update their own safe columns (trigger enforces column allowlist).
-- Admins can update any profile (trigger enforces safety rules).
drop policy if exists "profiles_update_own_active_or_admin" on public.profiles;
create policy "profiles_update_own_active_or_admin"
  on public.profiles for update
  to authenticated
  using (
    (id = auth.uid() and public.is_active_user())
    or public.is_admin()
  )
  with check (
    (id = auth.uid() and public.is_active_user())
    or public.is_admin()
  );

-- No client INSERT policy (profiles are created exclusively by auth trigger or service_role).
-- No client DELETE policy (accounts are soft-deleted/deactivated by admin Edge Functions).

-- ---------- student_profiles policies ----------
drop policy if exists "student_profiles_select_own_or_admin" on public.student_profiles;
create policy "student_profiles_select_own_or_admin"
  on public.student_profiles for select
  to authenticated
  using (
    (user_id = auth.uid() and public.is_active_user())
    or public.is_admin()
  );

drop policy if exists "student_profiles_insert_admin" on public.student_profiles;
create policy "student_profiles_insert_admin"
  on public.student_profiles for insert
  to authenticated
  with check (public.is_admin());

drop policy if exists "student_profiles_update_own_active_or_admin" on public.student_profiles;
create policy "student_profiles_update_own_active_or_admin"
  on public.student_profiles for update
  to authenticated
  using (
    (user_id = auth.uid() and public.is_active_user())
    or public.is_admin()
  )
  with check (
    (user_id = auth.uid() and public.is_active_user())
    or public.is_admin()
  );

-- ---------- teacher_profiles policies ----------
drop policy if exists "teacher_profiles_select_own_or_admin" on public.teacher_profiles;
create policy "teacher_profiles_select_own_or_admin"
  on public.teacher_profiles for select
  to authenticated
  using (
    (user_id = auth.uid() and public.is_active_user())
    or public.is_admin()
  );

drop policy if exists "teacher_profiles_insert_admin" on public.teacher_profiles;
create policy "teacher_profiles_insert_admin"
  on public.teacher_profiles for insert
  to authenticated
  with check (public.is_admin());

drop policy if exists "teacher_profiles_update_own_active_or_admin" on public.teacher_profiles;
create policy "teacher_profiles_update_own_active_or_admin"
  on public.teacher_profiles for update
  to authenticated
  using (
    (user_id = auth.uid() and public.is_active_user())
    or public.is_admin()
  )
  with check (
    (user_id = auth.uid() and public.is_active_user())
    or public.is_admin()
  );

-- ---------- audit_logs policies ----------
drop policy if exists "audit_logs_select_admin" on public.audit_logs;
create policy "audit_logs_select_admin"
  on public.audit_logs for select
  to authenticated
  using (public.is_admin());

-- No client INSERT, UPDATE, or DELETE policies on audit_logs (immutable append-only via triggers/service_role).

-- Revoke broad anonymous access explicitly
revoke all on public.profiles from anon;
revoke all on public.student_profiles from anon;
revoke all on public.teacher_profiles from anon;
revoke all on public.audit_logs from anon;
revoke execute on function public.generate_student_code() from anon, authenticated;
revoke execute on function public.generate_teacher_code() from anon, authenticated;

