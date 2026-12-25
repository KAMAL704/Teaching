-- =============================================================================
-- Smart Coaching Platform - Phase 1 Automated RLS & Security Tests (pgTAP)
-- Run with: supabase test db
-- =============================================================================

begin;
select plan(12);

-- Seed test auth users (trigger automatically provisions profiles & student_profiles)
insert into auth.users (id, email, raw_user_meta_data, aud, role, created_at, updated_at)
values
  (
    '11111111-1111-4111-8111-111111111111',
    'student1@test.smartcoaching.dev',
    '{"full_name":"Student One","role":"admin"}'::jsonb, -- Attempted privilege escalation!
    'authenticated',
    'authenticated',
    now(),
    now()
  ),
  (
    '22222222-2222-4222-8222-222222222222',
    'student2@test.smartcoaching.dev',
    '{"full_name":"Student Two"}'::jsonb,
    'authenticated',
    'authenticated',
    now(),
    now()
  ),
  (
    '33333333-3333-4333-8333-333333333333',
    'teacher1@test.smartcoaching.dev',
    '{"full_name":"Teacher One"}'::jsonb,
    'authenticated',
    'authenticated',
    now(),
    now()
  ),
  (
    '44444444-4444-4444-8444-444444444444',
    'admin1@test.smartcoaching.dev',
    '{"full_name":"Admin One"}'::jsonb,
    'authenticated',
    'authenticated',
    now(),
    now()
  ),
  (
    '55555555-5555-4555-8555-555555555555',
    'suspended@test.smartcoaching.dev',
    '{"full_name":"Suspended Student"}'::jsonb,
    'authenticated',
    'authenticated',
    now(),
    now()
  );

-- Promote teacher, admin, and suspend test account as trusted postgres owner
update public.profiles set role = 'teacher' where id = '33333333-3333-4333-8333-333333333333';
insert into public.teacher_profiles (user_id, employee_code)
values ('33333333-3333-4333-8333-333333333333', 'TCH-TEST-0001');

update public.profiles set role = 'admin' where id = '44444444-4444-4444-8444-444444444444';
update public.profiles set is_active = false where id = '55555555-5555-4555-8555-555555555555';

-- Test 1: Signup trigger ignores client-supplied role='admin' metadata
select is(
  (select role::text from public.profiles where id = '11111111-1111-4111-8111-111111111111'),
  'student',
  'Signup trigger forces student role even when metadata requests admin'
);

-- Test 2: Signup trigger provisions student_profiles row automatically
select is(
  (select count(*)::int from public.student_profiles where user_id = '11111111-1111-4111-8111-111111111111'),
  1,
  'Signup trigger automatically creates student_profiles row'
);

-- Switch to Student 1
set local role authenticated;
set local request.jwt.claims = '{"sub":"11111111-1111-4111-8111-111111111111","role":"authenticated"}';

-- Test 3: Student can read only their own profile
select is(
  (select count(*)::int from public.profiles),
  1,
  'Student can only see their own profile row'
);

-- Test 4: Student cannot self-promote to admin
select throws_ok(
  $$update public.profiles set role = 'admin' where id = '11111111-1111-4111-8111-111111111111'$$,
  'Unauthorized: role cannot be changed by user',
  'Student cannot escalate own role to admin'
);

-- Test 5: Student cannot modify own is_active status
select throws_ok(
  $$update public.profiles set is_active = false where id = '11111111-1111-4111-8111-111111111111'$$,
  'Unauthorized: account status cannot be changed by user',
  'Student cannot modify own account active status'
);

-- Test 6: Student can update own safe field (full_name)
select lives_ok(
  $$update public.profiles set full_name = 'Student One Updated' where id = '11111111-1111-4111-8111-111111111111'$$,
  'Active student can update their own full_name'
);

-- Test 7: Student cannot read audit logs
select is(
  (select count(*)::int from public.audit_logs),
  0,
  'Student cannot read audit_logs'
);

-- Switch to Teacher 1
set local request.jwt.claims = '{"sub":"33333333-3333-4333-8333-333333333333","role":"authenticated"}';

-- Test 8: Teacher cannot promote self to admin
select throws_ok(
  $$update public.profiles set role = 'admin' where id = '33333333-3333-4333-8333-333333333333'$$,
  'Unauthorized: role cannot be changed by user',
  'Teacher cannot escalate own role to admin'
);

-- Switch to Suspended Student
set local request.jwt.claims = '{"sub":"55555555-5555-4555-8555-555555555555","role":"authenticated"}';

-- Test 9: Suspended user cannot read student_profiles
select is(
  (select count(*)::int from public.student_profiles),
  0,
  'Suspended user cannot access student_profiles'
);

-- Test 10: Suspended user still reads own profiles row so UI can display suspension notice
select is(
  (select is_active from public.profiles where id = '55555555-5555-4555-8555-555555555555'),
  false,
  'Suspended user can read own profile status to render suspension notice'
);

-- Switch to Admin 1
set local request.jwt.claims = '{"sub":"44444444-4444-4444-8444-444444444444","role":"authenticated"}';

-- Test 11: Admin can read all 5 seeded profiles
select is(
  (select count(*)::int from public.profiles),
  5,
  'Admin can read all user profiles'
);

-- Test 12: Admin can read audit logs
select ok(
  (select count(*) from public.audit_logs) >= 5,
  'Admin can read audit_logs containing profile creation and change records'
);

select * from finish();
rollback;

