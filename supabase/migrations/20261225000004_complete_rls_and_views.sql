-- =============================================================================
-- Smart Coaching Platform - Complete Row Level Security & Authorization Helpers
-- Enables + Forces RLS on every platform table and prevents cross-batch access
-- =============================================================================

-- =============================================================================
-- 1. REUSABLE AUTHORIZATION HELPERS (SECURITY DEFINER, search_path = public)
-- =============================================================================

create or replace function public.is_teacher_of_batch(p_batch_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.teacher_assignments ta
    join public.profiles p on p.id = ta.teacher_id
    where ta.teacher_id = auth.uid()
      and ta.batch_id = p_batch_id
      and ta.is_active = true
      and p.role = 'teacher'
      and p.is_active = true
      and p.deleted_at is null
  );
$$;

create or replace function public.is_student_of_batch(p_batch_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.batch_students bs
    join public.profiles p on p.id = bs.student_id
    where bs.student_id = auth.uid()
      and bs.batch_id = p_batch_id
      and bs.is_active = true
      and p.role = 'student'
      and p.is_active = true
      and p.deleted_at is null
  );
$$;

create or replace function public.is_teacher_of_student(p_student_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.teacher_assignments ta
    join public.batch_students bs on bs.batch_id = ta.batch_id
    where ta.teacher_id = auth.uid()
      and bs.student_id = p_student_id
      and ta.is_active = true
      and bs.is_active = true
      and public.is_teacher()
  );
$$;

create or replace function public.is_enrolled_in_course(p_course_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.course_enrollments ce
    where ce.student_id = auth.uid()
      and ce.course_id = p_course_id
      and ce.is_active = true
      and (ce.expires_at is null or ce.expires_at > now())
      and public.is_active_user()
  );
$$;

create or replace function public.can_access_live_class(p_class_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.live_classes lc
    where lc.id = p_class_id
      and lc.deleted_at is null
      and (
        public.is_admin()
        or (lc.teacher_id = auth.uid() and public.is_teacher())
        or public.is_teacher_of_batch(lc.batch_id)
        or public.is_student_of_batch(lc.batch_id)
      )
  );
$$;

create or replace function public.can_access_material(p_material_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.study_materials sm
    where sm.id = p_material_id
      and sm.deleted_at is null
      and (
        public.is_admin()
        or (sm.uploaded_by = auth.uid() and public.is_active_user())
        or (sm.batch_id is not null and public.is_teacher_of_batch(sm.batch_id))
        or (
          sm.is_published = true
          and sm.approval_status = 'approved'
          and (sm.publish_at is null or sm.publish_at <= now())
          and (
            (sm.batch_id is not null and public.is_student_of_batch(sm.batch_id))
            or (sm.batch_id is null and public.is_enrolled_in_course(sm.course_id))
          )
        )
      )
  );
$$;

create or replace function public.can_access_test(p_test_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.tests t
    where t.id = p_test_id
      and t.deleted_at is null
      and (
        public.is_admin()
        or (t.created_by = auth.uid() and public.is_teacher())
        or (
          t.is_published = true
          and public.is_active_user()
          and exists (
            select 1
            from public.test_assignments ta
            where ta.test_id = t.id
              and (
                ta.student_id = auth.uid()
                or (ta.batch_id is not null and (
                  public.is_student_of_batch(ta.batch_id)
                  or public.is_teacher_of_batch(ta.batch_id)
                ))
              )
          )
        )
      )
  );
$$;

create or replace function public.can_manage_test(p_test_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.tests t
    where t.id = p_test_id
      and t.deleted_at is null
      and (
        public.is_admin()
        or (t.created_by = auth.uid() and public.is_teacher())
      )
  );
$$;

-- =============================================================================
-- 2. ENABLE & FORCE RLS ON ALL NEW TABLES + REVOKE ANON
-- =============================================================================
do $$
declare
  t text;
  tables text[] := array[
    'courses','subjects','chapters','batches','batch_students','teacher_assignments',
    'course_enrollments','live_classes','class_attendance','recorded_classes',
    'video_watch_progress','tests','test_questions','test_options','test_answer_keys',
    'test_assignments','test_attempts','test_answers','test_results',
    'offline_assignments','assignment_submissions','assignment_evaluations',
    'practice_sets','practice_questions','practice_attempts','practice_answers',
    'study_materials','material_access_logs','material_bookmarks',
    'notifications','device_tokens','announcements',
    'fee_plans','coupons','payments','payment_transactions','system_settings'
  ];
