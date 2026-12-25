// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'student_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StudentProfile _$StudentProfileFromJson(Map<String, dynamic> json) =>
    _StudentProfile(
      userId: json['user_id'] as String,
      studentCode: json['student_code'] as String,
      guardianName: json['guardian_name'] as String?,
      guardianPhone: json['guardian_phone'] as String?,
      academicSession: json['academic_session'] as String?,
      enrollmentDate: DateTime.parse(json['enrollment_date'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$StudentProfileToJson(_StudentProfile instance) =>
    <String, dynamic>{
      'user_id': instance.userId,
      'student_code': instance.studentCode,
      'guardian_name': instance.guardianName,
      'guardian_phone': instance.guardianPhone,
      'academic_session': instance.academicSession,
      'enrollment_date': instance.enrollmentDate.toIso8601String(),
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };
