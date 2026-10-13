// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'update_member_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UpdateMemberDto {

 UpdateMemberDtoRole? get role;/// Omit to keep the current schedule; null or [] for access at any time.
/// Changing to primary always removes the schedule.
 List<ScheduleWindowDto>? get schedule;
/// Create a copy of UpdateMemberDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateMemberDtoCopyWith<UpdateMemberDto> get copyWith => _$UpdateMemberDtoCopyWithImpl<UpdateMemberDto>(this as UpdateMemberDto, _$identity);

  /// Serializes this UpdateMemberDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UpdateMemberDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateMemberDto&&(identical(other.role, _this.role) || other.role == _this.role)&&const DeepCollectionEquality().equals(other.schedule, _this.schedule));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UpdateMemberDto;
  return Object.hash(runtimeType,_this.role,const DeepCollectionEquality().hash(_this.schedule));
}

@override
String toString() {
  final _this = this as UpdateMemberDto;
  return 'UpdateMemberDto(role: ${_this.role}, schedule: ${_this.schedule})';
}


}

/// @nodoc
abstract mixin class $UpdateMemberDtoCopyWith<$Res>  {
  factory $UpdateMemberDtoCopyWith(UpdateMemberDto value, $Res Function(UpdateMemberDto) _then) = _$UpdateMemberDtoCopyWithImpl;
@useResult
$Res call({
 UpdateMemberDtoRole? role, List<ScheduleWindowDto>? schedule
});




}
/// @nodoc
class _$UpdateMemberDtoCopyWithImpl<$Res>
    implements $UpdateMemberDtoCopyWith<$Res> {
  _$UpdateMemberDtoCopyWithImpl(this._self, this._then);

  final UpdateMemberDto _self;
  final $Res Function(UpdateMemberDto) _then;

/// Create a copy of UpdateMemberDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? role = freezed,Object? schedule = freezed,}) {
  return _then(UpdateMemberDto(
role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as UpdateMemberDtoRole?,schedule: freezed == schedule ? _self.schedule : schedule // ignore: cast_nullable_to_non_nullable
as List<ScheduleWindowDto>?,
  ));
}

}


/// Adds pattern-matching-related methods to [UpdateMemberDto].
extension UpdateMemberDtoPatterns on UpdateMemberDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpdateMemberDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpdateMemberDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpdateMemberDto value)  $default,){
final _that = this;
switch (_that) {
case _UpdateMemberDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpdateMemberDto value)?  $default,){
final _that = this;
switch (_that) {
case _UpdateMemberDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( UpdateMemberDtoRole? role,  List<ScheduleWindowDto>? schedule)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UpdateMemberDto() when $default != null:
return $default(_that.role,_that.schedule);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( UpdateMemberDtoRole? role,  List<ScheduleWindowDto>? schedule)  $default,) {final _that = this;
switch (_that) {
case _UpdateMemberDto():
return $default(_that.role,_that.schedule);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( UpdateMemberDtoRole? role,  List<ScheduleWindowDto>? schedule)?  $default,) {final _that = this;
switch (_that) {
case _UpdateMemberDto() when $default != null:
return $default(_that.role,_that.schedule);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UpdateMemberDto implements UpdateMemberDto {
  const _UpdateMemberDto({this.role,  List<ScheduleWindowDto>? schedule}): _schedule = schedule;
  factory _UpdateMemberDto.fromJson(Map<String, dynamic> json) => _$UpdateMemberDtoFromJson(json);

@override final  UpdateMemberDtoRole? role;
/// Omit to keep the current schedule; null or [] for access at any time.
/// Changing to primary always removes the schedule.
 final  List<ScheduleWindowDto>? _schedule;
/// Omit to keep the current schedule; null or [] for access at any time.
/// Changing to primary always removes the schedule.
@override List<ScheduleWindowDto>? get schedule {
  final value = _schedule;
  if (value == null) return null;
  if (_schedule is EqualUnmodifiableListView) return _schedule;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of UpdateMemberDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpdateMemberDtoCopyWith<_UpdateMemberDto> get copyWith => __$UpdateMemberDtoCopyWithImpl<_UpdateMemberDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpdateMemberDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpdateMemberDto&&(identical(other.role, role) || other.role == role)&&const DeepCollectionEquality().equals(other.schedule, _schedule));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,role,const DeepCollectionEquality().hash(_schedule));
}

@override
String toString() {
    return 'UpdateMemberDto(role: $role, schedule: $schedule)';
}


}

/// @nodoc
abstract mixin class _$UpdateMemberDtoCopyWith<$Res> implements $UpdateMemberDtoCopyWith<$Res> {
  factory _$UpdateMemberDtoCopyWith(_UpdateMemberDto value, $Res Function(_UpdateMemberDto) _then) = __$UpdateMemberDtoCopyWithImpl;
@override @useResult
$Res call({
 UpdateMemberDtoRole? role, List<ScheduleWindowDto>? schedule
});




}
/// @nodoc
class __$UpdateMemberDtoCopyWithImpl<$Res>
    implements _$UpdateMemberDtoCopyWith<$Res> {
  __$UpdateMemberDtoCopyWithImpl(this._self, this._then);

  final _UpdateMemberDto _self;
  final $Res Function(_UpdateMemberDto) _then;

/// Create a copy of UpdateMemberDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? role = freezed,Object? schedule = freezed,}) {
  return _then(_UpdateMemberDto(
role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as UpdateMemberDtoRole?,schedule: freezed == schedule ? _self._schedule : schedule // ignore: cast_nullable_to_non_nullable
as List<ScheduleWindowDto>?,
  ));
}


}

// dart format on
