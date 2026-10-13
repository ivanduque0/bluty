// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'add_member_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AddMemberDto {

 AddMemberDtoRole get role;/// App login. Numbers without a country code are read as Venezuelan. If an app user.
/// already has this phone, that account is reused as is.
 String get phone;/// Required when no app user has the phone yet (see the phone lookup). Ignored for an.
/// existing user, who keeps their name.
 String? get fullName; String? get email;/// Omit for access at any time (the default). Not allowed for primary members.
 List<ScheduleWindowDto>? get schedule;
/// Create a copy of AddMemberDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddMemberDtoCopyWith<AddMemberDto> get copyWith => _$AddMemberDtoCopyWithImpl<AddMemberDto>(this as AddMemberDto, _$identity);

  /// Serializes this AddMemberDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AddMemberDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddMemberDto&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.email, _this.email) || other.email == _this.email)&&const DeepCollectionEquality().equals(other.schedule, _this.schedule));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AddMemberDto;
  return Object.hash(runtimeType,_this.role,_this.phone,_this.fullName,_this.email,const DeepCollectionEquality().hash(_this.schedule));
}

@override
String toString() {
  final _this = this as AddMemberDto;
  return 'AddMemberDto(role: ${_this.role}, phone: ${_this.phone}, fullName: ${_this.fullName}, email: ${_this.email}, schedule: ${_this.schedule})';
}


}

/// @nodoc
abstract mixin class $AddMemberDtoCopyWith<$Res>  {
  factory $AddMemberDtoCopyWith(AddMemberDto value, $Res Function(AddMemberDto) _then) = _$AddMemberDtoCopyWithImpl;
@useResult
$Res call({
 AddMemberDtoRole role, String phone, String? fullName, String? email, List<ScheduleWindowDto>? schedule
});




}
/// @nodoc
class _$AddMemberDtoCopyWithImpl<$Res>
    implements $AddMemberDtoCopyWith<$Res> {
  _$AddMemberDtoCopyWithImpl(this._self, this._then);

  final AddMemberDto _self;
  final $Res Function(AddMemberDto) _then;

/// Create a copy of AddMemberDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? role = null,Object? phone = null,Object? fullName = freezed,Object? email = freezed,Object? schedule = freezed,}) {
  return _then(AddMemberDto(
role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as AddMemberDtoRole,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,fullName: freezed == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,schedule: freezed == schedule ? _self.schedule : schedule // ignore: cast_nullable_to_non_nullable
as List<ScheduleWindowDto>?,
  ));
}

}


/// Adds pattern-matching-related methods to [AddMemberDto].
extension AddMemberDtoPatterns on AddMemberDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AddMemberDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AddMemberDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AddMemberDto value)  $default,){
final _that = this;
switch (_that) {
case _AddMemberDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AddMemberDto value)?  $default,){
final _that = this;
switch (_that) {
case _AddMemberDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AddMemberDtoRole role,  String phone,  String? fullName,  String? email,  List<ScheduleWindowDto>? schedule)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AddMemberDto() when $default != null:
return $default(_that.role,_that.phone,_that.fullName,_that.email,_that.schedule);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AddMemberDtoRole role,  String phone,  String? fullName,  String? email,  List<ScheduleWindowDto>? schedule)  $default,) {final _that = this;
switch (_that) {
case _AddMemberDto():
return $default(_that.role,_that.phone,_that.fullName,_that.email,_that.schedule);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AddMemberDtoRole role,  String phone,  String? fullName,  String? email,  List<ScheduleWindowDto>? schedule)?  $default,) {final _that = this;
switch (_that) {
case _AddMemberDto() when $default != null:
return $default(_that.role,_that.phone,_that.fullName,_that.email,_that.schedule);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AddMemberDto implements AddMemberDto {
  const _AddMemberDto({required this.role, required this.phone, this.fullName, this.email,  List<ScheduleWindowDto>? schedule}): _schedule = schedule;
  factory _AddMemberDto.fromJson(Map<String, dynamic> json) => _$AddMemberDtoFromJson(json);

@override final  AddMemberDtoRole role;
/// App login. Numbers without a country code are read as Venezuelan. If an app user.
/// already has this phone, that account is reused as is.
@override final  String phone;
/// Required when no app user has the phone yet (see the phone lookup). Ignored for an.
/// existing user, who keeps their name.
@override final  String? fullName;
@override final  String? email;
/// Omit for access at any time (the default). Not allowed for primary members.
 final  List<ScheduleWindowDto>? _schedule;
/// Omit for access at any time (the default). Not allowed for primary members.
@override List<ScheduleWindowDto>? get schedule {
  final value = _schedule;
  if (value == null) return null;
  if (_schedule is EqualUnmodifiableListView) return _schedule;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of AddMemberDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AddMemberDtoCopyWith<_AddMemberDto> get copyWith => __$AddMemberDtoCopyWithImpl<_AddMemberDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AddMemberDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AddMemberDto&&(identical(other.role, role) || other.role == role)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.email, email) || other.email == email)&&const DeepCollectionEquality().equals(other.schedule, _schedule));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,role,phone,fullName,email,const DeepCollectionEquality().hash(_schedule));
}

@override
String toString() {
    return 'AddMemberDto(role: $role, phone: $phone, fullName: $fullName, email: $email, schedule: $schedule)';
}


}

/// @nodoc
abstract mixin class _$AddMemberDtoCopyWith<$Res> implements $AddMemberDtoCopyWith<$Res> {
  factory _$AddMemberDtoCopyWith(_AddMemberDto value, $Res Function(_AddMemberDto) _then) = __$AddMemberDtoCopyWithImpl;
@override @useResult
$Res call({
 AddMemberDtoRole role, String phone, String? fullName, String? email, List<ScheduleWindowDto>? schedule
});




}
/// @nodoc
class __$AddMemberDtoCopyWithImpl<$Res>
    implements _$AddMemberDtoCopyWith<$Res> {
  __$AddMemberDtoCopyWithImpl(this._self, this._then);

  final _AddMemberDto _self;
  final $Res Function(_AddMemberDto) _then;

/// Create a copy of AddMemberDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? role = null,Object? phone = null,Object? fullName = freezed,Object? email = freezed,Object? schedule = freezed,}) {
  return _then(_AddMemberDto(
role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as AddMemberDtoRole,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,fullName: freezed == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,schedule: freezed == schedule ? _self._schedule : schedule // ignore: cast_nullable_to_non_nullable
as List<ScheduleWindowDto>?,
  ));
}


}

// dart format on
