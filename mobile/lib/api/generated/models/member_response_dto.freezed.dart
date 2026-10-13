// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'member_response_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MemberResponseDto {

 MemberResponseDtoRole get role; MemberResponseDtoScheduleMode get scheduleMode;/// Empty when scheduleMode is "always".
 List<ScheduleWindowDto> get schedule;/// Who suspended the member. Primary members can't reactivate a suspension by the administration.
 MemberResponseDtoSuspendedBy? get suspendedBy;/// Membership id.
 String get id; String get unitId; bool get suspended; DateTime? get suspendedAt; DateTime get createdAt; MemberUserDto get user;
/// Create a copy of MemberResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MemberResponseDtoCopyWith<MemberResponseDto> get copyWith => _$MemberResponseDtoCopyWithImpl<MemberResponseDto>(this as MemberResponseDto, _$identity);

  /// Serializes this MemberResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MemberResponseDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MemberResponseDto&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.scheduleMode, _this.scheduleMode) || other.scheduleMode == _this.scheduleMode)&&const DeepCollectionEquality().equals(other.schedule, _this.schedule)&&(identical(other.suspendedBy, _this.suspendedBy) || other.suspendedBy == _this.suspendedBy)&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.unitId, _this.unitId) || other.unitId == _this.unitId)&&(identical(other.suspended, _this.suspended) || other.suspended == _this.suspended)&&(identical(other.suspendedAt, _this.suspendedAt) || other.suspendedAt == _this.suspendedAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.user, _this.user) || other.user == _this.user));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MemberResponseDto;
  return Object.hash(runtimeType,_this.role,_this.scheduleMode,const DeepCollectionEquality().hash(_this.schedule),_this.suspendedBy,_this.id,_this.unitId,_this.suspended,_this.suspendedAt,_this.createdAt,_this.user);
}

@override
String toString() {
  final _this = this as MemberResponseDto;
  return 'MemberResponseDto(role: ${_this.role}, scheduleMode: ${_this.scheduleMode}, schedule: ${_this.schedule}, suspendedBy: ${_this.suspendedBy}, id: ${_this.id}, unitId: ${_this.unitId}, suspended: ${_this.suspended}, suspendedAt: ${_this.suspendedAt}, createdAt: ${_this.createdAt}, user: ${_this.user})';
}


}

/// @nodoc
abstract mixin class $MemberResponseDtoCopyWith<$Res>  {
  factory $MemberResponseDtoCopyWith(MemberResponseDto value, $Res Function(MemberResponseDto) _then) = _$MemberResponseDtoCopyWithImpl;
@useResult
$Res call({
 MemberResponseDtoRole role, MemberResponseDtoScheduleMode scheduleMode, List<ScheduleWindowDto> schedule, MemberResponseDtoSuspendedBy? suspendedBy, String id, String unitId, bool suspended, DateTime? suspendedAt, DateTime createdAt, MemberUserDto user
});


$MemberUserDtoCopyWith<$Res> get user;

}
/// @nodoc
class _$MemberResponseDtoCopyWithImpl<$Res>
    implements $MemberResponseDtoCopyWith<$Res> {
  _$MemberResponseDtoCopyWithImpl(this._self, this._then);

  final MemberResponseDto _self;
  final $Res Function(MemberResponseDto) _then;

/// Create a copy of MemberResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? role = null,Object? scheduleMode = null,Object? schedule = null,Object? suspendedBy = freezed,Object? id = null,Object? unitId = null,Object? suspended = null,Object? suspendedAt = freezed,Object? createdAt = null,Object? user = null,}) {
  return _then(MemberResponseDto(
role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as MemberResponseDtoRole,scheduleMode: null == scheduleMode ? _self.scheduleMode : scheduleMode // ignore: cast_nullable_to_non_nullable
as MemberResponseDtoScheduleMode,schedule: null == schedule ? _self.schedule : schedule // ignore: cast_nullable_to_non_nullable
as List<ScheduleWindowDto>,suspendedBy: freezed == suspendedBy ? _self.suspendedBy : suspendedBy // ignore: cast_nullable_to_non_nullable
as MemberResponseDtoSuspendedBy?,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,unitId: null == unitId ? _self.unitId : unitId // ignore: cast_nullable_to_non_nullable
as String,suspended: null == suspended ? _self.suspended : suspended // ignore: cast_nullable_to_non_nullable
as bool,suspendedAt: freezed == suspendedAt ? _self.suspendedAt : suspendedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as MemberUserDto,
  ));
}
/// Create a copy of MemberResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MemberUserDtoCopyWith<$Res> get user {
  
  return $MemberUserDtoCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}


/// Adds pattern-matching-related methods to [MemberResponseDto].
extension MemberResponseDtoPatterns on MemberResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MemberResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MemberResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MemberResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _MemberResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MemberResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _MemberResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( MemberResponseDtoRole role,  MemberResponseDtoScheduleMode scheduleMode,  List<ScheduleWindowDto> schedule,  MemberResponseDtoSuspendedBy? suspendedBy,  String id,  String unitId,  bool suspended,  DateTime? suspendedAt,  DateTime createdAt,  MemberUserDto user)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MemberResponseDto() when $default != null:
return $default(_that.role,_that.scheduleMode,_that.schedule,_that.suspendedBy,_that.id,_that.unitId,_that.suspended,_that.suspendedAt,_that.createdAt,_that.user);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( MemberResponseDtoRole role,  MemberResponseDtoScheduleMode scheduleMode,  List<ScheduleWindowDto> schedule,  MemberResponseDtoSuspendedBy? suspendedBy,  String id,  String unitId,  bool suspended,  DateTime? suspendedAt,  DateTime createdAt,  MemberUserDto user)  $default,) {final _that = this;
switch (_that) {
case _MemberResponseDto():
return $default(_that.role,_that.scheduleMode,_that.schedule,_that.suspendedBy,_that.id,_that.unitId,_that.suspended,_that.suspendedAt,_that.createdAt,_that.user);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( MemberResponseDtoRole role,  MemberResponseDtoScheduleMode scheduleMode,  List<ScheduleWindowDto> schedule,  MemberResponseDtoSuspendedBy? suspendedBy,  String id,  String unitId,  bool suspended,  DateTime? suspendedAt,  DateTime createdAt,  MemberUserDto user)?  $default,) {final _that = this;
switch (_that) {
case _MemberResponseDto() when $default != null:
return $default(_that.role,_that.scheduleMode,_that.schedule,_that.suspendedBy,_that.id,_that.unitId,_that.suspended,_that.suspendedAt,_that.createdAt,_that.user);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MemberResponseDto implements MemberResponseDto {
  const _MemberResponseDto({required this.role, required this.scheduleMode, required  List<ScheduleWindowDto> schedule, required this.suspendedBy, required this.id, required this.unitId, required this.suspended, required this.suspendedAt, required this.createdAt, required this.user}): _schedule = schedule;
  factory _MemberResponseDto.fromJson(Map<String, dynamic> json) => _$MemberResponseDtoFromJson(json);

@override final  MemberResponseDtoRole role;
@override final  MemberResponseDtoScheduleMode scheduleMode;
/// Empty when scheduleMode is "always".
 final  List<ScheduleWindowDto> _schedule;
/// Empty when scheduleMode is "always".
@override List<ScheduleWindowDto> get schedule {
  if (_schedule is EqualUnmodifiableListView) return _schedule;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_schedule);
}

/// Who suspended the member. Primary members can't reactivate a suspension by the administration.
@override final  MemberResponseDtoSuspendedBy? suspendedBy;
/// Membership id.
@override final  String id;
@override final  String unitId;
@override final  bool suspended;
@override final  DateTime? suspendedAt;
@override final  DateTime createdAt;
@override final  MemberUserDto user;

/// Create a copy of MemberResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MemberResponseDtoCopyWith<_MemberResponseDto> get copyWith => __$MemberResponseDtoCopyWithImpl<_MemberResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MemberResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MemberResponseDto&&(identical(other.role, role) || other.role == role)&&(identical(other.scheduleMode, scheduleMode) || other.scheduleMode == scheduleMode)&&const DeepCollectionEquality().equals(other.schedule, _schedule)&&(identical(other.suspendedBy, suspendedBy) || other.suspendedBy == suspendedBy)&&(identical(other.id, id) || other.id == id)&&(identical(other.unitId, unitId) || other.unitId == unitId)&&(identical(other.suspended, suspended) || other.suspended == suspended)&&(identical(other.suspendedAt, suspendedAt) || other.suspendedAt == suspendedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.user, user) || other.user == user));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,role,scheduleMode,const DeepCollectionEquality().hash(_schedule),suspendedBy,id,unitId,suspended,suspendedAt,createdAt,user);
}

@override
String toString() {
    return 'MemberResponseDto(role: $role, scheduleMode: $scheduleMode, schedule: $schedule, suspendedBy: $suspendedBy, id: $id, unitId: $unitId, suspended: $suspended, suspendedAt: $suspendedAt, createdAt: $createdAt, user: $user)';
}


}

/// @nodoc
abstract mixin class _$MemberResponseDtoCopyWith<$Res> implements $MemberResponseDtoCopyWith<$Res> {
  factory _$MemberResponseDtoCopyWith(_MemberResponseDto value, $Res Function(_MemberResponseDto) _then) = __$MemberResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 MemberResponseDtoRole role, MemberResponseDtoScheduleMode scheduleMode, List<ScheduleWindowDto> schedule, MemberResponseDtoSuspendedBy? suspendedBy, String id, String unitId, bool suspended, DateTime? suspendedAt, DateTime createdAt, MemberUserDto user
});


@override $MemberUserDtoCopyWith<$Res> get user;

}
/// @nodoc
class __$MemberResponseDtoCopyWithImpl<$Res>
    implements _$MemberResponseDtoCopyWith<$Res> {
  __$MemberResponseDtoCopyWithImpl(this._self, this._then);

  final _MemberResponseDto _self;
  final $Res Function(_MemberResponseDto) _then;

/// Create a copy of MemberResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? role = null,Object? scheduleMode = null,Object? schedule = null,Object? suspendedBy = freezed,Object? id = null,Object? unitId = null,Object? suspended = null,Object? suspendedAt = freezed,Object? createdAt = null,Object? user = null,}) {
  return _then(_MemberResponseDto(
role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as MemberResponseDtoRole,scheduleMode: null == scheduleMode ? _self.scheduleMode : scheduleMode // ignore: cast_nullable_to_non_nullable
as MemberResponseDtoScheduleMode,schedule: null == schedule ? _self._schedule : schedule // ignore: cast_nullable_to_non_nullable
as List<ScheduleWindowDto>,suspendedBy: freezed == suspendedBy ? _self.suspendedBy : suspendedBy // ignore: cast_nullable_to_non_nullable
as MemberResponseDtoSuspendedBy?,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,unitId: null == unitId ? _self.unitId : unitId // ignore: cast_nullable_to_non_nullable
as String,suspended: null == suspended ? _self.suspended : suspended // ignore: cast_nullable_to_non_nullable
as bool,suspendedAt: freezed == suspendedAt ? _self.suspendedAt : suspendedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as MemberUserDto,
  ));
}

/// Create a copy of MemberResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MemberUserDtoCopyWith<$Res> get user {
  
  return $MemberUserDtoCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}

// dart format on
