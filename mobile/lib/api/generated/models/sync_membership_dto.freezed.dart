// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sync_membership_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SyncMembershipDto {

 SyncMembershipDtoRole get role;/// "always": no time limit. "scheduled": only within `schedule`.
 SyncMembershipDtoScheduleMode get scheduleMode;/// Weekly windows in the contract's time zone. Evaluated by the app at the time of the open.
 List<ScheduleWindowDto> get schedule; String get id;/// The app shows that access is suspended when the member tries to open.
 bool get suspended; SyncUnitDto get unit; SyncContractDto get contract;/// Gates and services after combining contract, unit and member restrictions.
 EffectiveAccessDto get access;
/// Create a copy of SyncMembershipDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncMembershipDtoCopyWith<SyncMembershipDto> get copyWith => _$SyncMembershipDtoCopyWithImpl<SyncMembershipDto>(this as SyncMembershipDto, _$identity);

  /// Serializes this SyncMembershipDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SyncMembershipDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncMembershipDto&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.scheduleMode, _this.scheduleMode) || other.scheduleMode == _this.scheduleMode)&&const DeepCollectionEquality().equals(other.schedule, _this.schedule)&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.suspended, _this.suspended) || other.suspended == _this.suspended)&&(identical(other.unit, _this.unit) || other.unit == _this.unit)&&(identical(other.contract, _this.contract) || other.contract == _this.contract)&&(identical(other.access, _this.access) || other.access == _this.access));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SyncMembershipDto;
  return Object.hash(runtimeType,_this.role,_this.scheduleMode,const DeepCollectionEquality().hash(_this.schedule),_this.id,_this.suspended,_this.unit,_this.contract,_this.access);
}

@override
String toString() {
  final _this = this as SyncMembershipDto;
  return 'SyncMembershipDto(role: ${_this.role}, scheduleMode: ${_this.scheduleMode}, schedule: ${_this.schedule}, id: ${_this.id}, suspended: ${_this.suspended}, unit: ${_this.unit}, contract: ${_this.contract}, access: ${_this.access})';
}


}

/// @nodoc
abstract mixin class $SyncMembershipDtoCopyWith<$Res>  {
  factory $SyncMembershipDtoCopyWith(SyncMembershipDto value, $Res Function(SyncMembershipDto) _then) = _$SyncMembershipDtoCopyWithImpl;
@useResult
$Res call({
 SyncMembershipDtoRole role, SyncMembershipDtoScheduleMode scheduleMode, List<ScheduleWindowDto> schedule, String id, bool suspended, SyncUnitDto unit, SyncContractDto contract, EffectiveAccessDto access
});


$SyncUnitDtoCopyWith<$Res> get unit;$SyncContractDtoCopyWith<$Res> get contract;$EffectiveAccessDtoCopyWith<$Res> get access;

}
/// @nodoc
class _$SyncMembershipDtoCopyWithImpl<$Res>
    implements $SyncMembershipDtoCopyWith<$Res> {
  _$SyncMembershipDtoCopyWithImpl(this._self, this._then);

  final SyncMembershipDto _self;
  final $Res Function(SyncMembershipDto) _then;

/// Create a copy of SyncMembershipDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? role = null,Object? scheduleMode = null,Object? schedule = null,Object? id = null,Object? suspended = null,Object? unit = null,Object? contract = null,Object? access = null,}) {
  return _then(SyncMembershipDto(
role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as SyncMembershipDtoRole,scheduleMode: null == scheduleMode ? _self.scheduleMode : scheduleMode // ignore: cast_nullable_to_non_nullable
as SyncMembershipDtoScheduleMode,schedule: null == schedule ? _self.schedule : schedule // ignore: cast_nullable_to_non_nullable
as List<ScheduleWindowDto>,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,suspended: null == suspended ? _self.suspended : suspended // ignore: cast_nullable_to_non_nullable
as bool,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as SyncUnitDto,contract: null == contract ? _self.contract : contract // ignore: cast_nullable_to_non_nullable
as SyncContractDto,access: null == access ? _self.access : access // ignore: cast_nullable_to_non_nullable
as EffectiveAccessDto,
  ));
}
/// Create a copy of SyncMembershipDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SyncUnitDtoCopyWith<$Res> get unit {
  
  return $SyncUnitDtoCopyWith<$Res>(_self.unit, (value) {
    return _then(_self.copyWith(unit: value));
  });
}/// Create a copy of SyncMembershipDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SyncContractDtoCopyWith<$Res> get contract {
  
  return $SyncContractDtoCopyWith<$Res>(_self.contract, (value) {
    return _then(_self.copyWith(contract: value));
  });
}/// Create a copy of SyncMembershipDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EffectiveAccessDtoCopyWith<$Res> get access {
  
  return $EffectiveAccessDtoCopyWith<$Res>(_self.access, (value) {
    return _then(_self.copyWith(access: value));
  });
}
}


