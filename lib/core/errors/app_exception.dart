import 'package:supabase_flutter/supabase_flutter.dart';

/// Base application failure with a user-safe message and optional diagnostic code.
class AppException implements Exception {
  const AppException(this.message, {this.code, this.cause});

  final String message;
  final String? code;
  final Object? cause;

  factory AppException.fromObject(Object error) {
    if (error is AppException) return error;
    if (error is AuthException) {
      return AppException(_mapAuthError(error), code: error.code, cause: error);
    }
    if (error is PostgrestException) {
      return AppException(
        _mapPostgrestError(error),
        code: error.code,
        cause: error,
      );
    }
    if (error is StorageException) {
      return AppException(
        error.message.isNotEmpty
            ? error.message
            : 'Storage operation failed. Please try again.',
        code: error.statusCode,
        cause: error,
      );
    }
    return AppException(
      'An unexpected error occurred. Please try again.',
      cause: error,
    );
  }

  static String _mapAuthError(AuthException error) {
    final msg = error.message.toLowerCase();
    if (msg.contains('invalid login credentials')) {
      return 'Invalid email or password. Please check your credentials.';
    }
    if (msg.contains('email not confirmed')) {
      return 'Please verify your email address before signing in.';
    }
    if (msg.contains('user already registered')) {
      return 'An account with this email already exists.';
    }
    if (msg.contains('rate limit')) {
      return 'Too many attempts. Please wait a moment and try again.';
    }
    if (msg.contains('user is banned')) {
      return 'Your account has been suspended. Please contact your institute administrator.';
    }
    if (msg.contains('weak password') || msg.contains('password should be')) {
      return 'Password does not meet security requirements (minimum 8 characters).';
    }
    return error.message;
  }

  static String _mapPostgrestError(PostgrestException error) {
    final msg = error.message;
    if (msg.contains('Unauthorized:')) {
      return msg;
    }
    if (error.code == '42501') {
      return 'You do not have permission to perform this action.';
    }
    if (error.code == '23505') {
      return 'A record with this unique value already exists.';
    }
    if (error.code == 'PGRST116') {
      return 'The requested record could not be found.';
    }
    return msg.isNotEmpty
        ? msg
        : 'Unable to complete database request. Please try again.';
  }

  @override
  String toString() => message;
}

