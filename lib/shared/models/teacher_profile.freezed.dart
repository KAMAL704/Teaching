// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'teacher_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TeacherProfile {

@JsonKey(name: 'user_id') String get userId;@JsonKey(name: 'employee_code') String get employeeCode; String? get qualification; String? get specialization;@JsonKey(name: 'joining_date') DateTime get joiningDate;@JsonKey(name: 'created_at') DateTime get createdAt;@JsonKey(name: 'updated_at') DateTime get updatedAt;
/// Create a copy of TeacherProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TeacherProfileCopyWith<TeacherProfile> get copyWith => _$TeacherProfileCopyWithImpl<TeacherProfile>(this as TeacherProfile, _$identity);

  /// Serializes this TeacherProfile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TeacherProfile&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.employeeCode, employeeCode) || other.employeeCode == employeeCode)&&(identical(other.qualification, qualification) || other.qualification == qualification)&&(identical(other.specialization, specialization) || other.specialization == specialization)&&(identical(other.joiningDate, joiningDate) || other.joiningDate == joiningDate)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,userId,employeeCode,qualification,specialization,joiningDate,createdAt,updatedAt);

@override
String toString() {
  return 'TeacherProfile(userId: $userId, employeeCode: $employeeCode, qualification: $qualification, specialization: $specialization, joiningDate: $joiningDate, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class $TeacherProfileCopyWith<$Res>  {
  factory $TeacherProfileCopyWith(TeacherProfile value, $Res Function(TeacherProfile) _then) = _$TeacherProfileCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'user_id') String userId,@JsonKey(name: 'employee_code') String employeeCode, String? qualification, String? specialization,@JsonKey(name: 'joining_date') DateTime joiningDate,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt
});




}
/// @nodoc
class _$TeacherProfileCopyWithImpl<$Res>
    implements $TeacherProfileCopyWith<$Res> {
  _$TeacherProfileCopyWithImpl(this._self, this._then);

  final TeacherProfile _self;
  final $Res Function(TeacherProfile) _then;

/// Create a copy of TeacherProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? employeeCode = null,Object? qualification = freezed,Object? specialization = freezed,Object? joiningDate = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_self.copyWith(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,employeeCode: null == employeeCode ? _self.employeeCode : employeeCode // ignore: cast_nullable_to_non_nullable
as String,qualification: freezed == qualification ? _self.qualification : qualification // ignore: cast_nullable_to_non_nullable
as String?,specialization: freezed == specialization ? _self.specialization : specialization // ignore: cast_nullable_to_non_nullable
as String?,joiningDate: null == joiningDate ? _self.joiningDate : joiningDate // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [TeacherProfile].
extension TeacherProfilePatterns on TeacherProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TeacherProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TeacherProfile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TeacherProfile value)  $default,){
final _that = this;
switch (_that) {
case _TeacherProfile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TeacherProfile value)?  $default,){
final _that = this;
switch (_that) {
case _TeacherProfile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'employee_code')  String employeeCode,  String? qualification,  String? specialization, @JsonKey(name: 'joining_date')  DateTime joiningDate, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TeacherProfile() when $default != null:
return $default(_that.userId,_that.employeeCode,_that.qualification,_that.specialization,_that.joiningDate,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'employee_code')  String employeeCode,  String? qualification,  String? specialization, @JsonKey(name: 'joining_date')  DateTime joiningDate, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _TeacherProfile():
return $default(_that.userId,_that.employeeCode,_that.qualification,_that.specialization,_that.joiningDate,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'employee_code')  String employeeCode,  String? qualification,  String? specialization, @JsonKey(name: 'joining_date')  DateTime joiningDate, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _TeacherProfile() when $default != null:
return $default(_that.userId,_that.employeeCode,_that.qualification,_that.specialization,_that.joiningDate,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TeacherProfile implements TeacherProfile {
  const _TeacherProfile({@JsonKey(name: 'user_id') required this.userId, @JsonKey(name: 'employee_code') required this.employeeCode, this.qualification, this.specialization, @JsonKey(name: 'joining_date') required this.joiningDate, @JsonKey(name: 'created_at') required this.createdAt, @JsonKey(name: 'updated_at') required this.updatedAt});
  factory _TeacherProfile.fromJson(Map<String, dynamic> json) => _$TeacherProfileFromJson(json);

@override@JsonKey(name: 'user_id') final  String userId;
@override@JsonKey(name: 'employee_code') final  String employeeCode;
@override final  String? qualification;
@override final  String? specialization;
@override@JsonKey(name: 'joining_date') final  DateTime joiningDate;
@override@JsonKey(name: 'created_at') final  DateTime createdAt;
@override@JsonKey(name: 'updated_at') final  DateTime updatedAt;

/// Create a copy of TeacherProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TeacherProfileCopyWith<_TeacherProfile> get copyWith => __$TeacherProfileCopyWithImpl<_TeacherProfile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TeacherProfileToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TeacherProfile&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.employeeCode, employeeCode) || other.employeeCode == employeeCode)&&(identical(other.qualification, qualification) || other.qualification == qualification)&&(identical(other.specialization, specialization) || other.specialization == specialization)&&(identical(other.joiningDate, joiningDate) || other.joiningDate == joiningDate)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,userId,employeeCode,qualification,specialization,joiningDate,createdAt,updatedAt);

@override
String toString() {
  return 'TeacherProfile(userId: $userId, employeeCode: $employeeCode, qualification: $qualification, specialization: $specialization, joiningDate: $joiningDate, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$TeacherProfileCopyWith<$Res> implements $TeacherProfileCopyWith<$Res> {
  factory _$TeacherProfileCopyWith(_TeacherProfile value, $Res Function(_TeacherProfile) _then) = __$TeacherProfileCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'user_id') String userId,@JsonKey(name: 'employee_code') String employeeCode, String? qualification, String? specialization,@JsonKey(name: 'joining_date') DateTime joiningDate,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt
});




}
/// @nodoc
class __$TeacherProfileCopyWithImpl<$Res>
    implements _$TeacherProfileCopyWith<$Res> {
  __$TeacherProfileCopyWithImpl(this._self, this._then);

  final _TeacherProfile _self;
  final $Res Function(_TeacherProfile) _then;

/// Create a copy of TeacherProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? employeeCode = null,Object? qualification = freezed,Object? specialization = freezed,Object? joiningDate = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_TeacherProfile(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,employeeCode: null == employeeCode ? _self.employeeCode : employeeCode // ignore: cast_nullable_to_non_nullable
as String,qualification: freezed == qualification ? _self.qualification : qualification // ignore: cast_nullable_to_non_nullable
as String?,specialization: freezed == specialization ? _self.specialization : specialization // ignore: cast_nullable_to_non_nullable
as String?,joiningDate: null == joiningDate ? _self.joiningDate : joiningDate // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
