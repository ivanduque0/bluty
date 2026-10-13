// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'restrictions_at_level_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RestrictionsAtLevelDto {

 List<GateRestrictionDto> get gates; List<ServiceRestrictionDto> get services;
/// Create a copy of RestrictionsAtLevelDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RestrictionsAtLevelDtoCopyWith<RestrictionsAtLevelDto> get copyWith => _$RestrictionsAtLevelDtoCopyWithImpl<RestrictionsAtLevelDto>(this as RestrictionsAtLevelDto, _$identity);

  /// Serializes this RestrictionsAtLevelDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RestrictionsAtLevelDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RestrictionsAtLevelDto&&const DeepCollectionEquality().equals(other.gates, _this.gates)&&const DeepCollectionEquality().equals(other.services, _this.services));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RestrictionsAtLevelDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.gates),const DeepCollectionEquality().hash(_this.services));
}

@override
String toString() {
  final _this = this as RestrictionsAtLevelDto;
  return 'RestrictionsAtLevelDto(gates: ${_this.gates}, services: ${_this.services})';
}


}

/// @nodoc
abstract mixin class $RestrictionsAtLevelDtoCopyWith<$Res>  {
  factory $RestrictionsAtLevelDtoCopyWith(RestrictionsAtLevelDto value, $Res Function(RestrictionsAtLevelDto) _then) = _$RestrictionsAtLevelDtoCopyWithImpl;
@useResult
$Res call({
 List<GateRestrictionDto> gates, List<ServiceRestrictionDto> services
});




}
/// @nodoc
class _$RestrictionsAtLevelDtoCopyWithImpl<$Res>
    implements $RestrictionsAtLevelDtoCopyWith<$Res> {
  _$RestrictionsAtLevelDtoCopyWithImpl(this._self, this._then);

  final RestrictionsAtLevelDto _self;
  final $Res Function(RestrictionsAtLevelDto) _then;

/// Create a copy of RestrictionsAtLevelDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? gates = null,Object? services = null,}) {
  return _then(RestrictionsAtLevelDto(
gates: null == gates ? _self.gates : gates // ignore: cast_nullable_to_non_nullable
as List<GateRestrictionDto>,services: null == services ? _self.services : services // ignore: cast_nullable_to_non_nullable
as List<ServiceRestrictionDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [RestrictionsAtLevelDto].
extension RestrictionsAtLevelDtoPatterns on RestrictionsAtLevelDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RestrictionsAtLevelDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RestrictionsAtLevelDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RestrictionsAtLevelDto value)  $default,){
final _that = this;
switch (_that) {
case _RestrictionsAtLevelDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RestrictionsAtLevelDto value)?  $default,){
final _that = this;
switch (_that) {
case _RestrictionsAtLevelDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<GateRestrictionDto> gates,  List<ServiceRestrictionDto> services)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RestrictionsAtLevelDto() when $default != null:
return $default(_that.gates,_that.services);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<GateRestrictionDto> gates,  List<ServiceRestrictionDto> services)  $default,) {final _that = this;
switch (_that) {
case _RestrictionsAtLevelDto():
return $default(_that.gates,_that.services);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<GateRestrictionDto> gates,  List<ServiceRestrictionDto> services)?  $default,) {final _that = this;
switch (_that) {
case _RestrictionsAtLevelDto() when $default != null:
return $default(_that.gates,_that.services);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RestrictionsAtLevelDto implements RestrictionsAtLevelDto {
  const _RestrictionsAtLevelDto({required  List<GateRestrictionDto> gates, required  List<ServiceRestrictionDto> services}): _gates = gates,_services = services;
  factory _RestrictionsAtLevelDto.fromJson(Map<String, dynamic> json) => _$RestrictionsAtLevelDtoFromJson(json);

 final  List<GateRestrictionDto> _gates;
@override List<GateRestrictionDto> get gates {
  if (_gates is EqualUnmodifiableListView) return _gates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_gates);
}

 final  List<ServiceRestrictionDto> _services;
@override List<ServiceRestrictionDto> get services {
  if (_services is EqualUnmodifiableListView) return _services;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_services);
}


/// Create a copy of RestrictionsAtLevelDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RestrictionsAtLevelDtoCopyWith<_RestrictionsAtLevelDto> get copyWith => __$RestrictionsAtLevelDtoCopyWithImpl<_RestrictionsAtLevelDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RestrictionsAtLevelDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RestrictionsAtLevelDto&&const DeepCollectionEquality().equals(other.gates, _gates)&&const DeepCollectionEquality().equals(other.services, _services));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_gates),const DeepCollectionEquality().hash(_services));
}

@override
String toString() {
    return 'RestrictionsAtLevelDto(gates: $gates, services: $services)';
}


}

/// @nodoc
abstract mixin class _$RestrictionsAtLevelDtoCopyWith<$Res> implements $RestrictionsAtLevelDtoCopyWith<$Res> {
  factory _$RestrictionsAtLevelDtoCopyWith(_RestrictionsAtLevelDto value, $Res Function(_RestrictionsAtLevelDto) _then) = __$RestrictionsAtLevelDtoCopyWithImpl;
@override @useResult
$Res call({
 List<GateRestrictionDto> gates, List<ServiceRestrictionDto> services
});




}
/// @nodoc
class __$RestrictionsAtLevelDtoCopyWithImpl<$Res>
    implements _$RestrictionsAtLevelDtoCopyWith<$Res> {
  __$RestrictionsAtLevelDtoCopyWithImpl(this._self, this._then);

  final _RestrictionsAtLevelDto _self;
  final $Res Function(_RestrictionsAtLevelDto) _then;

/// Create a copy of RestrictionsAtLevelDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? gates = null,Object? services = null,}) {
  return _then(_RestrictionsAtLevelDto(
gates: null == gates ? _self._gates : gates // ignore: cast_nullable_to_non_nullable
as List<GateRestrictionDto>,services: null == services ? _self._services : services // ignore: cast_nullable_to_non_nullable
as List<ServiceRestrictionDto>,
  ));
}


}

// dart format on
