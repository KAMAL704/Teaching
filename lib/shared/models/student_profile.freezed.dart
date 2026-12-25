// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'student_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StudentProfile {

@JsonKey(name: 'user_id') String get userId;@JsonKey(name: 'student_code') String get studentCode;@JsonKey(name: 'guardian_name') String? get guardianName;@JsonKey(name: 'guardian_phone') String? get guardianPhone;@JsonKey(name: 'academic_session') String? get academicSession;@JsonKey(name: 'enrollment_date') DateTime get enrollmentDate;@JsonKey(name: 'created_at') DateTime get createdAt;@JsonKey(name: 'updated_at') DateTime get updatedAt;
/// Create a copy of StudentProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StudentProfileCopyWith<StudentProfile> get copyWith => _$StudentProfileCopyWithImpl<StudentProfile>(this as StudentProfile, _$identity);

  /// Serializes this StudentProfile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StudentProfile&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.studentCode, studentCode) || other.studentCode == studentCode)&&(identical(other.guardianName, guardianName) || other.guardianName == guardianName)&&(identical(other.guardianPhone, guardianPhone) || other.guardianPhone == guardianPhone)&&(identical(other.academicSession, academicSession) || other.academicSession == academicSession)&&(identical(other.enrollmentDate, enrollmentDate) || other.enrollmentDate == enrollmentDate)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,userId,studentCode,guardianName,guardianPhone,academicSession,enrollmentDate,createdAt,updatedAt);

