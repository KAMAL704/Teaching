import '../../../shared/models/student_profile.dart';
import '../../../shared/models/teacher_profile.dart';
import '../../../shared/models/user_profile.dart';
import '../../../shared/models/user_role.dart';

sealed class AppAuthState {
  const AppAuthState();

  UserProfile? get profileOrNull => switch (this) {
    AuthAuthenticated(:final profile) => profile,
    AuthSuspended(:final profile) => profile,
    _ => null,
  };

  UserRole? get roleOrNull => profileOrNull?.role;
}

class AuthInitial extends AppAuthState {
  const AuthInitial();
}

class AuthLoading extends AppAuthState {
  const AuthLoading({this.message = 'Checking session...'});
  final String message;
}

class AuthUnauthenticated extends AppAuthState {
  const AuthUnauthenticated();
}

class AuthPasswordRecovery extends AppAuthState {
  const AuthPasswordRecovery();
}

class AuthAuthenticated extends AppAuthState {
  const AuthAuthenticated({
    required this.profile,
    this.studentProfile,
    this.teacherProfile,
    this.avatarSignedUrl,
  });

  final UserProfile profile;
  final StudentProfile? studentProfile;
  final TeacherProfile? teacherProfile;
  final String? avatarSignedUrl;

  AuthAuthenticated copyWith({
    UserProfile? profile,
    StudentProfile? studentProfile,
    TeacherProfile? teacherProfile,
    String? avatarSignedUrl,
    bool clearAvatarUrl = false,
  }) {
    return AuthAuthenticated(
      profile: profile ?? this.profile,
      studentProfile: studentProfile ?? this.studentProfile,
      teacherProfile: teacherProfile ?? this.teacherProfile,
      avatarSignedUrl: clearAvatarUrl
          ? null
          : (avatarSignedUrl ?? this.avatarSignedUrl),
    );
  }
}

class AuthSuspended extends AppAuthState {
  const AuthSuspended({required this.profile});
  final UserProfile profile;
}

class AuthFailure extends AppAuthState {
  const AuthFailure({required this.message});
  final String message;
}