begin
  foreach t in array tables loop
    execute format('alter table public.%I enable row level security', t);
    execute format('alter table public.%I force row level security', t);
    execute format('revoke all on public.%I from anon', t);
  end loop;
end $$;

-- =============================================================================
-- 3. EXTEND PHASE 1 PROFILE SELECT POLICY FOR ASSIGNED TEACHERS
--    Teachers can view students ONLY inside their assigned batches.
-- =============================================================================
drop policy if exists "profiles_select_own_or_admin" on public.profiles;
create policy "profiles_select_own_teacher_batch_or_admin"
  on public.profiles for select
  to authenticated
  using (
    id = auth.uid()
    or public.is_admin()
    or public.is_teacher_of_student(id)
  );

drop policy if exists "student_profiles_select_own_or_admin" on public.student_profiles;
create policy "student_profiles_select_own_teacher_or_admin"
  on public.student_profiles for select
  to authenticated
  using (
    (user_id = auth.uid() and public.is_active_user())
    or public.is_admin()
    or public.is_teacher_of_student(user_id)
  );

-- =============================================================================
-- 4. ACADEMIC POLICIES
-- =============================================================================

-- courses
create policy "courses_select_authorized" on public.courses for select to authenticated
  using (
    deleted_at is null and (
      public.is_admin()
      or public.is_teacher()
      or (is_published = true and is_archived = false and public.is_active_user())
      or public.is_enrolled_in_course(id)
    )
  );
create policy "courses_admin_all" on public.courses for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- subjects
create policy "subjects_select_authorized" on public.subjects for select to authenticated
  using (deleted_at is null and public.is_active_user());
create policy "subjects_admin_all" on public.subjects for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- chapters
create policy "chapters_select_authorized" on public.chapters for select to authenticated
  using (deleted_at is null and public.is_active_user());
create policy "chapters_admin_all" on public.chapters for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- batches
create policy "batches_select_authorized" on public.batches for select to authenticated
  using (
    deleted_at is null and (
      public.is_admin()
      or public.is_teacher_of_batch(id)
      or public.is_student_of_batch(id)
    )
  );
create policy "batches_admin_all" on public.batches for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- batch_students
create policy "batch_students_select_authorized" on public.batch_students for select to authenticated
  using (
    public.is_admin()
    or (student_id = auth.uid() and public.is_active_user())
    or public.is_teacher_of_batch(batch_id)
  );
create policy "batch_students_admin_all" on public.batch_students for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- teacher_assignments
create policy "teacher_assignments_select_authorized" on public.teacher_assignments for select to authenticated
  using (
    public.is_admin()
    or (teacher_id = auth.uid() and public.is_active_user())
    or public.is_student_of_batch(batch_id)
  );
create policy "teacher_assignments_admin_all" on public.teacher_assignments for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- course_enrollments
create policy "course_enrollments_select_own_or_admin" on public.course_enrollments for select to authenticated
  using (
    public.is_admin()
    or (student_id = auth.uid() and public.is_active_user())
  );
create policy "course_enrollments_admin_all" on public.course_enrollments for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- =============================================================================
-- 5. LIVE & RECORDED CLASSES POLICIES
-- =============================================================================

create policy "live_classes_select" on public.live_classes for select to authenticated
  using (public.can_access_live_class(id));
create policy "live_classes_insert_teacher_admin" on public.live_classes for insert to authenticated
  with check (
    public.is_admin()
    or (teacher_id = auth.uid() and public.is_teacher_of_batch(batch_id))
  );
create policy "live_classes_update_teacher_admin" on public.live_classes for update to authenticated
  using (public.is_admin() or (teacher_id = auth.uid() and public.is_teacher_of_batch(batch_id)))
  with check (public.is_admin() or (teacher_id = auth.uid() and public.is_teacher_of_batch(batch_id)));
create policy "live_classes_delete_admin" on public.live_classes for delete to authenticated
  using (public.is_admin());

create policy "class_attendance_select" on public.class_attendance for select to authenticated
  using (
    public.is_admin()
    or (student_id = auth.uid() and public.is_active_user())
    or exists (
      select 1 from public.live_classes lc
      where lc.id = live_class_id and public.is_teacher_of_batch(lc.batch_id)
    )
  );