/// Adds pattern-matching-related methods to [SyncMembershipDto].
extension SyncMembershipDtoPatterns on SyncMembershipDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SyncMembershipDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SyncMembershipDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SyncMembershipDto value)  $default,){
final _that = this;
switch (_that) {
case _SyncMembershipDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SyncMembershipDto value)?  $default,){
final _that = this;
switch (_that) {
case _SyncMembershipDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SyncMembershipDtoRole role,  SyncMembershipDtoScheduleMode scheduleMode,  List<ScheduleWindowDto> schedule,  String id,  bool suspended,  SyncUnitDto unit,  SyncContractDto contract,  EffectiveAccessDto access)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SyncMembershipDto() when $default != null:
return $default(_that.role,_that.scheduleMode,_that.schedule,_that.id,_that.suspended,_that.unit,_that.contract,_that.access);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SyncMembershipDtoRole role,  SyncMembershipDtoScheduleMode scheduleMode,  List<ScheduleWindowDto> schedule,  String id,  bool suspended,  SyncUnitDto unit,  SyncContractDto contract,  EffectiveAccessDto access)  $default,) {final _that = this;
switch (_that) {
case _SyncMembershipDto():
return $default(_that.role,_that.scheduleMode,_that.schedule,_that.id,_that.suspended,_that.unit,_that.contract,_that.access);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SyncMembershipDtoRole role,  SyncMembershipDtoScheduleMode scheduleMode,  List<ScheduleWindowDto> schedule,  String id,  bool suspended,  SyncUnitDto unit,  SyncContractDto contract,  EffectiveAccessDto access)?  $default,) {final _that = this;
switch (_that) {
case _SyncMembershipDto() when $default != null:
return $default(_that.role,_that.scheduleMode,_that.schedule,_that.id,_that.suspended,_that.unit,_that.contract,_that.access);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SyncMembershipDto implements SyncMembershipDto {
  const _SyncMembershipDto({required this.role, required this.scheduleMode, required  List<ScheduleWindowDto> schedule, required this.id, required this.suspended, required this.unit, required this.contract, required this.access}): _schedule = schedule;
  factory _SyncMembershipDto.fromJson(Map<String, dynamic> json) => _$SyncMembershipDtoFromJson(json);

@override final  SyncMembershipDtoRole role;
/// "always": no time limit. "scheduled": only within `schedule`.
@override final  SyncMembershipDtoScheduleMode scheduleMode;
/// Weekly windows in the contract's time zone. Evaluated by the app at the time of the open.
 final  List<ScheduleWindowDto> _schedule;
/// Weekly windows in the contract's time zone. Evaluated by the app at the time of the open.
@override List<ScheduleWindowDto> get schedule {
  if (_schedule is EqualUnmodifiableListView) return _schedule;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_schedule);
}

@override final  String id;
/// The app shows that access is suspended when the member tries to open.
@override final  bool suspended;
@override final  SyncUnitDto unit;
@override final  SyncContractDto contract;
/// Gates and services after combining contract, unit and member restrictions.
@override final  EffectiveAccessDto access;

/// Create a copy of SyncMembershipDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SyncMembershipDtoCopyWith<_SyncMembershipDto> get copyWith => __$SyncMembershipDtoCopyWithImpl<_SyncMembershipDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SyncMembershipDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SyncMembershipDto&&(identical(other.role, role) || other.role == role)&&(identical(other.scheduleMode, scheduleMode) || other.scheduleMode == scheduleMode)&&const DeepCollectionEquality().equals(other.schedule, _schedule)&&(identical(other.id, id) || other.id == id)&&(identical(other.suspended, suspended) || other.suspended == suspended)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.contract, contract) || other.contract == contract)&&(identical(other.access, access) || other.access == access));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,role,scheduleMode,const DeepCollectionEquality().hash(_schedule),id,suspended,unit,contract,access);
}

@override
String toString() {
    return 'SyncMembershipDto(role: $role, scheduleMode: $scheduleMode, schedule: $schedule, id: $id, suspended: $suspended, unit: $unit, contract: $contract, access: $access)';
}


}

