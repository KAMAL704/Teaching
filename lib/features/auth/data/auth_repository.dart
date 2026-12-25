import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/config/app_config.dart';
import '../../../core/errors/app_exception.dart';

/// Encapsulates all Supabase Auth operations.
class AuthRepository {
  AuthRepository(this._client);

  final SupabaseClient _client;

  Session? get currentSession => _client.auth.currentSession;
  User? get currentUser => _client.auth.currentUser;

  Stream<AuthState> get onAuthStateChange => _client.auth.onAuthStateChange;

  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      return await _client.auth.signInWithPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );
    } catch (e) {
      throw AppException.fromObject(e);
    }
  }

  /// Student self-registration.
  ///
  /// SECURITY: No role parameter is accepted or transmitted. The PostgreSQL
  /// trigger `handle_new_user()` unconditionally assigns `role = 'student'`.
  Future<AuthResponse> signUpStudent({
    required String fullName,
    required String email,
    required String password,
    String? phone,
  }) async {
    try {
      final cleanPhone = phone?.trim();
      return await _client.auth.signUp(
        email: email.trim().toLowerCase(),
        password: password,
        emailRedirectTo: AppConfig.authRedirectUrl,
        data: {
          'full_name': fullName.trim(),
          if (cleanPhone != null && cleanPhone.isNotEmpty) 'phone': cleanPhone,
        },
      );
    } catch (e) {
      throw AppException.fromObject(e);
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(
        email.trim().toLowerCase(),
        redirectTo: AppConfig.passwordResetRedirectUrl,
      );
    } catch (e) {
      throw AppException.fromObject(e);
    }
  }

  Future<void> resendVerificationEmail(String email) async {
    try {
      await _client.auth.resend(
        type: OtpType.signup,
        email: email.trim().toLowerCase(),
        emailRedirectTo: AppConfig.authRedirectUrl,
      );
    } catch (e) {
      throw AppException.fromObject(e);
    }
  }

  Future<void> updatePassword(String newPassword) async {
    try {
      await _client.auth.updateUser(UserAttributes(password: newPassword));
    } catch (e) {
      throw AppException.fromObject(e);
    }
  }

  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } catch (e) {
      throw AppException.fromObject(e);
    }
  }
}

