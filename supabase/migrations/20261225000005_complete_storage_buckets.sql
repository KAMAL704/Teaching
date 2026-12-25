-- =============================================================================
-- Smart Coaching Platform - Complete Private Storage Buckets (Part 8: Buckets 3–8)
-- student-avatars and teacher-avatars were created in Phase 1 migration #2.
-- =============================================================================

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
  (
    'study-materials',
    'study-materials',
    false,
    52428800, -- 50 MiB
    array['application/pdf', 'image/jpeg', 'image/png', 'image/webp']
  ),
  (
    'assignment-submissions',
    'assignment-submissions',
    false,
    26214400, -- 25 MiB
    array['application/pdf', 'image/jpeg', 'image/png', 'image/webp']
  ),
  (
    'question-papers',
    'question-papers',
    false,
    52428800, -- 50 MiB
    array['application/pdf', 'image/jpeg', 'image/png']
  ),
  (
    'answer-sheets',
    'answer-sheets',
    false,
    26214400, -- 25 MiB
    array['application/pdf', 'image/jpeg', 'image/png']
  ),
  (
    'course-thumbnails',
    'course-thumbnails',
    false,
    5242880, -- 5 MiB
    array['image/jpeg', 'image/png', 'image/webp']
  ),
  (
    'video-thumbnails',
    'video-thumbnails',
    false,
    5242880, -- 5 MiB
    array['image/jpeg', 'image/png', 'image/webp']
  )
on conflict (id) do update set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

-- NOTE: All private material/paper delivery should go through short-lived signed
-- URLs issued by authenticated Edge Functions after logging access. Direct
-- client policies below enforce defense-in-depth at the storage layer.

-- ---------- study-materials ----------
-- Path convention: <uploader_uid>/<material_uuid>.<ext>
drop policy if exists "study_materials_bucket_select" on storage.objects;
create policy "study_materials_bucket_select" on storage.objects for select to authenticated
  using (
    bucket_id = 'study-materials' and (
      public.is_admin()
      or ((storage.foldername(name))[1] = auth.uid()::text and public.is_teacher())
    )
  );
drop policy if exists "study_materials_bucket_insert" on storage.objects;
create policy "study_materials_bucket_insert" on storage.objects for insert to authenticated
  with check (
    bucket_id = 'study-materials' and (
      public.is_admin()
      or ((storage.foldername(name))[1] = auth.uid()::text and public.is_teacher())
    )
  );
drop policy if exists "study_materials_bucket_update" on storage.objects;
create policy "study_materials_bucket_update" on storage.objects for update to authenticated
  using (bucket_id = 'study-materials' and public.is_admin())
  with check (bucket_id = 'study-materials' and public.is_admin());
drop policy if exists "study_materials_bucket_delete" on storage.objects;
create policy "study_materials_bucket_delete" on storage.objects for delete to authenticated
  using (bucket_id = 'study-materials' and public.is_admin());

-- ---------- assignment-submissions ----------
-- Path convention: <student_uid>/<assignment_uuid>/<file_uuid>.<ext>
drop policy if exists "assignment_submissions_bucket_select" on storage.objects;
create policy "assignment_submissions_bucket_select" on storage.objects for select to authenticated
  using (
    bucket_id = 'assignment-submissions' and (
      public.is_admin()
      or ((storage.foldername(name))[1] = auth.uid()::text and public.is_active_user())
      or public.is_teacher_of_student(
        case
          when (storage.foldername(name))[1] ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
            then ((storage.foldername(name))[1])::uuid
          else null
        end
      )
    )
  );
drop policy if exists "assignment_submissions_bucket_insert" on storage.objects;
create policy "assignment_submissions_bucket_insert" on storage.objects for insert to authenticated
  with check (
    bucket_id = 'assignment-submissions'
    and (storage.foldername(name))[1] = auth.uid()::text
    and public.is_student()
  );
drop policy if exists "assignment_submissions_bucket_delete" on storage.objects;
create policy "assignment_submissions_bucket_delete" on storage.objects for delete to authenticated
  using (bucket_id = 'assignment-submissions' and public.is_admin());

-- ---------- question-papers ----------
drop policy if exists "question_papers_bucket_staff" on storage.objects;
create policy "question_papers_bucket_staff" on storage.objects for all to authenticated
  using (
    bucket_id = 'question-papers' and (
      public.is_admin()
      or ((storage.foldername(name))[1] = auth.uid()::text and public.is_teacher())
    )
  )
  with check (
    bucket_id = 'question-papers' and (
      public.is_admin()
      or ((storage.foldername(name))[1] = auth.uid()::text and public.is_teacher())
    )
  );

-- ---------- answer-sheets ----------
drop policy if exists "answer_sheets_bucket_select" on storage.objects;
create policy "answer_sheets_bucket_select" on storage.objects for select to authenticated
  using (
    bucket_id = 'answer-sheets' and (
      public.is_admin()
      or ((storage.foldername(name))[1] = auth.uid()::text and public.is_active_user())
      or public.is_teacher_of_student(
        case
          when (storage.foldername(name))[1] ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
            then ((storage.foldername(name))[1])::uuid
          else null
        end
      )
    )
  );
drop policy if exists "answer_sheets_bucket_insert" on storage.objects;
create policy "answer_sheets_bucket_insert" on storage.objects for insert to authenticated
  with check (
    bucket_id = 'answer-sheets'
    and (storage.foldername(name))[1] = auth.uid()::text
    and public.is_student()
  );

-- ---------- course-thumbnails ----------
drop policy if exists "course_thumbnails_bucket_select" on storage.objects;
create policy "course_thumbnails_bucket_select" on storage.objects for select to authenticated
  using (bucket_id = 'course-thumbnails' and public.is_active_user());
drop policy if exists "course_thumbnails_bucket_admin" on storage.objects;
create policy "course_thumbnails_bucket_admin" on storage.objects for all to authenticated
  using (bucket_id = 'course-thumbnails' and public.is_admin())
  with check (bucket_id = 'course-thumbnails' and public.is_admin());

-- ---------- video-thumbnails ----------
drop policy if exists "video_thumbnails_bucket_select" on storage.objects;
create policy "video_thumbnails_bucket_select" on storage.objects for select to authenticated
  using (bucket_id = 'video-thumbnails' and public.is_active_user());
drop policy if exists "video_thumbnails_bucket_staff" on storage.objects;
create policy "video_thumbnails_bucket_staff" on storage.objects for insert to authenticated
  with check (
    bucket_id = 'video-thumbnails' and (
      public.is_admin()
      or ((storage.foldername(name))[1] = auth.uid()::text and public.is_teacher())
    )
  );
drop policy if exists "video_thumbnails_bucket_delete" on storage.objects;
create policy "video_thumbnails_bucket_delete" on storage.objects for delete to authenticated
  using (
    bucket_id = 'video-thumbnails' and (
      public.is_admin()
      or ((storage.foldername(name))[1] = auth.uid()::text and public.is_teacher())
    )
  );