create policy "class_attendance_manage_teacher_admin" on public.class_attendance for all to authenticated
  using (
    public.is_admin()
    or exists (
      select 1 from public.live_classes lc
      where lc.id = live_class_id and public.is_teacher_of_batch(lc.batch_id)
    )
  )
  with check (
    public.is_admin()
    or exists (
      select 1 from public.live_classes lc
      where lc.id = live_class_id and public.is_teacher_of_batch(lc.batch_id)
    )
  );

create policy "recorded_classes_select" on public.recorded_classes for select to authenticated
  using (
    deleted_at is null and (
      public.is_admin()
      or (teacher_id = auth.uid() and public.is_teacher())
      or public.is_teacher_of_batch(batch_id)
      or (
        is_published = true
        and approval_status = 'approved'
        and (publish_at is null or publish_at <= now())
        and (expires_at is null or expires_at > now())
        and public.is_student_of_batch(batch_id)
      )
    )
  );
create policy "recorded_classes_insert_teacher_admin" on public.recorded_classes for insert to authenticated
  with check (public.is_admin() or (teacher_id = auth.uid() and public.is_teacher_of_batch(batch_id)));
create policy "recorded_classes_update_teacher_admin" on public.recorded_classes for update to authenticated
  using (public.is_admin() or (teacher_id = auth.uid() and public.is_teacher_of_batch(batch_id)))
  with check (public.is_admin() or (teacher_id = auth.uid() and public.is_teacher_of_batch(batch_id)));
create policy "recorded_classes_delete_admin" on public.recorded_classes for delete to authenticated
  using (public.is_admin());

create policy "video_watch_progress_own_or_staff" on public.video_watch_progress for select to authenticated
  using (
    public.is_admin()
    or (student_id = auth.uid() and public.is_active_user())
    or exists (
      select 1 from public.recorded_classes rc
      where rc.id = recorded_class_id and public.is_teacher_of_batch(rc.batch_id)
    )
  );
create policy "video_watch_progress_student_upsert" on public.video_watch_progress for insert to authenticated
  with check (student_id = auth.uid() and public.is_student());
create policy "video_watch_progress_student_update" on public.video_watch_progress for update to authenticated
  using (student_id = auth.uid() and public.is_student())
  with check (student_id = auth.uid() and public.is_student());

-- =============================================================================
-- 6. EXAMINATION POLICIES (answer keys strictly isolated from students!)
-- =============================================================================

create policy "tests_select" on public.tests for select to authenticated
  using (public.can_access_test(id));
create policy "tests_insert_staff" on public.tests for insert to authenticated
  with check (public.is_admin() or (created_by = auth.uid() and public.is_teacher()));
create policy "tests_update_staff" on public.tests for update to authenticated
  using (public.can_manage_test(id)) with check (public.can_manage_test(id));
create policy "tests_delete_admin" on public.tests for delete to authenticated
  using (public.is_admin());

create policy "test_questions_select" on public.test_questions for select to authenticated
  using (public.can_access_test(test_id));
create policy "test_questions_manage_staff" on public.test_questions for all to authenticated
  using (public.can_manage_test(test_id)) with check (public.can_manage_test(test_id));

create policy "test_options_select" on public.test_options for select to authenticated
  using (exists (select 1 from public.test_questions q where q.id = question_id and public.can_access_test(q.test_id)));
create policy "test_options_manage_staff" on public.test_options for all to authenticated
  using (exists (select 1 from public.test_questions q where q.id = question_id and public.can_manage_test(q.test_id)))
  with check (exists (select 1 from public.test_questions q where q.id = question_id and public.can_manage_test(q.test_id)));

-- SECURITY: Students can NEVER read test_answer_keys.
create policy "test_answer_keys_staff_only" on public.test_answer_keys for all to authenticated
  using (exists (select 1 from public.test_questions q where q.id = question_id and public.can_manage_test(q.test_id)))
  with check (exists (select 1 from public.test_questions q where q.id = question_id and public.can_manage_test(q.test_id)));

create policy "test_assignments_select" on public.test_assignments for select to authenticated
  using (
    public.can_manage_test(test_id)
    or student_id = auth.uid()
    or (batch_id is not null and (public.is_student_of_batch(batch_id) or public.is_teacher_of_batch(batch_id)))
  );
create policy "test_assignments_manage_staff" on public.test_assignments for all to authenticated
  using (public.can_manage_test(test_id)) with check (public.can_manage_test(test_id));

create policy "test_attempts_select" on public.test_attempts for select to authenticated
  using (
    public.is_admin()
    or (student_id = auth.uid() and public.is_active_user())
    or public.can_manage_test(test_id)
  );
