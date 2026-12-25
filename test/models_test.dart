import 'package:flutter_test/flutter_test.dart';
import 'package:smart_coaching/shared/models/student_profile.dart';
import 'package:smart_coaching/shared/models/teacher_profile.dart';
import 'package:smart_coaching/shared/models/user_profile.dart';
import 'package:smart_coaching/shared/models/user_role.dart';

void main() {
  group('UserRole', () {
    test('parses valid database enum strings', () {
      expect(UserRole.fromValue('student'), UserRole.student);
      expect(UserRole.fromValue('teacher'), UserRole.teacher);
      expect(UserRole.fromValue('admin'), UserRole.admin);
    });

    test('falls back safely to student on unknown or null input', () {
      expect(UserRole.fromValue(null), UserRole.student);
      expect(UserRole.fromValue('superroot'), UserRole.student);
      expect(UserRole.fromValue(''), UserRole.student);
    });
  });

  group('UserProfile', () {
    final now = DateTime.utc(2026, 12, 25, 10, 0);

    test('deserializes snake_case Supabase row accurately', () {
      final json = {
        'id': '11111111-1111-4111-8111-111111111111',
        'full_name': 'Aarav Sharma',
        'email': 'aarav@smartcoaching.dev',
        'phone': '+919876543210',
        'role': 'student',
        'avatar_url': '11111111/photo.png',
        'is_active': true,
        'created_at': now.toIso8601String(),
        'updated_at': now.toIso8601String(),
        'deleted_at': null,
      };

      final profile = UserProfile.fromJson(json);
      expect(profile.fullName, 'Aarav Sharma');
      expect(profile.role, UserRole.student);
      expect(profile.isAccountUsable, isTrue);
      expect(profile.initials, 'AS');
    });

    test('marks suspended or soft-deleted accounts as unusable', () {
      final suspended = UserProfile(
        id: '1',
        fullName: 'Test User',
        email: 'test@smartcoaching.dev',
        role: UserRole.student,
        isActive: false,
        createdAt: now,
        updatedAt: now,
      );
      expect(suspended.isAccountUsable, isFalse);

      final deleted = suspended.copyWith(isActive: true, deletedAt: now);
      expect(deleted.isAccountUsable, isFalse);
    });
  });

  group('Role Extension Profiles', () {
    final now = DateTime.utc(2026, 12, 25);

    test('StudentProfile JSON round-trip', () {
      final sp = StudentProfile(
        userId: 'u1',
        studentCode: 'STU-2026-01001',
        guardianName: 'Parent Name',
        guardianPhone: '+919999888877',
        academicSession: '2026-2027',
        enrollmentDate: now,
        createdAt: now,
        updatedAt: now,
      );
      final decoded = StudentProfile.fromJson(sp.toJson());
      expect(decoded, sp);
    });

    test('TeacherProfile JSON round-trip', () {
      final tp = TeacherProfile(
        userId: 't1',
        employeeCode: 'TCH-2026-0101',
        qualification: 'M.Sc. Physics',
        specialization: 'Mechanics',
        joiningDate: now,
        createdAt: now,
        updatedAt: now,
      );
      final decoded = TeacherProfile.fromJson(tp.toJson());
      expect(decoded, tp);
    });
  });
}