/// @nodoc
abstract mixin class _$SyncMembershipDtoCopyWith<$Res> implements $SyncMembershipDtoCopyWith<$Res> {
  factory _$SyncMembershipDtoCopyWith(_SyncMembershipDto value, $Res Function(_SyncMembershipDto) _then) = __$SyncMembershipDtoCopyWithImpl;
@override @useResult
$Res call({
 SyncMembershipDtoRole role, SyncMembershipDtoScheduleMode scheduleMode, List<ScheduleWindowDto> schedule, String id, bool suspended, SyncUnitDto unit, SyncContractDto contract, EffectiveAccessDto access
});


@override $SyncUnitDtoCopyWith<$Res> get unit;@override $SyncContractDtoCopyWith<$Res> get contract;@override $EffectiveAccessDtoCopyWith<$Res> get access;

}
/// @nodoc
class __$SyncMembershipDtoCopyWithImpl<$Res>
    implements _$SyncMembershipDtoCopyWith<$Res> {
  __$SyncMembershipDtoCopyWithImpl(this._self, this._then);

  final _SyncMembershipDto _self;
  final $Res Function(_SyncMembershipDto) _then;

/// Create a copy of SyncMembershipDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? role = null,Object? scheduleMode = null,Object? schedule = null,Object? id = null,Object? suspended = null,Object? unit = null,Object? contract = null,Object? access = null,}) {
  return _then(_SyncMembershipDto(
role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as SyncMembershipDtoRole,scheduleMode: null == scheduleMode ? _self.scheduleMode : scheduleMode // ignore: cast_nullable_to_non_nullable
as SyncMembershipDtoScheduleMode,schedule: null == schedule ? _self._schedule : schedule // ignore: cast_nullable_to_non_nullable
as List<ScheduleWindowDto>,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,suspended: null == suspended ? _self.suspended : suspended // ignore: cast_nullable_to_non_nullable
as bool,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as SyncUnitDto,contract: null == contract ? _self.contract : contract // ignore: cast_nullable_to_non_nullable
as SyncContractDto,access: null == access ? _self.access : access // ignore: cast_nullable_to_non_nullable
as EffectiveAccessDto,
  ));
}

/// Create a copy of SyncMembershipDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SyncUnitDtoCopyWith<$Res> get unit {
  
  return $SyncUnitDtoCopyWith<$Res>(_self.unit, (value) {
    return _then(_self.copyWith(unit: value));
  });
}/// Create a copy of SyncMembershipDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SyncContractDtoCopyWith<$Res> get contract {
  
  return $SyncContractDtoCopyWith<$Res>(_self.contract, (value) {
    return _then(_self.copyWith(contract: value));
  });
}/// Create a copy of SyncMembershipDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EffectiveAccessDtoCopyWith<$Res> get access {
  
  return $EffectiveAccessDtoCopyWith<$Res>(_self.access, (value) {
    return _then(_self.copyWith(access: value));
  });
}
}

// dart format on
