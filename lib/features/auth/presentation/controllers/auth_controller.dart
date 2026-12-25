import 'dart:async';
import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;
import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import '../../../../core/errors/app_exception.dart';
import '../../../../core/services/supabase_service.dart';
import '../../data/auth_repository.dart';
import '../../data/profile_repository.dart';
import '../../domain/auth_state.dart';

final supabaseClientProvider = Provider<SupabaseClient>(
  (ref) => SupabaseService.client,
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(supabaseClientProvider)),
);

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(ref.watch(supabaseClientProvider)),
);

final authControllerProvider = NotifierProvider<AuthController, AppAuthState>(
  AuthController.new,
);

class AuthController extends Notifier<AppAuthState> {
  StreamSubscription<sb.AuthState>? _authSub;

  AuthRepository get _authRepo => ref.read(authRepositoryProvider);
  ProfileRepository get _profileRepo => ref.read(profileRepositoryProvider);

  @override
  AppAuthState build() {
    _authSub?.cancel();
    _authSub = _authRepo.onAuthStateChange.listen(_handleAuthEvent);
    ref.onDispose(() {
      _authSub?.cancel();
    });

    // Hydrate current session asynchronously after initial state.
    Future.microtask(_bootstrapSession);
    return const AuthLoading();
  }

  Future<void> _bootstrapSession() async {
    final user = _authRepo.currentUser;
    if (user == null) {
      state = const AuthUnauthenticated();
      return;
    }
    await _loadProfile(user.id);
  }

  Future<void> _handleAuthEvent(sb.AuthState event) async {
    switch (event.event) {
      case AuthChangeEvent.passwordRecovery:
        state = const AuthPasswordRecovery();
      case AuthChangeEvent.signedOut:
        state = const AuthUnauthenticated();
      case AuthChangeEvent.signedIn:
      case AuthChangeEvent.userUpdated:
      case AuthChangeEvent.tokenRefreshed:
        if (state is AuthPasswordRecovery &&
            event.event == AuthChangeEvent.tokenRefreshed) {
          return;
        }
        final userId = event.session?.user.id;
        if (userId != null) {
          await _loadProfile(userId, silentIfSameUser: event.event == AuthChangeEvent.tokenRefreshed);
        }
      default:
        break;
    }
  }

  Future<void> _loadProfile(String userId, {bool silentIfSameUser = false}) async {
    if (!silentIfSameUser) {
      state = const AuthLoading(message: 'Loading your account...');
    }
    try {
      final bundle = await _profileRepo.fetchOwnProfileBundle(userId);
      if (!bundle.profile.isAccountUsable) {
        state = AuthSuspended(profile: bundle.profile);
        return;
      }
      state = AuthAuthenticated(
        profile: bundle.profile,
        studentProfile: bundle.studentProfile,
        teacherProfile: bundle.teacherProfile,
        avatarSignedUrl: bundle.avatarSignedUrl,
      );
    } on AppException catch (e) {
      state = AuthFailure(message: e.message);
    } catch (_) {
      state = const AuthFailure(
        message: 'Could not load your profile. Please check your connection and retry.',
      );
    }
  }

  Future<void> refreshProfile() async {
    final user = _authRepo.currentUser;
    if (user == null) {
      state = const AuthUnauthenticated();
      return;
    }
    await _loadProfile(user.id);
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _authRepo.signInWithEmail(
      email: email,
      password: password,
    );
    final userId = response.user?.id;
    if (userId != null) {
      await _loadProfile(userId);
    }
  }

  Future<bool> signUpStudent({
    required String fullName,
    required String email,
    required String password,
    String? phone,
  }) async {
    final response = await _authRepo.signUpStudent(
      fullName: fullName,
      email: email,
      password: password,
      phone: phone,
    );
    final hasSession = response.session != null;
    if (hasSession && response.user != null) {
      await _loadProfile(response.user!.id);
    }
    return hasSession;
  }

  Future<void> sendPasswordReset(String email) {
    return _authRepo.sendPasswordResetEmail(email);
  }

  Future<void> resendVerification(String email) {
    return _authRepo.resendVerificationEmail(email);
  }

  Future<void> completePasswordReset(String newPassword) async {
    await _authRepo.updatePassword(newPassword);
    final user = _authRepo.currentUser;
    if (user != null) {
      await _loadProfile(user.id);
    } else {
      state = const AuthUnauthenticated();
    }
  }

  Future<void> updateProfile({
    required String fullName,
    String? phone,
    String? guardianName,
    String? guardianPhone,
    String? qualification,
    String? specialization,
  }) async {
    final current = state;
    if (current is! AuthAuthenticated) return;

    final updated = await _profileRepo.updateBasicProfile(
      userId: current.profile.id,
      fullName: fullName,
      phone: phone,
    );

    var studentProfile = current.studentProfile;
    var teacherProfile = current.teacherProfile;

    if (current.studentProfile != null) {
      studentProfile = await _profileRepo.updateStudentGuardianDetails(
        userId: current.profile.id,
        guardianName: guardianName,
        guardianPhone: guardianPhone,
      );
    }
    if (current.teacherProfile != null) {
      teacherProfile = await _profileRepo.updateTeacherDetails(
        userId: current.profile.id,
        qualification: qualification,
        specialization: specialization,
      );
    }

    state = current.copyWith(
      profile: updated,
      studentProfile: studentProfile,
      teacherProfile: teacherProfile,
    );
  }

  Future<void> uploadAvatar({
    required Uint8List bytes,
    required String fileExtension,
  }) async {
    final current = state;
    if (current is! AuthAuthenticated) return;

    final result = await _profileRepo.uploadAvatar(
      profile: current.profile,
      bytes: bytes,
      fileExtension: fileExtension,
    );

    state = current.copyWith(
      profile: current.profile.copyWith(avatarUrl: result.objectPath),
      avatarSignedUrl: result.signedUrl,
    );
  }

  Future<void> signOut() async {
    await _authRepo.signOut();
    state = const AuthUnauthenticated();
  }
}

