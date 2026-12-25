class AppConstants {
  const AppConstants._();

  static const String instituteName = 'Smart Coaching';
  static const String instituteTagline =
      'Complete Coaching Institute & Online Learning Platform';

  // Responsive breakpoints (logical pixels)
  static const double mobileBreakpoint = 640;
  static const double tabletBreakpoint = 1024;
  static const double desktopBreakpoint = 1280;

  // Storage buckets (Phase 1)
  static const String studentAvatarsBucket = 'student-avatars';
  static const String teacherAvatarsBucket = 'teacher-avatars';

  // Avatar upload constraints (matching Supabase bucket limits)
  static const int maxAvatarBytes = 2 * 1024 * 1024; // 2 MiB
  static const List<String> allowedAvatarExtensions = ['jpg', 'jpeg', 'png', 'webp'];

  // Signed URL expiry for private avatars (seconds)
  static const int avatarSignedUrlExpirySeconds = 3600;

  // Table names
  static const String profilesTable = 'profiles';
  static const String studentProfilesTable = 'student_profiles';
  static const String teacherProfilesTable = 'teacher_profiles';
  static const String auditLogsTable = 'audit_logs';

  // Theme preference key
  static const String themeModeKey = 'smart_coaching_theme_mode';
}