@override
String toString() {
  return 'StudentProfile(userId: $userId, studentCode: $studentCode, guardianName: $guardianName, guardianPhone: $guardianPhone, academicSession: $academicSession, enrollmentDate: $enrollmentDate, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class $StudentProfileCopyWith<$Res>  {
  factory $StudentProfileCopyWith(StudentProfile value, $Res Function(StudentProfile) _then) = _$StudentProfileCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'user_id') String userId,@JsonKey(name: 'student_code') String studentCode,@JsonKey(name: 'guardian_name') String? guardianName,@JsonKey(name: 'guardian_phone') String? guardianPhone,@JsonKey(name: 'academic_session') String? academicSession,@JsonKey(name: 'enrollment_date') DateTime enrollmentDate,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt
});




}
/// @nodoc
class _$StudentProfileCopyWithImpl<$Res>
    implements $StudentProfileCopyWith<$Res> {
  _$StudentProfileCopyWithImpl(this._self, this._then);

  final StudentProfile _self;
  final $Res Function(StudentProfile) _then;

/// Create a copy of StudentProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? studentCode = null,Object? guardianName = freezed,Object? guardianPhone = freezed,Object? academicSession = freezed,Object? enrollmentDate = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_self.copyWith(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,studentCode: null == studentCode ? _self.studentCode : studentCode // ignore: cast_nullable_to_non_nullable
as String,guardianName: freezed == guardianName ? _self.guardianName : guardianName // ignore: cast_nullable_to_non_nullable
as String?,guardianPhone: freezed == guardianPhone ? _self.guardianPhone : guardianPhone // ignore: cast_nullable_to_non_nullable
as String?,academicSession: freezed == academicSession ? _self.academicSession : academicSession // ignore: cast_nullable_to_non_nullable
as String?,enrollmentDate: null == enrollmentDate ? _self.enrollmentDate : enrollmentDate // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [StudentProfile].
extension StudentProfilePatterns on StudentProfile {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StudentProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StudentProfile() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StudentProfile value)  $default,){
final _that = this;
switch (_that) {
case _StudentProfile():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StudentProfile value)?  $default,){
final _that = this;
switch (_that) {
case _StudentProfile() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'student_code')  String studentCode, @JsonKey(name: 'guardian_name')  String? guardianName, @JsonKey(name: 'guardian_phone')  String? guardianPhone, @JsonKey(name: 'academic_session')  String? academicSession, @JsonKey(name: 'enrollment_date')  DateTime enrollmentDate, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StudentProfile() when $default != null:
return $default(_that.userId,_that.studentCode,_that.guardianName,_that.guardianPhone,_that.academicSession,_that.enrollmentDate,_that.createdAt,_that.updatedAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'student_code')  String studentCode, @JsonKey(name: 'guardian_name')  String? guardianName, @JsonKey(name: 'guardian_phone')  String? guardianPhone, @JsonKey(name: 'academic_session')  String? academicSession, @JsonKey(name: 'enrollment_date')  DateTime enrollmentDate, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _StudentProfile():
return $default(_that.userId,_that.studentCode,_that.guardianName,_that.guardianPhone,_that.academicSession,_that.enrollmentDate,_that.createdAt,_that.updatedAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'student_code')  String studentCode, @JsonKey(name: 'guardian_name')  String? guardianName, @JsonKey(name: 'guardian_phone')  String? guardianPhone, @JsonKey(name: 'academic_session')  String? academicSession, @JsonKey(name: 'enrollment_date')  DateTime enrollmentDate, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _StudentProfile() when $default != null:
return $default(_that.userId,_that.studentCode,_that.guardianName,_that.guardianPhone,_that.academicSession,_that.enrollmentDate,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StudentProfile implements StudentProfile {
  const _StudentProfile({@JsonKey(name: 'user_id') required this.userId, @JsonKey(name: 'student_code') required this.studentCode, @JsonKey(name: 'guardian_name') this.guardianName, @JsonKey(name: 'guardian_phone') this.guardianPhone, @JsonKey(name: 'academic_session') this.academicSession, @JsonKey(name: 'enrollment_date') required this.enrollmentDate, @JsonKey(name: 'created_at') required this.createdAt, @JsonKey(name: 'updated_at') required this.updatedAt});
  factory _StudentProfile.fromJson(Map<String, dynamic> json) => _$StudentProfileFromJson(json);

@override@JsonKey(name: 'user_id') final  String userId;
@override@JsonKey(name: 'student_code') final  String studentCode;
@override@JsonKey(name: 'guardian_name') final  String? guardianName;
@override@JsonKey(name: 'guardian_phone') final  String? guardianPhone;
@override@JsonKey(name: 'academic_session') final  String? academicSession;
@override@JsonKey(name: 'enrollment_date') final  DateTime enrollmentDate;
@override@JsonKey(name: 'created_at') final  DateTime createdAt;
@override@JsonKey(name: 'updated_at') final  DateTime updatedAt;

/// Create a copy of StudentProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StudentProfileCopyWith<_StudentProfile> get copyWith => __$StudentProfileCopyWithImpl<_StudentProfile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StudentProfileToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _StudentProfile&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.studentCode, studentCode) || other.studentCode == studentCode)&&(identical(other.guardianName, guardianName) || other.guardianName == guardianName)&&(identical(other.guardianPhone, guardianPhone) || other.guardianPhone == guardianPhone)&&(identical(other.academicSession, academicSession) || other.academicSession == academicSession)&&(identical(other.enrollmentDate, enrollmentDate) || other.enrollmentDate == enrollmentDate)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,userId,studentCode,guardianName,guardianPhone,academicSession,enrollmentDate,createdAt,updatedAt);

@override
String toString() {
  return 'StudentProfile(userId: $userId, studentCode: $studentCode, guardianName: $guardianName, guardianPhone: $guardianPhone, academicSession: $academicSession, enrollmentDate: $enrollmentDate, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$StudentProfileCopyWith<$Res> implements $StudentProfileCopyWith<$Res> {
  factory _$StudentProfileCopyWith(_StudentProfile value, $Res Function(_StudentProfile) _then) = __$StudentProfileCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'user_id') String userId,@JsonKey(name: 'student_code') String studentCode,@JsonKey(name: 'guardian_name') String? guardianName,@JsonKey(name: 'guardian_phone') String? guardianPhone,@JsonKey(name: 'academic_session') String? academicSession,@JsonKey(name: 'enrollment_date') DateTime enrollmentDate,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt
});




}
/// @nodoc
class __$StudentProfileCopyWithImpl<$Res>
    implements _$StudentProfileCopyWith<$Res> {
  __$StudentProfileCopyWithImpl(this._self, this._then);

  final _StudentProfile _self;
  final $Res Function(_StudentProfile) _then;

/// Create a copy of StudentProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? studentCode = null,Object? guardianName = freezed,Object? guardianPhone = freezed,Object? academicSession = freezed,Object? enrollmentDate = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_StudentProfile(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,studentCode: null == studentCode ? _self.studentCode : studentCode // ignore: cast_nullable_to_non_nullable
as String,guardianName: freezed == guardianName ? _self.guardianName : guardianName // ignore: cast_nullable_to_non_nullable
as String?,guardianPhone: freezed == guardianPhone ? _self.guardianPhone : guardianPhone // ignore: cast_nullable_to_non_nullable
as String?,academicSession: freezed == academicSession ? _self.academicSession : academicSession // ignore: cast_nullable_to_non_nullable
as String?,enrollmentDate: null == enrollmentDate ? _self.enrollmentDate : enrollmentDate // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