create policy "test_attempts_insert_student" on public.test_attempts for insert to authenticated
  with check (student_id = auth.uid() and public.is_student() and public.can_access_test(test_id));
create policy "test_attempts_update" on public.test_attempts for update to authenticated
  using (
    public.is_admin()
    or public.can_manage_test(test_id)
    or (student_id = auth.uid() and public.is_student() and status = 'in_progress')
  )
  with check (
    public.is_admin()
    or public.can_manage_test(test_id)
    or (student_id = auth.uid() and public.is_student() and status in ('in_progress', 'submitted'))
  );

create policy "test_answers_select" on public.test_answers for select to authenticated
  using (
    exists (
      select 1 from public.test_attempts a
      where a.id = attempt_id and (
        public.is_admin()
        or (a.student_id = auth.uid() and public.is_active_user())
        or public.can_manage_test(a.test_id)
      )
    )
  );
create policy "test_answers_student_write" on public.test_answers for insert to authenticated
  with check (
    exists (
      select 1 from public.test_attempts a
      where a.id = attempt_id and a.student_id = auth.uid() and a.status = 'in_progress' and public.is_student()
    )
  );
create policy "test_answers_update" on public.test_answers for update to authenticated
  using (
    exists (
      select 1 from public.test_attempts a
      where a.id = attempt_id and (
        public.is_admin()
        or public.can_manage_test(a.test_id)
        or (a.student_id = auth.uid() and a.status = 'in_progress' and public.is_student())
      )
    )
  )
  with check (
    exists (
      select 1 from public.test_attempts a
      where a.id = attempt_id and (
        public.is_admin()
        or public.can_manage_test(a.test_id)
        or (a.student_id = auth.uid() and a.status = 'in_progress' and public.is_student())
      )
    )
  );

create policy "test_results_select" on public.test_results for select to authenticated
  using (
    public.is_admin()
    or public.can_manage_test(test_id)
    or (student_id = auth.uid() and is_published = true and public.is_active_user())
  );
create policy "test_results_manage_staff" on public.test_results for all to authenticated
  using (public.is_admin() or public.can_manage_test(test_id))
  with check (public.is_admin() or public.can_manage_test(test_id));

-- =============================================================================
-- 7. OFFLINE ASSIGNMENTS POLICIES
-- =============================================================================

create policy "offline_assignments_select" on public.offline_assignments for select to authenticated
  using (
    deleted_at is null and (
      public.is_admin()
      or public.is_teacher_of_batch(batch_id)
      or (is_published = true and public.is_student_of_batch(batch_id))
    )
  );
create policy "offline_assignments_manage_staff" on public.offline_assignments for all to authenticated
  using (public.is_admin() or (teacher_id = auth.uid() and public.is_teacher_of_batch(batch_id)))
  with check (public.is_admin() or (teacher_id = auth.uid() and public.is_teacher_of_batch(batch_id)));

create policy "assignment_submissions_select" on public.assignment_submissions for select to authenticated
  using (
    public.is_admin()
    or (student_id = auth.uid() and public.is_active_user())
    or exists (
      select 1 from public.offline_assignments oa
      where oa.id = assignment_id and public.is_teacher_of_batch(oa.batch_id)
    )
  );
create policy "assignment_submissions_student_insert" on public.assignment_submissions for insert to authenticated
  with check (
    student_id = auth.uid()
    and public.is_student()
    and exists (
      select 1 from public.offline_assignments oa
      where oa.id = assignment_id and oa.is_published = true and public.is_student_of_batch(oa.batch_id)
    )
  );
create policy "assignment_submissions_student_update" on public.assignment_submissions for update to authenticated
  using (student_id = auth.uid() and public.is_student())
  with check (student_id = auth.uid() and public.is_student());

create policy "assignment_evaluations_select" on public.assignment_evaluations for select to authenticated
  using (
    public.is_admin()
    or exists (
      select 1 from public.assignment_submissions s
      join public.offline_assignments oa on oa.id = s.assignment_id
      where s.id = submission_id and (
        public.is_teacher_of_batch(oa.batch_id)
        or (s.student_id = auth.uid() and is_published = true and public.is_active_user())
      )
    )
  );
create policy "assignment_evaluations_manage_staff" on public.assignment_evaluations for all to authenticated
  using (
    public.is_admin()
    or exists (
      select 1 from public.assignment_submissions s
      join public.offline_assignments oa on oa.id = s.assignment_id
      where s.id = submission_id and public.is_teacher_of_batch(oa.batch_id)
    )
  )
  with check (
    public.is_admin()
    or exists (
      select 1 from public.assignment_submissions s
      join public.offline_assignments oa on oa.id = s.assignment_id
      where s.id = submission_id and public.is_teacher_of_batch(oa.batch_id)
    )
  );

