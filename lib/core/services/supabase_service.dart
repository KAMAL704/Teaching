import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/app_config.dart';

/// Centralized Supabase initialization wrapper.
class SupabaseService {
  SupabaseService._();

  static bool _initialized = false;

  static bool get isInitialized => _initialized;

  static SupabaseClient get client {
    if (!_initialized) {
      throw StateError(
        'Supabase is not initialized. Provide SUPABASE_URL and '
        'SUPABASE_ANON_KEY via --dart-define-from-file=.env.',
      );
    }
    return Supabase.instance.client;
  }

  static Future<bool> initializeIfConfigured() async {
    if (!AppConfig.hasSupabaseConfig) {
      debugPrint(
        '[SupabaseService] Missing SUPABASE_URL / SUPABASE_ANON_KEY. '
        'Launching setup screen.',
      );
      return false;
    }

    await Supabase.initialize(
      url: AppConfig.supabaseUrl.trim(),
      publishableKey: AppConfig.supabaseAnonKey.trim(),
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
      ),
      debug: !AppConfig.isProduction && kDebugMode,
    );

    _initialized = true;
    return true;
  }
}
