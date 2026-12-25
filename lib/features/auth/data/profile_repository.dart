import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../../../shared/models/student_profile.dart';
import '../../../shared/models/teacher_profile.dart';
import '../../../shared/models/user_profile.dart';
import '../../../shared/models/user_role.dart';

class ProfileBundle {
  const ProfileBundle({
    required this.profile,
    this.studentProfile,
    this.teacherProfile,
    this.avatarSignedUrl,
  });

  final UserProfile profile;
  final StudentProfile? studentProfile;
  final TeacherProfile? teacherProfile;
  final String? avatarSignedUrl;
}

/// Repository for loading and updating authenticated user profiles and avatars.
class ProfileRepository {
  ProfileRepository(this._client);

  final SupabaseClient _client;
  static const _uuid = Uuid();

  Future<ProfileBundle> fetchOwnProfileBundle(String userId) async {
    try {
      final profileRow = await _client
          .from(AppConstants.profilesTable)
          .select()
          .eq('id', userId)
          .single();

      final profile = UserProfile.fromJson(profileRow);

      // Suspended/deleted users only receive their base profile so the app can
      // show the suspension notice without querying protected extension tables.
      if (!profile.isAccountUsable) {
        return ProfileBundle(profile: profile);
      }

      StudentProfile? studentProfile;
      TeacherProfile? teacherProfile;

      if (profile.role == UserRole.student) {
        final sp = await _client
            .from(AppConstants.studentProfilesTable)
            .select()
            .eq('user_id', userId)
            .maybeSingle();
        if (sp != null) studentProfile = StudentProfile.fromJson(sp);
      } else if (profile.role == UserRole.teacher) {
        final tp = await _client
            .from(AppConstants.teacherProfilesTable)
            .select()
            .eq('user_id', userId)
            .maybeSingle();
        if (tp != null) teacherProfile = TeacherProfile.fromJson(tp);
      }

      final signedUrl = await createAvatarSignedUrl(
        role: profile.role,
        objectPath: profile.avatarUrl,
      );

      return ProfileBundle(
        profile: profile,
        studentProfile: studentProfile,
        teacherProfile: teacherProfile,
        avatarSignedUrl: signedUrl,
      );
    } catch (e) {
      throw AppException.fromObject(e);
    }
  }

  Future<UserProfile> updateBasicProfile({
    required String userId,
    required String fullName,
    String? phone,
  }) async {
    try {
      final cleanPhone = phone?.trim();
      final row = await _client
          .from(AppConstants.profilesTable)
          .update({
            'full_name': fullName.trim(),
            'phone': (cleanPhone == null || cleanPhone.isEmpty)
                ? null
                : cleanPhone,
          })
          .eq('id', userId)
          .select()
          .single();
      return UserProfile.fromJson(row);
    } catch (e) {
      throw AppException.fromObject(e);
    }
  }

  Future<StudentProfile> updateStudentGuardianDetails({
    required String userId,
    String? guardianName,
    String? guardianPhone,
  }) async {
    try {
      final cleanName = guardianName?.trim();
      final cleanPhone = guardianPhone?.trim();
      final row = await _client
          .from(AppConstants.studentProfilesTable)
          .update({
            'guardian_name': (cleanName == null || cleanName.isEmpty)
                ? null
                : cleanName,
            'guardian_phone': (cleanPhone == null || cleanPhone.isEmpty)
                ? null
                : cleanPhone,
          })
          .eq('user_id', userId)
          .select()
          .single();
      return StudentProfile.fromJson(row);
    } catch (e) {
      throw AppException.fromObject(e);
    }
  }

  Future<TeacherProfile> updateTeacherDetails({
    required String userId,
    String? qualification,
    String? specialization,
  }) async {
    try {
      final cleanQual = qualification?.trim();
      final cleanSpec = specialization?.trim();
      final row = await _client
          .from(AppConstants.teacherProfilesTable)
          .update({
            'qualification': (cleanQual == null || cleanQual.isEmpty)
                ? null
                : cleanQual,
            'specialization': (cleanSpec == null || cleanSpec.isEmpty)
                ? null
                : cleanSpec,
          })
          .eq('user_id', userId)
          .select()
          .single();
      return TeacherProfile.fromJson(row);
    } catch (e) {
      throw AppException.fromObject(e);
    }
  }

  String _bucketForRole(UserRole role) {
    return role == UserRole.teacher
        ? AppConstants.teacherAvatarsBucket
        : AppConstants.studentAvatarsBucket;
  }

  Future<({String objectPath, String? signedUrl})> uploadAvatar({
    required UserProfile profile,
    required Uint8List bytes,
    required String fileExtension,
  }) async {
    final ext = fileExtension.toLowerCase().replaceFirst('.', '');
    if (!AppConstants.allowedAvatarExtensions.contains(ext)) {
      throw const AppException(
        'Only JPG, PNG, and WebP images are supported for profile photos.',
      );
    }
    if (bytes.length > AppConstants.maxAvatarBytes) {
      throw const AppException('Profile photo must be smaller than 2 MB.');
    }

    final contentType = switch (ext) {
      'png' => 'image/png',
      'webp' => 'image/webp',
      _ => 'image/jpeg',
    };

    final bucket = _bucketForRole(profile.role);
    final objectPath = '${profile.id}/${_uuid.v4()}.$ext';

    try {
      await _client.storage
          .from(bucket)
          .uploadBinary(
            objectPath,
            bytes,
            fileOptions: FileOptions(contentType: contentType, upsert: false),
          );

      await _client
          .from(AppConstants.profilesTable)
          .update({'avatar_url': objectPath})
          .eq('id', profile.id);

      // Best-effort cleanup of previous avatar object.
      final previous = profile.avatarUrl;
      if (previous != null && previous.isNotEmpty && previous != objectPath) {
        try {
          await _client.storage.from(bucket).remove([previous]);
        } catch (_) {
          // Non-fatal cleanup error.
        }
      }

      final signedUrl = await createAvatarSignedUrl(
        role: profile.role,
        objectPath: objectPath,
      );
      return (objectPath: objectPath, signedUrl: signedUrl);
    } catch (e) {
      throw AppException.fromObject(e);
    }
  }

  Future<String?> createAvatarSignedUrl({
    required UserRole role,
    required String? objectPath,
  }) async {
    if (objectPath == null || objectPath.isEmpty) return null;
    try {
      return await _client.storage
          .from(_bucketForRole(role))
          .createSignedUrl(
            objectPath,
            AppConstants.avatarSignedUrlExpirySeconds,
          );
    } catch (_) {
      return null;
    }
  }
}

