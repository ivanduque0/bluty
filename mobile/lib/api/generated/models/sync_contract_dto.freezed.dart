// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sync_contract_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SyncContractDto {

 String get id; String get name;/// IANA time zone in which the schedule is evaluated.
 String get timezone;/// How many primary members a unit may have. Suspended members count; a removed one.
/// frees the slot.
 num get maxPrimaryPerUnit;/// How many secondary members a unit may have (shown to primaries when adding one).
 num get maxSecondaryPerUnit;/// How many employees a unit may have.
 num get maxEmployeePerUnit;
/// Create a copy of SyncContractDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncContractDtoCopyWith<SyncContractDto> get copyWith => _$SyncContractDtoCopyWithImpl<SyncContractDto>(this as SyncContractDto, _$identity);

  /// Serializes this SyncContractDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SyncContractDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncContractDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&(identical(other.maxPrimaryPerUnit, _this.maxPrimaryPerUnit) || other.maxPrimaryPerUnit == _this.maxPrimaryPerUnit)&&(identical(other.maxSecondaryPerUnit, _this.maxSecondaryPerUnit) || other.maxSecondaryPerUnit == _this.maxSecondaryPerUnit)&&(identical(other.maxEmployeePerUnit, _this.maxEmployeePerUnit) || other.maxEmployeePerUnit == _this.maxEmployeePerUnit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SyncContractDto;
  return Object.hash(runtimeType,_this.id,_this.name,_this.timezone,_this.maxPrimaryPerUnit,_this.maxSecondaryPerUnit,_this.maxEmployeePerUnit);
}

@override
String toString() {
  final _this = this as SyncContractDto;
  return 'SyncContractDto(id: ${_this.id}, name: ${_this.name}, timezone: ${_this.timezone}, maxPrimaryPerUnit: ${_this.maxPrimaryPerUnit}, maxSecondaryPerUnit: ${_this.maxSecondaryPerUnit}, maxEmployeePerUnit: ${_this.maxEmployeePerUnit})';
}


}

/// @nodoc
abstract mixin class $SyncContractDtoCopyWith<$Res>  {
  factory $SyncContractDtoCopyWith(SyncContractDto value, $Res Function(SyncContractDto) _then) = _$SyncContractDtoCopyWithImpl;
@useResult
$Res call({
 String id, String name, String timezone, num maxPrimaryPerUnit, num maxSecondaryPerUnit, num maxEmployeePerUnit
});




}
/// @nodoc
class _$SyncContractDtoCopyWithImpl<$Res>
    implements $SyncContractDtoCopyWith<$Res> {
  _$SyncContractDtoCopyWithImpl(this._self, this._then);

  final SyncContractDto _self;
  final $Res Function(SyncContractDto) _then;

/// Create a copy of SyncContractDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? timezone = null,Object? maxPrimaryPerUnit = null,Object? maxSecondaryPerUnit = null,Object? maxEmployeePerUnit = null,}) {
  return _then(SyncContractDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,maxPrimaryPerUnit: null == maxPrimaryPerUnit ? _self.maxPrimaryPerUnit : maxPrimaryPerUnit // ignore: cast_nullable_to_non_nullable
as num,maxSecondaryPerUnit: null == maxSecondaryPerUnit ? _self.maxSecondaryPerUnit : maxSecondaryPerUnit // ignore: cast_nullable_to_non_nullable
as num,maxEmployeePerUnit: null == maxEmployeePerUnit ? _self.maxEmployeePerUnit : maxEmployeePerUnit // ignore: cast_nullable_to_non_nullable
as num,
  ));
}

}


