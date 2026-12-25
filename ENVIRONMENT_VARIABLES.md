# Environment Variables

## Flutter Client (`.env` — safe public values only)

Passed via `--dart-define-from-file=.env` at compile/run time.

| Variable | Required | Description |
|---|---|---|
| `SUPABASE_URL` | Yes | Your Supabase project API URL (`https://<ref>.supabase.co`). |
| `SUPABASE_ANON_KEY` | Yes | Public anon/publishable key. Safe only because RLS protects every table and bucket. |
| `APP_ENV` | No | `development`, `staging`, or `production`. Default: `development`. |
| `APP_NAME` | No | Display title. Default: `Smart Coaching`. |
| `AUTH_REDIRECT_URL` | No | Email confirmation redirect URL. Default: `smartcoaching://auth-callback`. |
| `PASSWORD_RESET_REDIRECT_URL` | No | Password reset redirect URL. Default: `smartcoaching://reset-password`. |
| `SENTRY_DSN` | No | Planned for Phase 8 error monitoring. |

## Supabase Edge Functions (`supabase/.env.local` — SERVER ONLY)

These secrets are injected into Supabase Edge Functions via `supabase secrets set --env-file supabase/.env.local` and **MUST NEVER** be included in Flutter code or committed to git.

| Variable | Phase | Description |
|---|---|---|
| `SUPABASE_URL` | 1 | Automatically available in deployed Edge Functions. |
| `SUPABASE_ANON_KEY` | 1 | Automatically available in deployed Edge Functions. |
| `SUPABASE_SERVICE_ROLE_KEY` | 1 | Privileged backend key used strictly inside verified admin/server Edge Functions. |
| `HMS_ACCESS_KEY`, `HMS_SECRET` | 3 | 100ms live class room/token credentials (planned). |
| `MUX_TOKEN_ID`, `MUX_TOKEN_SECRET`, `MUX_WEBHOOK_SECRET` | 3 | Mux recorded video credentials (planned). |
| `RAZORPAY_KEY_ID`, `RAZORPAY_KEY_SECRET`, `RAZORPAY_WEBHOOK_SECRET` | 7 | Payment processing credentials (planned). |
| `FCM_SERVICE_ACCOUNT_JSON` | 7 | Firebase Cloud Messaging push delivery (planned). |

