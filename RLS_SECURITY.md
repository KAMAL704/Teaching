# Row Level Security & Access Control (Phase 1)

## Defense-in-Depth Principles

1. **Zero trust on client input**: Client requests never determine `role`, `is_active`, or administrative IDs.
2. **Database trigger enforcement**:
   - `on_auth_user_created` → `public.handle_new_user()` unconditionally sets `role = 'student'` and ignores `raw_user_meta_data->>'role'`.
   - `trg_profiles_protect_columns` blocks authenticated users from editing `id`, `role`, `is_active`, `email`, `deleted_at`, or `created_at`. Admins are also blocked from demoting or deactivating themselves.
   - `trg_student_profiles_protect_columns` allows students to edit only `guardian_name` and `guardian_phone`.
   - `trg_teacher_profiles_protect_columns` allows teachers to edit only `qualification` and `specialization`.
   - `trg_profiles_audit` records profile creation, role changes, status changes, and soft deletions into append-only `public.audit_logs`.
3. **Force RLS**: `ENABLE ROW LEVEL SECURITY` and `FORCE ROW LEVEL SECURITY` are enabled on all Phase 1 tables (`profiles`, `student_profiles`, `teacher_profiles`, `audit_logs`).
4. **No anonymous grants**: All table privileges are explicitly revoked from `anon`.

## Helper Functions (`SECURITY DEFINER`, `search_path = public`)

| Function | Purpose |
|---|---|
| `public.is_active_user()` | True only if caller exists in `profiles` with `is_active = true` and `deleted_at IS NULL`. |
| `public.current_user_role()` | Returns active caller's `user_role`, else `NULL`. |
| `public.is_admin()` | True only for active, non-deleted `admin`. |
| `public.is_teacher()` | True only for active, non-deleted `teacher`. |
| `public.is_student()` | True only for active, non-deleted `student`. |

## Table Policy Matrix (Phase 1)

| Table | SELECT | INSERT | UPDATE | DELETE |
|---|---|---|---|---|
| `profiles` | Own row (even if suspended, so UI shows suspension screen) or Admin | Trigger / `service_role` only | Own active row (safe columns via trigger) or Admin | Denied (soft delete via Edge Function) |
| `student_profiles` | Own active row or Admin | Trigger / Admin / `service_role` | Own active row (guardian fields via trigger) or Admin | Denied |
| `teacher_profiles` | Own active row or Admin | Admin / `service_role` | Own active row (qualification/specialization via trigger) or Admin | Denied |
| `audit_logs` | Admin only | Trigger / `service_role` only | Denied | Denied |

## Storage Policies (Phase 1)

| Bucket | Public | Size Limit | Allowed MIME | Policy |
|---|---|---|---|---|
| `student-avatars` | No | 2 MiB | `image/jpeg`, `image/png`, `image/webp` | Active student owns `<uid>/*`; Admin full access |
| `teacher-avatars` | No | 2 MiB | `image/jpeg`, `image/png`, `image/webp` | Active teacher owns `<uid>/*`; Admin full access |

## Automated RLS Tests

See [supabase/tests/phase1_rls_test.sql](supabase/tests/phase1_rls_test.sql) (12 pgTAP assertions covering signup escalation, cross-user reads, self-promotion, suspension isolation, and audit log protection).

