# Smart Coaching – EdTech Management & Online Learning Platform

One **Flutter** codebase (Android, iOS, Web) powered by a centralized **Supabase** backend (PostgreSQL, Auth, Storage, RLS, Edge Functions, Realtime) with three strictly isolated role-based panels:

1. **Student Panel**
2. **Teacher Panel**
3. **Super Admin Panel**

## Current Implementation Status

| Phase | Scope | Status |
|---|---|---|
| **Phase 1** | Flutter setup, Supabase init, Auth flows, Profiles, Roles, RLS, Edge Functions (`create-user`, `update-user-role`, `deactivate-user`), Responsive navigation shells | **Complete** |
| Phase 2 | Admin panel CRUD (Students, Teachers, Courses, Subjects, Chapters, Batches) | Pending |
| Phase 3 | Student & Teacher dashboards, Live Classes (100ms/Agora), Recorded Classes (Mux/Cloudflare) | Pending |
| Phase 4 | PDF/JPG uploads, private storage, secure viewer with dynamic watermark | Pending |
| Phase 5 | Live Test engine, Offline Tests, Previous Year Papers, Results & Analytics | Pending |
| Phase 6 | Offline Practice (Drift/SQLite), idempotent sync queue | Pending |
| Phase 7 | Notifications (FCM + Realtime), Payments (Razorpay), Reports, Audit Logs | Pending |
| Phase 8 | End-to-end testing, CI/CD, production deployment | Pending |

## Project Structure

```text
lib/
  main.dart
  app.dart
  core/           # Config, constants, errors, routing, services, theme, widgets
  features/
    auth/         # Domain, repositories, Riverpod controller, auth screens
    student/      # Student dashboard & upcoming modules
    teacher/      # Teacher dashboard & upcoming modules
    admin/        # Admin dashboard (live DB user counts) & upcoming modules
  shared/         # Freezed models, role shell scaffold, profile view
supabase/
  config.toml
  migrations/     # Version-controlled PostgreSQL migrations & RLS
  functions/      # Deno/TypeScript Edge Functions
  tests/          # pgTAP automated RLS tests
```

## Quick Start

```bash
cp .env.example .env
# Edit .env with your SUPABASE_URL and SUPABASE_ANON_KEY

flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run --dart-define-from-file=.env
```

See [SETUP.md](SETUP.md), [ENVIRONMENT_VARIABLES.md](ENVIRONMENT_VARIABLES.md), and [RLS_SECURITY.md](RLS_SECURITY.md) for full details.
