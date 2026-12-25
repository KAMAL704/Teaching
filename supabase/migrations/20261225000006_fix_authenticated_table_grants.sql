-- =============================================================================
-- Smart Coaching Platform - Migration 0006
-- Explicit Least-Privilege Table Grants for `authenticated` Role
-- (RLS + Triggers continue to enforce every row-level and column-level rule)
-- =============================================================================

-- Safety: ensure anon has no access and authenticated never has TRUNCATE
do $$
declare
  r record;
begin
  for r in
    select tablename from pg_tables where schemaname = 'public'
  loop
    execute format('revoke all on public.%I from anon', r.tablename);
    execute format('revoke truncate, references, trigger on public.%I from authenticated', r.tablename);
  end loop;
end $$;

-- User & Auth tables
grant select, update on public.profiles to authenticated;
grant select, insert, update on public.student_profiles to authenticated;
grant select, insert, update on public.teacher_profiles to authenticated;

-- Append-only / server-written tables (READ ONLY for clients; RLS restricts rows)
grant select on public.audit_logs to authenticated;
grant select on public.material_access_logs to authenticated;
grant select on public.payments to authenticated;
grant select on public.payment_transactions to authenticated;

-- Academic management
grant select, insert, update, delete on public.courses to authenticated;
grant select, insert, update, delete on public.subjects to authenticated;
grant select, insert, update, delete on public.chapters to authenticated;
grant select, insert, update, delete on public.batches to authenticated;
grant select, insert, update, delete on public.batch_students to authenticated;
grant select, insert, update, delete on public.teacher_assignments to authenticated;
grant select, insert, update, delete on public.course_enrollments to authenticated;

-- Live & recorded classes
grant select, insert, update, delete on public.live_classes to authenticated;
grant select, insert, update, delete on public.class_attendance to authenticated;
grant select, insert, update, delete on public.recorded_classes to authenticated;
grant select, insert, update, delete on public.video_watch_progress to authenticated;

-- Examinations (test_answer_keys stays staff-only via RLS!)
grant select, insert, update, delete on public.tests to authenticated;
grant select, insert, update, delete on public.test_questions to authenticated;
grant select, insert, update, delete on public.test_options to authenticated;
grant select, insert, update, delete on public.test_answer_keys to authenticated;
grant select, insert, update, delete on public.test_assignments to authenticated;
grant select, insert, update on public.test_attempts to authenticated;
grant select, insert, update on public.test_answers to authenticated;
grant select, insert, update, delete on public.test_results to authenticated;

-- Offline assignments
grant select, insert, update, delete on public.offline_assignments to authenticated;
grant select, insert, update on public.assignment_submissions to authenticated;
grant select, insert, update, delete on public.assignment_evaluations to authenticated;

-- Offline practice
grant select, insert, update, delete on public.practice_sets to authenticated;
grant select, insert, update, delete on public.practice_questions to authenticated;
grant select, insert, update on public.practice_attempts to authenticated;
grant select, insert, update, delete on public.practice_answers to authenticated;

-- Study materials & bookmarks
grant select, insert, update, delete on public.study_materials to authenticated;
grant select, insert, delete on public.material_bookmarks to authenticated;

-- Notifications & announcements
grant select, update on public.notifications to authenticated;
grant select, insert, update, delete on public.device_tokens to authenticated;
grant select, insert, update, delete on public.announcements to authenticated;

-- Finance config (Admin-only write via RLS)
grant select, insert, update, delete on public.fee_plans to authenticated;
grant select, insert, update, delete on public.coupons to authenticated;

-- System settings (Admin-only write via RLS; public flag controls read)
grant select, insert, update, delete on public.system_settings to authenticated;

-- Ensure authorization helper functions are executable by authenticated users
grant execute on function public.is_active_user() to authenticated;
grant execute on function public.current_user_role() to authenticated;
grant execute on function public.is_admin() to authenticated;
grant execute on function public.is_teacher() to authenticated;
grant execute on function public.is_student() to authenticated;
grant execute on function public.is_teacher_of_batch(uuid) to authenticated;
grant execute on function public.is_student_of_batch(uuid) to authenticated;
grant execute on function public.is_teacher_of_student(uuid) to authenticated;
grant execute on function public.is_enrolled_in_course(uuid) to authenticated;
grant execute on function public.can_access_live_class(uuid) to authenticated;
grant execute on function public.can_access_material(uuid) to authenticated;
grant execute on function public.can_access_test(uuid) to authenticated;
grant execute on function public.can_manage_test(uuid) to authenticated;

-- Also double-check future tables in public do NOT grant privileges to anon
alter default privileges in schema public revoke all on tables from anon;

