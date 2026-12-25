# Setup Instructions (Phase 1)

## Prerequisites

- Flutter 3.44+ (Dart 3.12+)
- Supabase CLI (`brew install supabase/tap/supabase`)
- A Supabase project (or Docker Desktop for local Supabase development)

## 1. Install Flutter Dependencies & Generate Models

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

## 2. Configure Environment Variables

```bash
cp .env.example .env
```

Fill in **only** public client values in `.env`:
- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`

**Never** place `SUPABASE_SERVICE_ROLE_KEY` in the Flutter `.env` file.

## 3. Apply Supabase Migrations & Storage Policies

### Remote Supabase Project

```bash
supabase login
supabase link --project-ref YOUR_PROJECT_REF
supabase db push
```

### Local Supabase (requires Docker)

```bash
supabase start
supabase db reset
supabase test db
```

## 4. Deploy Phase 1 Edge Functions

```bash
supabase functions deploy create-user
supabase functions deploy update-user-role
supabase functions deploy deactivate-user
```

## 5. Bootstrap Your First Super Admin

Because self-registration ALWAYS creates a `student` account (enforced by database trigger), promote your initial admin account once from the **Supabase SQL Editor** (trusted `postgres` session):

1. Create a user via Supabase Auth Dashboard (or register via the app).
2. Run in SQL Editor:

```sql
update public.profiles
set role = 'admin'
where email = 'admin@yourinstitute.com';

delete from public.student_profiles
where user_id = (
  select id from public.profiles where email = 'admin@yourinstitute.com'
);
```

From that point onward, create all additional teachers, students, and admins via the `create-user` Edge Function.

## 6. Configure Deep Links for Auth Redirects

- Add redirect URLs in **Supabase Dashboard → Authentication → URL Configuration**:
  - `smartcoaching://auth-callback`
  - `smartcoaching://reset-password`
  - `http://localhost:3000`
  - `http://localhost:3000/auth/reset-password`

## 7. Run the Application

```bash
# Web
flutter run -d chrome --dart-define-from-file=.env

# Android / iOS
flutter run --dart-define-from-file=.env
```

## 8. Run Tests & Analysis

```bash
flutter analyze
flutter test
supabase test db   # requires local Supabase stack with Docker
```

