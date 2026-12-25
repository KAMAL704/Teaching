/// Runtime configuration read from compile-time `--dart-define` flags.
///
/// Pass values with:
/// `flutter run --dart-define-from-file=.env`
///
/// SECURITY: Never pass `SUPABASE_SERVICE_ROLE_KEY` or any secret API key
/// into the Flutter client. Only public URL and publishable/anon keys belong
/// here.
class AppConfig {
  const AppConfig._();

  // Default values point to the project's PUBLIC URL and PUBLIC publishable key
  // (safe for client apps; all access is enforced by PostgreSQL RLS).
  // Override anytime with `--dart-define-from-file=.env` for staging/other envs.
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://qngtfcgnmbekvazzcdrr.supabase.co',
  );
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_6wkhjekFhGM20XW8CJHmAA_gp0hZuWu',
  );
  static const String appEnv = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );
  static const String appName = String.fromEnvironment(
    'APP_NAME',
    defaultValue: 'Smart Coaching',
  );
  static const String authRedirectUrl = String.fromEnvironment(
    'AUTH_REDIRECT_URL',
    defaultValue: 'smartcoaching://auth-callback',
  );
  static const String passwordResetRedirectUrl = String.fromEnvironment(
    'PASSWORD_RESET_REDIRECT_URL',
    defaultValue: 'smartcoaching://reset-password',
  );

  static bool get hasSupabaseConfig {
    final url = supabaseUrl.trim();
    final key = supabaseAnonKey.trim();
    if (url.isEmpty || key.isEmpty) return false;
    if (url.contains('YOUR_PROJECT_REF') || key.contains('YOUR_SUPABASE_')) {
      return false;
    }
    final uri = Uri.tryParse(url);
    return uri != null && (uri.scheme == 'https' || uri.scheme == 'http');
  }

  static bool get isProduction => appEnv.toLowerCase() == 'production';
}