/// Adds pattern-matching-related methods to [SyncContractDto].
extension SyncContractDtoPatterns on SyncContractDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SyncContractDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SyncContractDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SyncContractDto value)  $default,){
final _that = this;
switch (_that) {
case _SyncContractDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SyncContractDto value)?  $default,){
final _that = this;
switch (_that) {
case _SyncContractDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String timezone,  num maxPrimaryPerUnit,  num maxSecondaryPerUnit,  num maxEmployeePerUnit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SyncContractDto() when $default != null:
return $default(_that.id,_that.name,_that.timezone,_that.maxPrimaryPerUnit,_that.maxSecondaryPerUnit,_that.maxEmployeePerUnit);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String timezone,  num maxPrimaryPerUnit,  num maxSecondaryPerUnit,  num maxEmployeePerUnit)  $default,) {final _that = this;
switch (_that) {
case _SyncContractDto():
return $default(_that.id,_that.name,_that.timezone,_that.maxPrimaryPerUnit,_that.maxSecondaryPerUnit,_that.maxEmployeePerUnit);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String timezone,  num maxPrimaryPerUnit,  num maxSecondaryPerUnit,  num maxEmployeePerUnit)?  $default,) {final _that = this;
switch (_that) {
case _SyncContractDto() when $default != null:
return $default(_that.id,_that.name,_that.timezone,_that.maxPrimaryPerUnit,_that.maxSecondaryPerUnit,_that.maxEmployeePerUnit);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SyncContractDto implements SyncContractDto {
  const _SyncContractDto({required this.id, required this.name, required this.timezone, required this.maxPrimaryPerUnit, required this.maxSecondaryPerUnit, required this.maxEmployeePerUnit});
  factory _SyncContractDto.fromJson(Map<String, dynamic> json) => _$SyncContractDtoFromJson(json);

@override final  String id;
@override final  String name;
/// IANA time zone in which the schedule is evaluated.
@override final  String timezone;
/// How many primary members a unit may have. Suspended members count; a removed one.
/// frees the slot.
@override final  num maxPrimaryPerUnit;
/// How many secondary members a unit may have (shown to primaries when adding one).
@override final  num maxSecondaryPerUnit;
/// How many employees a unit may have.
@override final  num maxEmployeePerUnit;

/// Create a copy of SyncContractDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SyncContractDtoCopyWith<_SyncContractDto> get copyWith => __$SyncContractDtoCopyWithImpl<_SyncContractDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SyncContractDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SyncContractDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.maxPrimaryPerUnit, maxPrimaryPerUnit) || other.maxPrimaryPerUnit == maxPrimaryPerUnit)&&(identical(other.maxSecondaryPerUnit, maxSecondaryPerUnit) || other.maxSecondaryPerUnit == maxSecondaryPerUnit)&&(identical(other.maxEmployeePerUnit, maxEmployeePerUnit) || other.maxEmployeePerUnit == maxEmployeePerUnit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,timezone,maxPrimaryPerUnit,maxSecondaryPerUnit,maxEmployeePerUnit);
}

@override
String toString() {
    return 'SyncContractDto(id: $id, name: $name, timezone: $timezone, maxPrimaryPerUnit: $maxPrimaryPerUnit, maxSecondaryPerUnit: $maxSecondaryPerUnit, maxEmployeePerUnit: $maxEmployeePerUnit)';
}


}

/// @nodoc
abstract mixin class _$SyncContractDtoCopyWith<$Res> implements $SyncContractDtoCopyWith<$Res> {
  factory _$SyncContractDtoCopyWith(_SyncContractDto value, $Res Function(_SyncContractDto) _then) = __$SyncContractDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String timezone, num maxPrimaryPerUnit, num maxSecondaryPerUnit, num maxEmployeePerUnit
});




}
/// @nodoc
class __$SyncContractDtoCopyWithImpl<$Res>
    implements _$SyncContractDtoCopyWith<$Res> {
  __$SyncContractDtoCopyWithImpl(this._self, this._then);

  final _SyncContractDto _self;
  final $Res Function(_SyncContractDto) _then;

/// Create a copy of SyncContractDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? timezone = null,Object? maxPrimaryPerUnit = null,Object? maxSecondaryPerUnit = null,Object? maxEmployeePerUnit = null,}) {
  return _then(_SyncContractDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,maxPrimaryPerUnit: null == maxPrimaryPerUnit ? _self.maxPrimaryPerUnit : maxPrimaryPerUnit // ignore: cast_nullable_to_non_nullable
as num,maxSecondaryPerUnit: null == maxSecondaryPerUnit ? _self.maxSecondaryPerUnit : maxSecondaryPerUnit // ignore: cast_nullable_to_non_nullable
as num,maxEmployeePerUnit: null == maxEmployeePerUnit ? _self.maxEmployeePerUnit : maxEmployeePerUnit // ignore: cast_nullable_to_non_nullable
as num,
  ));
}


}

// dart format on