-- =============================================================================
-- 8. OFFLINE PRACTICE POLICIES
-- =============================================================================

create policy "practice_sets_select" on public.practice_sets for select to authenticated
  using (
    deleted_at is null and (
      public.is_admin()
      or (created_by = auth.uid() and public.is_teacher())
      or (batch_id is not null and public.is_teacher_of_batch(batch_id))
      or (
        is_published = true and (
          (batch_id is not null and public.is_student_of_batch(batch_id))
          or (batch_id is null and public.is_enrolled_in_course(course_id))
        )
      )
    )
  );
create policy "practice_sets_manage_staff" on public.practice_sets for all to authenticated
  using (public.is_admin() or (created_by = auth.uid() and public.is_teacher()))
  with check (public.is_admin() or (created_by = auth.uid() and public.is_teacher()));

create policy "practice_questions_select" on public.practice_questions for select to authenticated
  using (
    exists (
      select 1 from public.practice_sets ps
      where ps.id = practice_set_id and ps.deleted_at is null and (
        public.is_admin()
        or (ps.created_by = auth.uid() and public.is_teacher())
        or (ps.is_published = true and (
          (ps.batch_id is not null and public.is_student_of_batch(ps.batch_id))
          or (ps.batch_id is null and public.is_enrolled_in_course(ps.course_id))
        ))
      )
    )
  );
create policy "practice_questions_manage_staff" on public.practice_questions for all to authenticated
  using (exists (select 1 from public.practice_sets ps where ps.id = practice_set_id and (public.is_admin() or (ps.created_by = auth.uid() and public.is_teacher()))))
  with check (exists (select 1 from public.practice_sets ps where ps.id = practice_set_id and (public.is_admin() or (ps.created_by = auth.uid() and public.is_teacher()))));

create policy "practice_attempts_own_or_staff" on public.practice_attempts for select to authenticated
  using (
    public.is_admin()
    or (student_id = auth.uid() and public.is_active_user())
    or public.is_teacher_of_student(student_id)
  );
create policy "practice_attempts_student_insert" on public.practice_attempts for insert to authenticated
  with check (student_id = auth.uid() and public.is_student());
create policy "practice_attempts_student_update" on public.practice_attempts for update to authenticated
  using (student_id = auth.uid() and public.is_student())
  with check (student_id = auth.uid() and public.is_student());

create policy "practice_answers_own_or_staff" on public.practice_answers for select to authenticated
  using (
    exists (
      select 1 from public.practice_attempts pa
      where pa.id = attempt_id and (
        public.is_admin()
        or (pa.student_id = auth.uid() and public.is_active_user())
        or public.is_teacher_of_student(pa.student_id)
      )
    )
  );
create policy "practice_answers_student_write" on public.practice_answers for all to authenticated
  using (exists (select 1 from public.practice_attempts pa where pa.id = attempt_id and pa.student_id = auth.uid() and public.is_student()))
  with check (exists (select 1 from public.practice_attempts pa where pa.id = attempt_id and pa.student_id = auth.uid() and public.is_student()));

-- =============================================================================
-- 9. STUDY MATERIALS POLICIES
-- =============================================================================

create policy "study_materials_select" on public.study_materials for select to authenticated
  using (public.can_access_material(id));
create policy "study_materials_insert_staff" on public.study_materials for insert to authenticated
  with check (
    public.is_admin()
    or (uploaded_by = auth.uid() and public.is_teacher() and (batch_id is null or public.is_teacher_of_batch(batch_id)))
  );
create policy "study_materials_update_staff" on public.study_materials for update to authenticated
  using (public.is_admin() or (uploaded_by = auth.uid() and public.is_teacher()))
  with check (public.is_admin() or (uploaded_by = auth.uid() and public.is_teacher()));
create policy "study_materials_delete_admin" on public.study_materials for delete to authenticated
  using (public.is_admin());

create policy "material_access_logs_select_staff" on public.material_access_logs for select to authenticated
  using (
    public.is_admin()
    or exists (select 1 from public.study_materials sm where sm.id = material_id and sm.uploaded_by = auth.uid() and public.is_teacher())
  );
-- Inserts performed by server-side Edge Function (service_role) only.

