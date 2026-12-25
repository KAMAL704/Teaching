# Storage Configuration

All 8 Supabase Storage buckets are **private (`public = false`)** with strict MIME type allowlists, file size limits, and path-scoped Storage RLS policies.

| Bucket | Public | Size Limit | Allowed MIME Types | Access Pattern |
|---|---|---|---|---|
| `student-avatars` | No | 2 MiB | `image/jpeg`, `image/png`, `image/webp` | Student owns `<uid>/*`; Admin full access |
| `teacher-avatars` | No | 2 MiB | `image/jpeg`, `image/png`, `image/webp` | Teacher owns `<uid>/*`; Admin full access |
| `study-materials` | No | 50 MiB | `application/pdf`, `image/jpeg`, `image/png`, `image/webp` | Teacher uploads `<uid>/*`; Admin manages; Student access via short-lived signed URL from Edge Function after access logging |
| `assignment-submissions` | No | 25 MiB | `application/pdf`, `image/jpeg`, `image/png`, `image/webp` | Student uploads `<uid>/*`; assigned teachers & Admin read |
| `question-papers` | No | 50 MiB | `application/pdf`, `image/jpeg`, `image/png` | Teacher/Admin manage; authorized student delivery via Edge Function |
| `answer-sheets` | No | 25 MiB | `application/pdf`, `image/jpeg`, `image/png` | Student uploads `<uid>/*`; assigned teachers & Admin read |
| `course-thumbnails` | No | 5 MiB | `image/jpeg`, `image/png`, `image/webp` | Active users read; Admin manages |
| `video-thumbnails` | No | 5 MiB | `image/jpeg`, `image/png`, `image/webp` | Active users read; Teacher/Admin upload |

Recorded lecture video files are **not** stored in Supabase Storage or PostgreSQL — metadata and provider IDs live in `public.recorded_classes` for Mux or Cloudflare Stream delivery.

