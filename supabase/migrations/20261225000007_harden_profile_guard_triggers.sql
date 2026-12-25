-- =============================================================================
-- Smart Coaching Platform - Migration 0007 (CRITICAL SECURITY HARDENING)
-- Fix privilege-escalation guard triggers to be SECURITY INVOKER and inspect
-- both `request.jwt.claims` (JSON) and `request.jwt.claim.role` (legacy).
-- Previously, SECURITY DEFINER made `current_user` always equal 'postgres'
-- when `request.jwt.claim.role` was unset under `request.jwt.claims`.
-- =============================================================================

create or replace function public.is_trusted_backend_caller()
returns boolean
language plpgsql
stable
security invoker
set search_path = public
as $$
declare
  v_legacy_role text := coalesce(current_setting('request.jwt.claim.role', true), '');
  v_claims_raw text := coalesce(current_setting('request.jwt.claims', true), '');
  v_jwt_role text := '';
begin
  if v_legacy_role <> '' then
    v_jwt_role := v_legacy_role;
  elsif v_claims_raw <> '' then
    v_jwt_role := coalesce(v_claims_raw::jsonb ->> 'role', '');
  end if;

  if v_jwt_role = 'service_role' then
    return true;
  end if;

  -- Reject any authenticated/anon JWT or switched role immediately.
  if v_jwt_role in ('authenticated', 'anon') then
    return false;
  end if;

  -- Only direct SQL admin/migration sessions (SECURITY INVOKER preserves true current_user).
  return current_user in ('postgres', 'supabase_admin', 'service_role');
end;
$$;

create or replace function public.protect_profile_columns()
returns trigger
language plpgsql
security invoker
set search_path = public
as $$
begin
  new.email := lower(trim(new.email));

  if public.is_trusted_backend_caller() then
    return new;
  end if;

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

create or replace function public.protect_student_profile_columns()
returns trigger
language plpgsql
security invoker
set search_path = public
as $$
begin
  if public.is_trusted_backend_caller() or public.is_admin() then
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

create or replace function public.protect_teacher_profile_columns()
returns trigger
language plpgsql
security invoker
set search_path = public
as $$
begin
  if public.is_trusted_backend_caller() or public.is_admin() then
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

grant execute on function public.is_trusted_backend_caller() to authenticated;