create policy "material_bookmarks_own" on public.material_bookmarks for all to authenticated
  using (user_id = auth.uid() and public.is_active_user())
  with check (user_id = auth.uid() and public.is_active_user() and public.can_access_material(material_id));

-- =============================================================================
-- 10. NOTIFICATIONS & ANNOUNCEMENTS POLICIES
-- =============================================================================

create policy "notifications_select_own" on public.notifications for select to authenticated
  using ((user_id = auth.uid() and public.is_active_user()) or public.is_admin());
create policy "notifications_update_own_read" on public.notifications for update to authenticated
  using (user_id = auth.uid() and public.is_active_user())
  with check (user_id = auth.uid() and public.is_active_user());

create policy "device_tokens_own" on public.device_tokens for all to authenticated
  using (user_id = auth.uid() and public.is_active_user())
  with check (user_id = auth.uid() and public.is_active_user());

create policy "announcements_select" on public.announcements for select to authenticated
  using (
    deleted_at is null and (
      public.is_admin()
      or (
        is_published = true
        and (published_at is null or published_at <= now())
        and public.is_active_user()
        and (audience_role is null or audience_role = public.current_user_role())
        and (batch_id is null or public.is_student_of_batch(batch_id) or public.is_teacher_of_batch(batch_id))
      )
    )
  );
create policy "announcements_admin_all" on public.announcements for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- =============================================================================
-- 11. PAYMENTS POLICIES (client CANNOT mark payments succeeded!)
-- =============================================================================

create policy "fee_plans_select" on public.fee_plans for select to authenticated
  using (public.is_admin() or (is_active = true and public.is_active_user()));
create policy "fee_plans_admin_all" on public.fee_plans for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

create policy "coupons_admin_all" on public.coupons for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

create policy "payments_select_own_or_admin" on public.payments for select to authenticated
  using (public.is_admin() or (student_id = auth.uid() and public.is_active_user()));
-- INSERT/UPDATE/DELETE restricted strictly to service_role (verified payment webhooks / Edge Functions).

create policy "payment_transactions_select_own_or_admin" on public.payment_transactions for select to authenticated
  using (
    public.is_admin()
    or exists (
      select 1 from public.payments p
      where p.id = payment_id and p.student_id = auth.uid() and public.is_active_user()
    )
  );

-- =============================================================================
-- 12. SYSTEM SETTINGS POLICIES
-- =============================================================================

create policy "system_settings_select" on public.system_settings for select to authenticated
  using (public.is_admin() or (is_public = true and public.is_active_user()));
create policy "system_settings_admin_all" on public.system_settings for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- =============================================================================
-- 13. ADMIN ANALYTICS VIEW (security_invoker = true so RLS is ALWAYS enforced)
-- =============================================================================

create or replace view public.admin_dashboard_summary
with (security_invoker = true) as
select
  (select count(*) from public.profiles where deleted_at is null) as total_users,
  (select count(*) from public.profiles where role = 'student' and is_active = true and deleted_at is null) as active_students,
  (select count(*) from public.profiles where role = 'teacher' and is_active = true and deleted_at is null) as active_teachers,
  (select count(*) from public.courses where deleted_at is null and is_archived = false) as total_courses,
  (select count(*) from public.subjects where deleted_at is null) as total_subjects,
  (select count(*) from public.batches where deleted_at is null and is_active = true) as active_batches,
  (select count(*) from public.live_classes where deleted_at is null) as total_live_classes,
  (select count(*) from public.recorded_classes where deleted_at is null) as total_recorded_classes,
  (select count(*) from public.tests where deleted_at is null) as total_tests,
  (select coalesce(sum(amount_paid), 0) from public.payments where status = 'succeeded') as total_revenue,
  (select coalesce(sum(amount_due - amount_paid), 0) from public.payments where status in ('pending', 'processing')) as pending_fees;

grant select on public.admin_dashboard_summary to authenticated;
revoke all on public.admin_dashboard_summary from anon;

-- =============================================================================
-- 14. ENABLE SUPABASE REALTIME ON KEY LIVE TABLES
-- =============================================================================
do $$
begin
  alter publication supabase_realtime add table public.notifications;
exception when duplicate_object then null;
end $$;
do $$
begin
  alter publication supabase_realtime add table public.live_classes;
exception when duplicate_object then null;
end $$;
do $$
begin
  alter publication supabase_realtime add table public.announcements;
exception when duplicate_object then null;
end $$;
do $$
begin
  alter publication supabase_realtime add table public.test_results;
exception when duplicate_object then null;
end $$;

