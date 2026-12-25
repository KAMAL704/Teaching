import 'package:freezed_annotation/freezed_annotation.dart';

part 'teacher_profile.freezed.dart';
part 'teacher_profile.g.dart';

@freezed
abstract class TeacherProfile with _$TeacherProfile {
  const factory TeacherProfile({
    @JsonKey(name: 'user_id') required String userId,
    @JsonKey(name: 'employee_code') required String employeeCode,
    String? qualification,
    String? specialization,
    @JsonKey(name: 'joining_date') required DateTime joiningDate,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
  }) = _TeacherProfile;

  factory TeacherProfile.fromJson(Map<String, dynamic> json) =>
      _$TeacherProfileFromJson(json);
}

