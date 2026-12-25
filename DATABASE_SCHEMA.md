# Database Schema Documentation

All tables use PostgreSQL `uuid` primary keys (`gen_random_uuid()`) and `timestamptz` timestamps, with **Row Level Security (`ENABLE` + `FORCE`)** enabled on every table.

## Migrations Applied

1. `20261225000001_phase1_core_auth_profiles_roles.sql` — Auth, profiles, roles, security triggers, audit logs, RLS helpers
2. `20261225000002_phase1_storage_avatars.sql` — Private avatar buckets & RLS
3. `20261225000003_complete_platform_schema.sql` — Academic, Live/Recorded, Exams, Assignments, Practice, Materials, Notifications, Payments, System Settings
4. `20261225000004_complete_rls_and_views.sql` — Authorization helpers, full RLS policies, `admin_dashboard_summary` view (`security_invoker = true`), Realtime publications
5. `20261225000005_complete_storage_buckets.sql` — Remaining 6 private storage buckets & policies

## Complete Table Inventory (41 Tables)

| Domain | Tables |
|---|---|
| User & Auth | `profiles`, `student_profiles`, `teacher_profiles` |
| Academic | `courses`, `subjects`, `chapters`, `batches`, `batch_students`, `teacher_assignments`, `course_enrollments` |
| Live & Recorded | `live_classes`, `class_attendance`, `recorded_classes`, `video_watch_progress` |
| Examination | `tests`, `test_questions`, `test_options`, `test_answer_keys` *(staff-only)*, `test_assignments`, `test_attempts`, `test_answers`, `test_results` |
| Offline Assignments | `offline_assignments`, `assignment_submissions`, `assignment_evaluations` |
| Offline Practice | `practice_sets`, `practice_questions`, `practice_attempts`, `practice_answers` |
| Study Materials | `study_materials`, `material_access_logs`, `material_bookmarks` |
| Notifications | `notifications`, `device_tokens`, `announcements` |
| Payments | `fee_plans`, `coupons`, `payments`, `payment_transactions` |
| Administration | `audit_logs`, `system_settings` |

## Key Security Designs

- **No role escalation**: `handle_new_user()` ignores client-supplied role metadata and assigns `student`; `protect_profile_columns()` blocks client edits to `role`, `is_active`, `email`, and `deleted_at`.
- **No answer leakage on live tests**: Correct answers live in `public.test_answer_keys`, which has zero SELECT access for students.
- **No client payment tampering**: `payments` and `payment_transactions` are read-only for students; only trusted `service_role` Edge Functions / verified webhooks can write them.
- **Idempotency**: Unique `idempotency_key` / `client_operation_id` columns on `test_attempts`, `assignment_submissions`, `practice_attempts`, `practice_answers`, and `payments`.
- **Analytics view**: `public.admin_dashboard_summary` uses `security_invoker = true` so RLS is never bypassed.

