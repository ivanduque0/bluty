// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_membership_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AppMembershipDto {

 String get id; AppMembershipDtoRole get role;/// The member can use the app; opening shows that their access is suspended.
 bool get suspended; AppMembershipUnitDto get unit; AppMembershipContractDto get contract;
/// Create a copy of AppMembershipDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppMembershipDtoCopyWith<AppMembershipDto> get copyWith => _$AppMembershipDtoCopyWithImpl<AppMembershipDto>(this as AppMembershipDto, _$identity);

  /// Serializes this AppMembershipDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AppMembershipDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppMembershipDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.suspended, _this.suspended) || other.suspended == _this.suspended)&&(identical(other.unit, _this.unit) || other.unit == _this.unit)&&(identical(other.contract, _this.contract) || other.contract == _this.contract));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AppMembershipDto;
  return Object.hash(runtimeType,_this.id,_this.role,_this.suspended,_this.unit,_this.contract);
}

@override
String toString() {
  final _this = this as AppMembershipDto;
  return 'AppMembershipDto(id: ${_this.id}, role: ${_this.role}, suspended: ${_this.suspended}, unit: ${_this.unit}, contract: ${_this.contract})';
}


}

/// @nodoc
abstract mixin class $AppMembershipDtoCopyWith<$Res>  {
  factory $AppMembershipDtoCopyWith(AppMembershipDto value, $Res Function(AppMembershipDto) _then) = _$AppMembershipDtoCopyWithImpl;
@useResult
$Res call({
 String id, AppMembershipDtoRole role, bool suspended, AppMembershipUnitDto unit, AppMembershipContractDto contract
});


$AppMembershipUnitDtoCopyWith<$Res> get unit;$AppMembershipContractDtoCopyWith<$Res> get contract;

}
/// @nodoc
class _$AppMembershipDtoCopyWithImpl<$Res>
    implements $AppMembershipDtoCopyWith<$Res> {
  _$AppMembershipDtoCopyWithImpl(this._self, this._then);

  final AppMembershipDto _self;
  final $Res Function(AppMembershipDto) _then;

/// Create a copy of AppMembershipDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? role = null,Object? suspended = null,Object? unit = null,Object? contract = null,}) {
  return _then(AppMembershipDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as AppMembershipDtoRole,suspended: null == suspended ? _self.suspended : suspended // ignore: cast_nullable_to_non_nullable
as bool,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as AppMembershipUnitDto,contract: null == contract ? _self.contract : contract // ignore: cast_nullable_to_non_nullable
as AppMembershipContractDto,
  ));
}
/// Create a copy of AppMembershipDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppMembershipUnitDtoCopyWith<$Res> get unit {
  
  return $AppMembershipUnitDtoCopyWith<$Res>(_self.unit, (value) {
    return _then(_self.copyWith(unit: value));
  });
}/// Create a copy of AppMembershipDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppMembershipContractDtoCopyWith<$Res> get contract {
  
  return $AppMembershipContractDtoCopyWith<$Res>(_self.contract, (value) {
    return _then(_self.copyWith(contract: value));
  });
}
}


/// Adds pattern-matching-related methods to [AppMembershipDto].
extension AppMembershipDtoPatterns on AppMembershipDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppMembershipDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppMembershipDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppMembershipDto value)  $default,){
final _that = this;
switch (_that) {
case _AppMembershipDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppMembershipDto value)?  $default,){
final _that = this;
switch (_that) {
case _AppMembershipDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  AppMembershipDtoRole role,  bool suspended,  AppMembershipUnitDto unit,  AppMembershipContractDto contract)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppMembershipDto() when $default != null:
return $default(_that.id,_that.role,_that.suspended,_that.unit,_that.contract);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  AppMembershipDtoRole role,  bool suspended,  AppMembershipUnitDto unit,  AppMembershipContractDto contract)  $default,) {final _that = this;
switch (_that) {
case _AppMembershipDto():
return $default(_that.id,_that.role,_that.suspended,_that.unit,_that.contract);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  AppMembershipDtoRole role,  bool suspended,  AppMembershipUnitDto unit,  AppMembershipContractDto contract)?  $default,) {final _that = this;
switch (_that) {
case _AppMembershipDto() when $default != null:
return $default(_that.id,_that.role,_that.suspended,_that.unit,_that.contract);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppMembershipDto implements AppMembershipDto {
  const _AppMembershipDto({required this.id, required this.role, required this.suspended, required this.unit, required this.contract});
  factory _AppMembershipDto.fromJson(Map<String, dynamic> json) => _$AppMembershipDtoFromJson(json);

@override final  String id;
@override final  AppMembershipDtoRole role;
/// The member can use the app; opening shows that their access is suspended.
@override final  bool suspended;
@override final  AppMembershipUnitDto unit;
@override final  AppMembershipContractDto contract;

/// Create a copy of AppMembershipDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppMembershipDtoCopyWith<_AppMembershipDto> get copyWith => __$AppMembershipDtoCopyWithImpl<_AppMembershipDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppMembershipDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppMembershipDto&&(identical(other.id, id) || other.id == id)&&(identical(other.role, role) || other.role == role)&&(identical(other.suspended, suspended) || other.suspended == suspended)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.contract, contract) || other.contract == contract));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,role,suspended,unit,contract);
}

@override
String toString() {
    return 'AppMembershipDto(id: $id, role: $role, suspended: $suspended, unit: $unit, contract: $contract)';
}


}

/// @nodoc
abstract mixin class _$AppMembershipDtoCopyWith<$Res> implements $AppMembershipDtoCopyWith<$Res> {
  factory _$AppMembershipDtoCopyWith(_AppMembershipDto value, $Res Function(_AppMembershipDto) _then) = __$AppMembershipDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, AppMembershipDtoRole role, bool suspended, AppMembershipUnitDto unit, AppMembershipContractDto contract
});


@override $AppMembershipUnitDtoCopyWith<$Res> get unit;@override $AppMembershipContractDtoCopyWith<$Res> get contract;

}
/// @nodoc
class __$AppMembershipDtoCopyWithImpl<$Res>
    implements _$AppMembershipDtoCopyWith<$Res> {
  __$AppMembershipDtoCopyWithImpl(this._self, this._then);

  final _AppMembershipDto _self;
  final $Res Function(_AppMembershipDto) _then;

/// Create a copy of AppMembershipDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? role = null,Object? suspended = null,Object? unit = null,Object? contract = null,}) {
  return _then(_AppMembershipDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as AppMembershipDtoRole,suspended: null == suspended ? _self.suspended : suspended // ignore: cast_nullable_to_non_nullable
as bool,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as AppMembershipUnitDto,contract: null == contract ? _self.contract : contract // ignore: cast_nullable_to_non_nullable
as AppMembershipContractDto,
  ));
}

/// Create a copy of AppMembershipDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppMembershipUnitDtoCopyWith<$Res> get unit {
  
  return $AppMembershipUnitDtoCopyWith<$Res>(_self.unit, (value) {
    return _then(_self.copyWith(unit: value));
  });
}/// Create a copy of AppMembershipDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppMembershipContractDtoCopyWith<$Res> get contract {
  
  return $AppMembershipContractDtoCopyWith<$Res>(_self.contract, (value) {
    return _then(_self.copyWith(contract: value));
  });
}
}

// dart format on
