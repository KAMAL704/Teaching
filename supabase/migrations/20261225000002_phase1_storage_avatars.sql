-- =============================================================================
-- Smart Coaching Platform - Phase 1 Storage Migration
-- Private Avatar Storage Buckets & Strict RLS Policies
-- =============================================================================

-- Create private buckets for student and teacher avatars (2 MiB max, image MIME types only)
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
  (
    'student-avatars',
    'student-avatars',
    false,
    2097152,
    array['image/jpeg', 'image/png', 'image/webp']
  ),
  (
    'teacher-avatars',
    'teacher-avatars',
    false,
    2097152,
    array['image/jpeg', 'image/png', 'image/webp']
  )
on conflict (id) do update set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

-- Path convention: <bucket>/<user_uuid>/<random_uuid>.<ext>

-- ---------- student-avatars policies ----------
drop policy if exists "student_avatars_select_own_or_admin" on storage.objects;
create policy "student_avatars_select_own_or_admin"
  on storage.objects for select
  to authenticated
  using (
    bucket_id = 'student-avatars'
    and (
      ((storage.foldername(name))[1] = auth.uid()::text and public.is_active_user())
      or public.is_admin()
    )
  );

drop policy if exists "student_avatars_insert_own_or_admin" on storage.objects;
create policy "student_avatars_insert_own_or_admin"
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'student-avatars'
    and (
      ((storage.foldername(name))[1] = auth.uid()::text and public.is_student())
      or public.is_admin()
    )
  );

drop policy if exists "student_avatars_update_own_or_admin" on storage.objects;
create policy "student_avatars_update_own_or_admin"
  on storage.objects for update
  to authenticated
  using (
    bucket_id = 'student-avatars'
    and (
      ((storage.foldername(name))[1] = auth.uid()::text and public.is_student())
      or public.is_admin()
    )
  )
  with check (
    bucket_id = 'student-avatars'
    and (
      ((storage.foldername(name))[1] = auth.uid()::text and public.is_student())
      or public.is_admin()
    )
  );

drop policy if exists "student_avatars_delete_own_or_admin" on storage.objects;
create policy "student_avatars_delete_own_or_admin"
  on storage.objects for delete
  to authenticated
  using (
    bucket_id = 'student-avatars'
    and (
      ((storage.foldername(name))[1] = auth.uid()::text and public.is_student())
      or public.is_admin()
    )
  );

-- ---------- teacher-avatars policies ----------
drop policy if exists "teacher_avatars_select_own_or_admin" on storage.objects;
create policy "teacher_avatars_select_own_or_admin"
  on storage.objects for select
  to authenticated
  using (
    bucket_id = 'teacher-avatars'
    and (
      ((storage.foldername(name))[1] = auth.uid()::text and public.is_active_user())
      or public.is_admin()
    )
  );

drop policy if exists "teacher_avatars_insert_own_or_admin" on storage.objects;
create policy "teacher_avatars_insert_own_or_admin"
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'teacher-avatars'
    and (
      ((storage.foldername(name))[1] = auth.uid()::text and public.is_teacher())
      or public.is_admin()
    )
  );

drop policy if exists "teacher_avatars_update_own_or_admin" on storage.objects;
create policy "teacher_avatars_update_own_or_admin"
  on storage.objects for update
  to authenticated
  using (
    bucket_id = 'teacher-avatars'
    and (
      ((storage.foldername(name))[1] = auth.uid()::text and public.is_teacher())
      or public.is_admin()
    )
  )
  with check (
    bucket_id = 'teacher-avatars'
    and (
      ((storage.foldername(name))[1] = auth.uid()::text and public.is_teacher())
      or public.is_admin()
    )
  );

drop policy if exists "teacher_avatars_delete_own_or_admin" on storage.objects;
create policy "teacher_avatars_delete_own_or_admin"
  on storage.objects for delete
  to authenticated
  using (
    bucket_id = 'teacher-avatars'
    and (
      ((storage.foldername(name))[1] = auth.uid()::text and public.is_teacher())
      or public.is_admin()
    )
  );

