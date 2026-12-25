import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../../../shared/models/user_role.dart';
import '../../auth/presentation/controllers/auth_controller.dart';

class AdminUserEntry {
  const AdminUserEntry({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    required this.isActive,
    required this.createdAt,
    this.phone,
    this.code,
    this.qualification,
    this.specialization,
    this.guardianName,
    this.guardianPhone,
    this.academicSession,
  });

  final String id;
  final String fullName;
  final String email;
  final String? phone;
  final UserRole role;
  final bool isActive;
  final DateTime createdAt;
  final String? code; // student_code or employee_code
  final String? qualification;
  final String? specialization;
  final String? guardianName;
  final String? guardianPhone;
  final String? academicSession;

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'SC';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

class CreatedUserResult {
  const CreatedUserResult({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    this.roleCode,
  });

  final String id;
  final String email;
  final String fullName;
  final UserRole role;
  final String? roleCode;
}

class AdminUserRepository {
  AdminUserRepository(this._client);

  final SupabaseClient _client;

  Future<List<AdminUserEntry>> fetchUsersByRole(UserRole role) async {
    try {
      final profiles = await _client
          .from(AppConstants.profilesTable)
          .select('id, full_name, email, phone, role, is_active, created_at, deleted_at')
          .eq('role', role.value)
          .isFilter('deleted_at', null)
          .order('created_at', ascending: false);

      final ids = profiles.map((p) => p['id'] as String).toList();
      final Map<String, Map<String, dynamic>> extByUser = {};

      if (ids.isNotEmpty && role == UserRole.teacher) {
        final rows = await _client
            .from(AppConstants.teacherProfilesTable)
            .select('user_id, employee_code, qualification, specialization')
            .inFilter('user_id', ids);
        for (final r in rows) {
          extByUser[r['user_id'] as String] = r;
        }
      } else if (ids.isNotEmpty && role == UserRole.student) {
        final rows = await _client
            .from(AppConstants.studentProfilesTable)
            .select('user_id, student_code, guardian_name, guardian_phone, academic_session')
            .inFilter('user_id', ids);
        for (final r in rows) {
          extByUser[r['user_id'] as String] = r;
        }
      }

      return profiles.map((p) {
        final id = p['id'] as String;
        final ext = extByUser[id];
        return AdminUserEntry(
          id: id,
          fullName: p['full_name'] as String,
          email: p['email'] as String,
          phone: p['phone'] as String?,
          role: UserRole.fromValue(p['role'] as String?),
          isActive: p['is_active'] as bool? ?? true,
          createdAt: DateTime.parse(p['created_at'] as String),
          code: role == UserRole.teacher
              ? (ext?['employee_code'] as String?)
              : (ext?['student_code'] as String?),
          qualification: ext?['qualification'] as String?,
          specialization: ext?['specialization'] as String?,
          guardianName: ext?['guardian_name'] as String?,
          guardianPhone: ext?['guardian_phone'] as String?,
          academicSession: ext?['academic_session'] as String?,
        );
      }).toList();
    } catch (e) {
      throw AppException.fromObject(e);
    }
  }

  /// Creates a Student, Teacher, or Admin account via the trusted server-side
  /// `create-user` Edge Function (never creates accounts client-side).
  Future<CreatedUserResult> createUser({
    required String fullName,
    required String email,
    required String password,
    required UserRole role,
    String? phone,
    String? qualification,
    String? specialization,
    String? guardianName,
    String? guardianPhone,
    String? academicSession,
  }) async {
    try {
      final response = await _client.functions.invoke(
        'create-user',
        body: {
          'fullName': fullName.trim(),
          'email': email.trim().toLowerCase(),
          'password': password,
          'role': role.value,
          if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
          if (qualification != null && qualification.trim().isNotEmpty)
            'qualification': qualification.trim(),
          if (specialization != null && specialization.trim().isNotEmpty)
            'specialization': specialization.trim(),
          if (guardianName != null && guardianName.trim().isNotEmpty)
            'guardianName': guardianName.trim(),
          if (guardianPhone != null && guardianPhone.trim().isNotEmpty)
            'guardianPhone': guardianPhone.trim(),
          if (academicSession != null && academicSession.trim().isNotEmpty)
            'academicSession': academicSession.trim(),
        },
      );

      final body = response.data;
      if (body is Map && body['ok'] == true && body['data'] is Map) {
        final d = body['data'] as Map;
        return CreatedUserResult(
          id: d['id'] as String,
          email: d['email'] as String,
          fullName: d['fullName'] as String,
          role: UserRole.fromValue(d['role'] as String?),
          roleCode: d['roleCode'] as String?,
        );
      }

      final errorMsg = (body is Map && body['error'] is Map)
          ? (body['error']['message'] as String? ?? 'Failed to create account.')
          : 'Failed to create account.';
      throw AppException(errorMsg);
    } on FunctionException catch (e) {
      throw AppException(_extractFunctionError(e));
    } catch (e) {
      throw AppException.fromObject(e);
    }
  }

  Future<void> setUserActiveStatus({
    required String userId,
    required bool isActive,
    String? reason,
  }) async {
    try {
      final response = await _client.functions.invoke(
        'deactivate-user',
        body: {
          'userId': userId,
          'isActive': isActive,
          if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
        },
      );
      final body = response.data;
      if (body is Map && body['ok'] == false) {
        final msg = (body['error'] is Map)
            ? (body['error']['message'] as String? ?? 'Operation failed.')
            : 'Operation failed.';
        throw AppException(msg);
      }
    } on FunctionException catch (e) {
      throw AppException(_extractFunctionError(e));
    } catch (e) {
      throw AppException.fromObject(e);
    }
  }

  Future<void> updateUserRole({
    required String userId,
    required UserRole role,
  }) async {
    try {
      final response = await _client.functions.invoke(
        'update-user-role',
        body: {'userId': userId, 'role': role.value},
      );
      final body = response.data;
      if (body is Map && body['ok'] == false) {
        final msg = (body['error'] is Map)
            ? (body['error']['message'] as String? ?? 'Role update failed.')
            : 'Role update failed.';
        throw AppException(msg);
      }
    } on FunctionException catch (e) {
      throw AppException(_extractFunctionError(e));
    } catch (e) {
      throw AppException.fromObject(e);
    }
  }

  String _extractFunctionError(FunctionException e) {
    final details = e.details;
    if (details is Map && details['error'] is Map) {
      final msg = details['error']['message'];
      if (msg is String && msg.isNotEmpty) return msg;
    }
    if (details is Map && details['message'] is String) {
      return details['message'] as String;
    }
    return e.reasonPhrase ?? 'Server request failed (HTTP ${e.status}).';
  }
}

final adminUserRepositoryProvider = Provider<AdminUserRepository>(
  (ref) => AdminUserRepository(ref.watch(supabaseClientProvider)),
);

final adminUsersProvider = FutureProvider.family<List<AdminUserEntry>, UserRole>(
  (ref, role) => ref.watch(adminUserRepositoryProvider).fetchUsersByRole(role),
);
