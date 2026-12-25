// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'teacher_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TeacherProfile _$TeacherProfileFromJson(Map<String, dynamic> json) =>
    _TeacherProfile(
      userId: json['user_id'] as String,
      employeeCode: json['employee_code'] as String,
      qualification: json['qualification'] as String?,
      specialization: json['specialization'] as String?,
      joiningDate: DateTime.parse(json['joining_date'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$TeacherProfileToJson(_TeacherProfile instance) =>
    <String, dynamic>{
      'user_id': instance.userId,
      'employee_code': instance.employeeCode,
      'qualification': instance.qualification,
      'specialization': instance.specialization,
      'joining_date': instance.joiningDate.toIso8601String(),
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };
