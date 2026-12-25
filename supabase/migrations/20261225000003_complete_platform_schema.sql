-- =============================================================================
-- Smart Coaching Platform - Complete Schema Migration (Part 6: Tables 4–40)
-- Academic, Live/Recorded, Exams, Assignments, Practice, Materials,
-- Notifications, Payments, and System Settings
-- =============================================================================

-- =============================================================================
-- 1. ENUMS
-- =============================================================================
do $$
begin
  if not exists (select 1 from pg_type where typname = 'live_class_status') then
    create type public.live_class_status as enum ('scheduled', 'live', 'ended', 'cancelled');
  end if;
  if not exists (select 1 from pg_type where typname = 'attendance_status') then
    create type public.attendance_status as enum ('present', 'absent', 'late', 'excused');
  end if;
  if not exists (select 1 from pg_type where typname = 'test_category') then
    create type public.test_category as enum ('live', 'offline', 'previous_year');
  end if;
  if not exists (select 1 from pg_type where typname = 'question_type') then
    create type public.question_type as enum ('mcq', 'multiple_answer', 'true_false', 'subjective');
  end if;
  if not exists (select 1 from pg_type where typname = 'attempt_status') then
    create type public.attempt_status as enum ('in_progress', 'submitted', 'auto_submitted', 'evaluated', 'published');
  end if;
  if not exists (select 1 from pg_type where typname = 'material_type') then
    create type public.material_type as enum ('pdf', 'image', 'assignment', 'question_paper', 'solution', 'notice');
  end if;
  if not exists (select 1 from pg_type where typname = 'approval_status') then
    create type public.approval_status as enum ('pending', 'approved', 'rejected', 'archived');
  end if;
  if not exists (select 1 from pg_type where typname = 'payment_status') then
    create type public.payment_status as enum ('pending', 'processing', 'succeeded', 'failed', 'refunded', 'partially_refunded', 'cancelled');
  end if;
  if not exists (select 1 from pg_type where typname = 'notification_category') then
    create type public.notification_category as enum (
      'live_class_reminder',
      'new_recorded_lecture',
      'new_material',
      'new_test',
      'assignment_deadline',
      'test_result',
      'payment_confirmation',
      'announcement'
    );
  end if;
  if not exists (select 1 from pg_type where typname = 'discount_type') then
    create type public.discount_type as enum ('percentage', 'fixed');
  end if;
end $$;

-- =============================================================================
-- 2. ACADEMIC MANAGEMENT (Tables 4–10)
-- =============================================================================

-- 4. courses
create table if not exists public.courses (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(trim(title)) between 2 and 160),
  code text not null unique check (char_length(trim(code)) between 2 and 40),
  description text,
  thumbnail_path text,
  fee_amount numeric(12,2) not null default 0 check (fee_amount >= 0),
  currency text not null default 'INR' check (char_length(currency) = 3),
  validity_days integer check (validity_days is null or validity_days > 0),
  is_published boolean not null default false,
  is_archived boolean not null default false,
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create index if not exists idx_courses_active on public.courses (is_published, is_archived) where deleted_at is null;

-- 5. subjects
create table if not exists public.subjects (
  id uuid primary key default gen_random_uuid(),
  course_id uuid not null references public.courses(id) on delete cascade,
  name text not null check (char_length(trim(name)) between 2 and 120),
  code text,
  description text,
  display_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  unique (course_id, name)
);

create index if not exists idx_subjects_course on public.subjects (course_id) where deleted_at is null;

-- 6. chapters
create table if not exists public.chapters (
  id uuid primary key default gen_random_uuid(),
  subject_id uuid not null references public.subjects(id) on delete cascade,
  title text not null check (char_length(trim(title)) between 2 and 160),
  description text,
  display_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  unique (subject_id, title)
);

create index if not exists idx_chapters_subject on public.chapters (subject_id) where deleted_at is null;

-- 7. batches
create table if not exists public.batches (
  id uuid primary key default gen_random_uuid(),
  course_id uuid not null references public.courses(id) on delete restrict,
  name text not null check (char_length(trim(name)) between 2 and 140),
  code text not null unique check (char_length(trim(code)) between 2 and 40),
  academic_session text not null check (char_length(trim(academic_session)) between 4 and 32),
  schedule_summary text,
  start_date date,
  end_date date check (end_date is null or start_date is null or end_date >= start_date),
  capacity integer not null default 60 check (capacity > 0),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create index if not exists idx_batches_course on public.batches (course_id) where deleted_at is null;
create index if not exists idx_batches_session on public.batches (academic_session) where is_active = true;

-- 8. batch_students
create table if not exists public.batch_students (
  id uuid primary key default gen_random_uuid(),
  batch_id uuid not null references public.batches(id) on delete cascade,
  student_id uuid not null references public.profiles(id) on delete cascade,
  is_active boolean not null default true,
  assigned_by uuid references public.profiles(id) on delete set null,
  assigned_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (batch_id, student_id)
);

create index if not exists idx_batch_students_student on public.batch_students (student_id) where is_active = true;
create index if not exists idx_batch_students_batch on public.batch_students (batch_id) where is_active = true;

-- 9. teacher_assignments
create table if not exists public.teacher_assignments (
  id uuid primary key default gen_random_uuid(),
  teacher_id uuid not null references public.profiles(id) on delete cascade,
  batch_id uuid not null references public.batches(id) on delete cascade,
  subject_id uuid references public.subjects(id) on delete set null,
  can_manage_live_classes boolean not null default true,
  can_upload_materials boolean not null default true,
  can_manage_tests boolean not null default true,
  is_active boolean not null default true,
  assigned_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create unique index if not exists uq_teacher_assignments_active
  on public.teacher_assignments (teacher_id, batch_id, coalesce(subject_id, '00000000-0000-0000-0000-000000000000'::uuid));
create index if not exists idx_teacher_assignments_teacher on public.teacher_assignments (teacher_id) where is_active = true;
create index if not exists idx_teacher_assignments_batch on public.teacher_assignments (batch_id) where is_active = true;

-- 10. course_enrollments
create table if not exists public.course_enrollments (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.profiles(id) on delete cascade,
  course_id uuid not null references public.courses(id) on delete restrict,
  enrolled_at timestamptz not null default now(),
  expires_at timestamptz,
  is_active boolean not null default true,
  enrolled_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (student_id, course_id)
);

create index if not exists idx_course_enrollments_student on public.course_enrollments (student_id) where is_active = true;
create index if not exists idx_course_enrollments_course on public.course_enrollments (course_id) where is_active = true;

-- =============================================================================
-- 3. LIVE AND RECORDED CLASSES (Tables 11–14)
-- =============================================================================

-- 11. live_classes
create table if not exists public.live_classes (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(trim(title)) between 2 and 200),
  description text,
  course_id uuid not null references public.courses(id) on delete restrict,
  batch_id uuid not null references public.batches(id) on delete cascade,
  subject_id uuid references public.subjects(id) on delete set null,
  chapter_id uuid references public.chapters(id) on delete set null,
  teacher_id uuid not null references public.profiles(id) on delete restrict,
  provider text not null default '100ms' check (provider in ('100ms', 'agora')),
  provider_room_id text,
  status public.live_class_status not null default 'scheduled',
  scheduled_start timestamptz not null,
  scheduled_end timestamptz not null check (scheduled_end > scheduled_start),
  actual_started_at timestamptz,
  actual_ended_at timestamptz,
  is_recording_enabled boolean not null default false,
  recording_published boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create index if not exists idx_live_classes_batch_start on public.live_classes (batch_id, scheduled_start desc) where deleted_at is null;
create index if not exists idx_live_classes_teacher on public.live_classes (teacher_id, scheduled_start desc) where deleted_at is null;
create index if not exists idx_live_classes_status on public.live_classes (status) where deleted_at is null;

-- 12. class_attendance
create table if not exists public.class_attendance (
  id uuid primary key default gen_random_uuid(),
  live_class_id uuid not null references public.live_classes(id) on delete cascade,
  student_id uuid not null references public.profiles(id) on delete cascade,
  status public.attendance_status not null default 'present',
  joined_at timestamptz,
  left_at timestamptz,
  duration_seconds integer not null default 0 check (duration_seconds >= 0),
  marked_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (live_class_id, student_id)
);

create index if not exists idx_class_attendance_student on public.class_attendance (student_id, created_at desc);

-- 13. recorded_classes
create table if not exists public.recorded_classes (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(trim(title)) between 2 and 200),
  description text,
  course_id uuid not null references public.courses(id) on delete restrict,
  batch_id uuid not null references public.batches(id) on delete cascade,
  subject_id uuid references public.subjects(id) on delete set null,
  chapter_id uuid references public.chapters(id) on delete set null,
  teacher_id uuid not null references public.profiles(id) on delete restrict,
  live_class_id uuid references public.live_classes(id) on delete set null,
  playlist_name text,
  provider text not null default 'mux' check (provider in ('mux', 'cloudflare_stream')),
  provider_asset_id text,
  provider_playback_id text,
  thumbnail_path text,
  duration_seconds integer check (duration_seconds is null or duration_seconds >= 0),
  is_published boolean not null default false,
  publish_at timestamptz,
  expires_at timestamptz,
  approval_status public.approval_status not null default 'approved',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create index if not exists idx_recorded_classes_batch on public.recorded_classes (batch_id, publish_at desc) where deleted_at is null;
create index if not exists idx_recorded_classes_subject_chapter on public.recorded_classes (subject_id, chapter_id) where deleted_at is null;

-- 14. video_watch_progress
create table if not exists public.video_watch_progress (
  id uuid primary key default gen_random_uuid(),
  recorded_class_id uuid not null references public.recorded_classes(id) on delete cascade,
  student_id uuid not null references public.profiles(id) on delete cascade,
  last_position_seconds integer not null default 0 check (last_position_seconds >= 0),
  watched_seconds integer not null default 0 check (watched_seconds >= 0),
  completion_percentage numeric(5,2) not null default 0 check (completion_percentage between 0 and 100),
  completed_at timestamptz,
  last_watched_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (recorded_class_id, student_id)
);

create index if not exists idx_video_watch_student on public.video_watch_progress (student_id, last_watched_at desc);

-- =============================================================================
-- 4. EXAMINATION MODULE (Tables 15–21)
-- =============================================================================

-- 15. tests
create table if not exists public.tests (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(trim(title)) between 2 and 200),
  category public.test_category not null,
  instructions text,
  course_id uuid references public.courses(id) on delete set null,
  subject_id uuid references public.subjects(id) on delete set null,
  chapter_id uuid references public.chapters(id) on delete set null,
  created_by uuid not null references public.profiles(id) on delete restrict,
  duration_minutes integer check (duration_minutes is null or duration_minutes > 0),
  total_marks numeric(8,2) not null default 0 check (total_marks >= 0),
  passing_marks numeric(8,2) check (passing_marks is null or passing_marks >= 0),
  negative_marking_enabled boolean not null default false,
  start_at timestamptz,
  end_at timestamptz check (end_at is null or start_at is null or end_at > start_at),
  -- Offline / Previous year paper metadata
  question_paper_path text,
  answer_key_path text,
  solution_path text,
  allow_paper_download boolean not null default false,
  exam_name text,
  exam_year integer check (exam_year is null or exam_year between 1990 and 2100),
  is_timed_practice boolean not null default false,
  -- Publishing
  is_published boolean not null default false,
  results_published boolean not null default false,
  auto_publish_results boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create index if not exists idx_tests_category_window on public.tests (category, start_at desc) where deleted_at is null;
create index if not exists idx_tests_subject_year on public.tests (subject_id, exam_year desc) where deleted_at is null;

-- 16. test_questions (NO correct answers stored here — see test_options / teacher-only key table below)
create table if not exists public.test_questions (
  id uuid primary key default gen_random_uuid(),
  test_id uuid not null references public.tests(id) on delete cascade,
  question_type public.question_type not null,
  question_text text not null check (char_length(trim(question_text)) > 0),
  image_path text,
  marks numeric(6,2) not null default 1 check (marks > 0),
  negative_marks numeric(6,2) not null default 0 check (negative_marks >= 0),
  display_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_test_questions_test on public.test_questions (test_id, display_order);

-- 17. test_options (student-safe choices; answer keys isolated in test_answer_keys)
create table if not exists public.test_options (
  id uuid primary key default gen_random_uuid(),
  question_id uuid not null references public.test_questions(id) on delete cascade,
  option_label text not null check (char_length(trim(option_label)) <= 10),
  option_text text not null,
  image_path text,
  display_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (question_id, option_label)
);

create index if not exists idx_test_options_question on public.test_options (question_id, display_order);

-- SECURITY: Isolated answer key table readable ONLY by assigned teachers & admins
-- (students NEVER have SELECT access, preventing answer leakage via API queries).
create table if not exists public.test_answer_keys (
  question_id uuid primary key references public.test_questions(id) on delete cascade,
  correct_option_ids uuid[] not null default '{}',
  correct_boolean boolean,
  explanation text,
  solution_path text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 18. test_assignments
create table if not exists public.test_assignments (
  id uuid primary key default gen_random_uuid(),
  test_id uuid not null references public.tests(id) on delete cascade,
  batch_id uuid references public.batches(id) on delete cascade,
  student_id uuid references public.profiles(id) on delete cascade,
  assigned_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  check ((batch_id is not null) or (student_id is not null))
);

create index if not exists idx_test_assignments_test on public.test_assignments (test_id);
create index if not exists idx_test_assignments_batch on public.test_assignments (batch_id);
create index if not exists idx_test_assignments_student on public.test_assignments (student_id);

-- 19. test_attempts (unique (test_id, student_id) prevents duplicate live test submissions)
create table if not exists public.test_attempts (
  id uuid primary key default gen_random_uuid(),
  test_id uuid not null references public.tests(id) on delete cascade,
  student_id uuid not null references public.profiles(id) on delete cascade,
  status public.attempt_status not null default 'in_progress',
  started_at timestamptz not null default now(),
  submitted_at timestamptz,
  time_spent_seconds integer not null default 0 check (time_spent_seconds >= 0),
  answer_sheet_path text,
  idempotency_key text unique,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (test_id, student_id)
);

create index if not exists idx_test_attempts_student on public.test_attempts (student_id, created_at desc);

-- 20. test_answers
create table if not exists public.test_answers (
  id uuid primary key default gen_random_uuid(),
  attempt_id uuid not null references public.test_attempts(id) on delete cascade,
  question_id uuid not null references public.test_questions(id) on delete cascade,
  selected_option_ids uuid[] not null default '{}',
  boolean_answer boolean,
  subjective_text text,
  attachment_path text,
  is_marked_for_review boolean not null default false,
  is_correct boolean,
  marks_awarded numeric(6,2),
  teacher_feedback text,
  evaluated_by uuid references public.profiles(id) on delete set null,
  evaluated_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (attempt_id, question_id)
);

create index if not exists idx_test_answers_attempt on public.test_answers (attempt_id);

-- 21. test_results
create table if not exists public.test_results (
  id uuid primary key default gen_random_uuid(),
  test_id uuid not null references public.tests(id) on delete cascade,
  attempt_id uuid not null unique references public.test_attempts(id) on delete cascade,
  student_id uuid not null references public.profiles(id) on delete cascade,
  batch_id uuid references public.batches(id) on delete set null,
  marks_obtained numeric(8,2) not null default 0,
  total_marks numeric(8,2) not null default 0 check (total_marks >= 0),
  percentage numeric(5,2) not null default 0 check (percentage between 0 and 100),
  correct_count integer not null default 0 check (correct_count >= 0),
  incorrect_count integer not null default 0 check (incorrect_count >= 0),
  unanswered_count integer not null default 0 check (unanswered_count >= 0),
  batch_rank integer check (batch_rank is null or batch_rank > 0),
  feedback text,
  is_published boolean not null default false,
  published_at timestamptz,
  evaluated_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (test_id, student_id)
);

create index if not exists idx_test_results_student on public.test_results (student_id, published_at desc);
create index if not exists idx_test_results_batch on public.test_results (test_id, batch_id, marks_obtained desc);

-- =============================================================================
-- 5. OFFLINE ASSIGNMENTS (Tables 22–24)
-- =============================================================================

-- 22. offline_assignments
create table if not exists public.offline_assignments (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(trim(title)) between 2 and 200),
  instructions text,
  course_id uuid not null references public.courses(id) on delete restrict,
  batch_id uuid not null references public.batches(id) on delete cascade,
  subject_id uuid references public.subjects(id) on delete set null,
  chapter_id uuid references public.chapters(id) on delete set null,
  teacher_id uuid not null references public.profiles(id) on delete restrict,
  question_paper_path text,
  max_marks numeric(6,2) not null default 100 check (max_marks > 0),
  assigned_date date not null default current_date,
  due_at timestamptz not null,
  allow_late_submission boolean not null default false,
  is_published boolean not null default false,
  results_published boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create index if not exists idx_offline_assignments_batch_due on public.offline_assignments (batch_id, due_at desc) where deleted_at is null;

-- 23. assignment_submissions
create table if not exists public.assignment_submissions (
  id uuid primary key default gen_random_uuid(),
  assignment_id uuid not null references public.offline_assignments(id) on delete cascade,
  student_id uuid not null references public.profiles(id) on delete cascade,
  file_paths text[] not null default '{}',
  notes text,
  submitted_at timestamptz not null default now(),
  is_late boolean not null default false,
  idempotency_key text unique,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (assignment_id, student_id)
);

create index if not exists idx_assignment_submissions_student on public.assignment_submissions (student_id, submitted_at desc);

-- 24. assignment_evaluations
create table if not exists public.assignment_evaluations (
  id uuid primary key default gen_random_uuid(),
  submission_id uuid not null unique references public.assignment_submissions(id) on delete cascade,
  evaluator_id uuid not null references public.profiles(id) on delete restrict,
  marks_obtained numeric(6,2) not null check (marks_obtained >= 0),
  feedback text,
  annotated_file_path text,
  is_published boolean not null default false,
  evaluated_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- =============================================================================
-- 6. OFFLINE PRACTICE MODULE (Tables 25–28)
-- =============================================================================

-- 25. practice_sets
create table if not exists public.practice_sets (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(trim(title)) between 2 and 200),
  description text,
  course_id uuid not null references public.courses(id) on delete restrict,
  batch_id uuid references public.batches(id) on delete cascade,
  subject_id uuid references public.subjects(id) on delete set null,
  chapter_id uuid references public.chapters(id) on delete set null,
  created_by uuid not null references public.profiles(id) on delete restrict,
  is_downloadable boolean not null default true,
  is_published boolean not null default false,
  max_attempts integer check (max_attempts is null or max_attempts > 0),
  version integer not null default 1,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create index if not exists idx_practice_sets_batch on public.practice_sets (batch_id, subject_id, chapter_id) where deleted_at is null;

-- 26. practice_questions
create table if not exists public.practice_questions (
  id uuid primary key default gen_random_uuid(),
  practice_set_id uuid not null references public.practice_sets(id) on delete cascade,
  question_type public.question_type not null default 'mcq',
  question_text text not null,
  options_json jsonb not null default '[]'::jsonb,
  correct_answer_json jsonb not null default '{}'::jsonb,
  explanation text,
  difficulty text not null default 'medium' check (difficulty in ('easy', 'medium', 'hard')),
  display_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_practice_questions_set on public.practice_questions (practice_set_id, display_order);

-- 27. practice_attempts (client_operation_id enforces idempotent offline sync)
create table if not exists public.practice_attempts (
  id uuid primary key default gen_random_uuid(),
  practice_set_id uuid not null references public.practice_sets(id) on delete cascade,
  student_id uuid not null references public.profiles(id) on delete cascade,
  client_operation_id text not null unique,
  started_at timestamptz not null default now(),
  completed_at timestamptz,
  correct_count integer not null default 0 check (correct_count >= 0),
  incorrect_count integer not null default 0 check (incorrect_count >= 0),
  time_spent_seconds integer not null default 0 check (time_spent_seconds >= 0),
  synced_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_practice_attempts_student on public.practice_attempts (student_id, completed_at desc);

-- 28. practice_answers
create table if not exists public.practice_answers (
  id uuid primary key default gen_random_uuid(),
  attempt_id uuid not null references public.practice_attempts(id) on delete cascade,
  question_id uuid not null references public.practice_questions(id) on delete cascade,
  selected_answer_json jsonb not null default '{}'::jsonb,
  is_correct boolean,
  is_bookmarked boolean not null default false,
  is_marked_for_review boolean not null default false,
  time_spent_seconds integer not null default 0 check (time_spent_seconds >= 0),
  client_operation_id text not null unique,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (attempt_id, question_id)
);

-- =============================================================================
-- 7. STUDY MATERIALS (Tables 29–31)
-- =============================================================================

-- 29. study_materials
create table if not exists public.study_materials (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(trim(title)) between 2 and 200),
  description text,
  material_type public.material_type not null,
  course_id uuid not null references public.courses(id) on delete restrict,
  batch_id uuid references public.batches(id) on delete cascade,
  subject_id uuid references public.subjects(id) on delete set null,
  chapter_id uuid references public.chapters(id) on delete set null,
  uploaded_by uuid not null references public.profiles(id) on delete restrict,
  storage_bucket text not null default 'study-materials',
  storage_path text not null unique,
  original_filename text not null,
  mime_type text not null,
  file_size_bytes bigint not null check (file_size_bytes > 0),
  allow_download boolean not null default false,
  watermark_enabled boolean not null default true,
  is_published boolean not null default false,
  publish_at timestamptz,
  approval_status public.approval_status not null default 'approved',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create index if not exists idx_study_materials_batch on public.study_materials (batch_id, subject_id, chapter_id) where deleted_at is null;
create index if not exists idx_study_materials_course on public.study_materials (course_id) where deleted_at is null;

-- 30. material_access_logs
create table if not exists public.material_access_logs (
  id uuid primary key default gen_random_uuid(),
  material_id uuid not null references public.study_materials(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  action text not null check (action in ('view', 'download', 'signed_url_issued', 'suspicious_event')),
  ip_address text,
  user_agent text,
  device_info jsonb,
  created_at timestamptz not null default now()
);

create index if not exists idx_material_access_logs_material on public.material_access_logs (material_id, created_at desc);
create index if not exists idx_material_access_logs_user on public.material_access_logs (user_id, created_at desc);

-- 31. material_bookmarks
create table if not exists public.material_bookmarks (
  id uuid primary key default gen_random_uuid(),
  material_id uuid not null references public.study_materials(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  unique (material_id, user_id)
);

-- =============================================================================
-- 8. NOTIFICATIONS & ANNOUNCEMENTS (Tables 32–34)
-- =============================================================================

-- 32. notifications
create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  category public.notification_category not null,
  title text not null check (char_length(trim(title)) between 1 and 200),
  body text not null,
  data jsonb not null default '{}'::jsonb,
  is_read boolean not null default false,
  read_at timestamptz,
  created_at timestamptz not null default now()
);

create index if not exists idx_notifications_user_unread on public.notifications (user_id, is_read, created_at desc);

-- 33. device_tokens
create table if not exists public.device_tokens (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  fcm_token text not null unique,
  platform text not null check (platform in ('android', 'ios', 'web')),
  is_active boolean not null default true,
  last_seen_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_device_tokens_user on public.device_tokens (user_id) where is_active = true;

-- 34. announcements
create table if not exists public.announcements (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(trim(title)) between 2 and 200),
  body text not null,
  audience_role public.user_role,
  batch_id uuid references public.batches(id) on delete cascade,
  is_urgent boolean not null default false,
  scheduled_for timestamptz,
  published_at timestamptz,
  is_published boolean not null default false,
  created_by uuid not null references public.profiles(id) on delete restrict,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create index if not exists idx_announcements_published on public.announcements (is_published, published_at desc) where deleted_at is null;

-- =============================================================================
-- 9. PAYMENTS & FINANCE (Tables 35–38)
-- =============================================================================

-- 35. fee_plans
create table if not exists public.fee_plans (
  id uuid primary key default gen_random_uuid(),
  course_id uuid not null references public.courses(id) on delete restrict,
  name text not null check (char_length(trim(name)) between 2 and 140),
  amount numeric(12,2) not null check (amount >= 0),
  currency text not null default 'INR' check (char_length(currency) = 3),
  installments_allowed integer not null default 1 check (installments_allowed >= 1),
  description text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 38. coupons (created before payments for FK)
create table if not exists public.coupons (
  id uuid primary key default gen_random_uuid(),
  code text not null unique check (code = upper(trim(code))),
  description text,
  discount_type public.discount_type not null,
  discount_value numeric(10,2) not null check (discount_value > 0),
  max_uses integer check (max_uses is null or max_uses > 0),
  used_count integer not null default 0 check (used_count >= 0),
  valid_from timestamptz not null default now(),
  valid_until timestamptz,
  is_active boolean not null default true,
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 36. payments (never stores gateway secret keys; verified server-side only)
create table if not exists public.payments (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.profiles(id) on delete restrict,
  course_id uuid not null references public.courses(id) on delete restrict,
  fee_plan_id uuid references public.fee_plans(id) on delete set null,
  coupon_id uuid references public.coupons(id) on delete set null,
  amount_due numeric(12,2) not null check (amount_due >= 0),
  discount_amount numeric(12,2) not null default 0 check (discount_amount >= 0),
  amount_paid numeric(12,2) not null default 0 check (amount_paid >= 0),
  currency text not null default 'INR' check (char_length(currency) = 3),
  status public.payment_status not null default 'pending',
  receipt_number text unique,
  receipt_path text,
  idempotency_key text not null unique,
  verified_at timestamptz,
  due_date date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_payments_student on public.payments (student_id, created_at desc);
create index if not exists idx_payments_status on public.payments (status, due_date);

-- 37. payment_transactions
create table if not exists public.payment_transactions (
  id uuid primary key default gen_random_uuid(),
  payment_id uuid not null references public.payments(id) on delete restrict,
  gateway text not null default 'razorpay' check (gateway in ('razorpay', 'manual')),
  gateway_order_id text,
  gateway_payment_id text unique,
  gateway_event_id text unique,
  amount numeric(12,2) not null check (amount >= 0),
  currency text not null default 'INR' check (char_length(currency) = 3),
  status public.payment_status not null,
  webhook_verified boolean not null default false,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_payment_tx_payment on public.payment_transactions (payment_id, created_at desc);

-- =============================================================================
-- 10. ADMINISTRATION (Table 40; audit_logs = Table 39 created in Phase 1)
-- =============================================================================

-- 40. system_settings
create table if not exists public.system_settings (
  key text primary key check (char_length(trim(key)) > 0),
  value jsonb not null default '{}'::jsonb,
  description text,
  is_public boolean not null default false,
  updated_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Seed safe non-secret defaults
insert into public.system_settings (key, value, description, is_public)
values
  ('institute.name', '"Smart Coaching"'::jsonb, 'Institute display name', true),
  ('security.watermark_enabled_default', 'true'::jsonb, 'Default watermark setting for study materials', false),
  ('exams.live_online_only', 'true'::jsonb, 'Live exams require online connectivity', true)
on conflict (key) do nothing;

-- =============================================================================
-- 11. AUTOMATIC UPDATED_AT TRIGGERS
-- =============================================================================
do $$
declare
  t text;
  tables text[] := array[
    'courses','subjects','chapters','batches','batch_students','teacher_assignments',
    'course_enrollments','live_classes','class_attendance','recorded_classes',
    'video_watch_progress','tests','test_questions','test_options','test_answer_keys',
    'test_attempts','test_answers','test_results','offline_assignments',
    'assignment_submissions','assignment_evaluations','practice_sets',
    'practice_questions','practice_attempts','practice_answers','study_materials',
    'device_tokens','announcements','fee_plans','coupons','payments',
    'payment_transactions','system_settings'
  ];
begin
  foreach t in array tables loop
    execute format('drop trigger if exists trg_%I_updated_at on public.%I', t, t);
    execute format(
      'create trigger trg_%I_updated_at before update on public.%I for each row execute function public.handle_updated_at()',
      t, t
    );
  end loop;
end $$;

