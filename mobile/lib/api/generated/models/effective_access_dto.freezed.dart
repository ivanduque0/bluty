// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'effective_access_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EffectiveAccessDto {

 List<GateAccessDto> get gates; List<ServiceAccessDto> get services;
/// Create a copy of EffectiveAccessDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EffectiveAccessDtoCopyWith<EffectiveAccessDto> get copyWith => _$EffectiveAccessDtoCopyWithImpl<EffectiveAccessDto>(this as EffectiveAccessDto, _$identity);

  /// Serializes this EffectiveAccessDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as EffectiveAccessDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EffectiveAccessDto&&const DeepCollectionEquality().equals(other.gates, _this.gates)&&const DeepCollectionEquality().equals(other.services, _this.services));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as EffectiveAccessDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.gates),const DeepCollectionEquality().hash(_this.services));
}

@override
String toString() {
  final _this = this as EffectiveAccessDto;
  return 'EffectiveAccessDto(gates: ${_this.gates}, services: ${_this.services})';
}


}

/// @nodoc
abstract mixin class $EffectiveAccessDtoCopyWith<$Res>  {
  factory $EffectiveAccessDtoCopyWith(EffectiveAccessDto value, $Res Function(EffectiveAccessDto) _then) = _$EffectiveAccessDtoCopyWithImpl;
@useResult
$Res call({
 List<GateAccessDto> gates, List<ServiceAccessDto> services
});




}
/// @nodoc
class _$EffectiveAccessDtoCopyWithImpl<$Res>
    implements $EffectiveAccessDtoCopyWith<$Res> {
  _$EffectiveAccessDtoCopyWithImpl(this._self, this._then);

  final EffectiveAccessDto _self;
  final $Res Function(EffectiveAccessDto) _then;

/// Create a copy of EffectiveAccessDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? gates = null,Object? services = null,}) {
  return _then(EffectiveAccessDto(
gates: null == gates ? _self.gates : gates // ignore: cast_nullable_to_non_nullable
as List<GateAccessDto>,services: null == services ? _self.services : services // ignore: cast_nullable_to_non_nullable
as List<ServiceAccessDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [EffectiveAccessDto].
extension EffectiveAccessDtoPatterns on EffectiveAccessDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EffectiveAccessDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EffectiveAccessDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EffectiveAccessDto value)  $default,){
final _that = this;
switch (_that) {
case _EffectiveAccessDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EffectiveAccessDto value)?  $default,){
final _that = this;
switch (_that) {
case _EffectiveAccessDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<GateAccessDto> gates,  List<ServiceAccessDto> services)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EffectiveAccessDto() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<GateAccessDto> gates,  List<ServiceAccessDto> services)  $default,) {final _that = this;
switch (_that) {
case _EffectiveAccessDto():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<GateAccessDto> gates,  List<ServiceAccessDto> services)?  $default,) {final _that = this;
switch (_that) {
case _EffectiveAccessDto() when $default != null:
return $default(_that.gates,_that.services);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EffectiveAccessDto implements EffectiveAccessDto {
  const _EffectiveAccessDto({required  List<GateAccessDto> gates, required  List<ServiceAccessDto> services}): _gates = gates,_services = services;
  factory _EffectiveAccessDto.fromJson(Map<String, dynamic> json) => _$EffectiveAccessDtoFromJson(json);

 final  List<GateAccessDto> _gates;
@override List<GateAccessDto> get gates {
  if (_gates is EqualUnmodifiableListView) return _gates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_gates);
}

 final  List<ServiceAccessDto> _services;
@override List<ServiceAccessDto> get services {
  if (_services is EqualUnmodifiableListView) return _services;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_services);
}


/// Create a copy of EffectiveAccessDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EffectiveAccessDtoCopyWith<_EffectiveAccessDto> get copyWith => __$EffectiveAccessDtoCopyWithImpl<_EffectiveAccessDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EffectiveAccessDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EffectiveAccessDto&&const DeepCollectionEquality().equals(other.gates, _gates)&&const DeepCollectionEquality().equals(other.services, _services));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_gates),const DeepCollectionEquality().hash(_services));
}

@override
String toString() {
    return 'EffectiveAccessDto(gates: $gates, services: $services)';
}


}

/// @nodoc
abstract mixin class _$EffectiveAccessDtoCopyWith<$Res> implements $EffectiveAccessDtoCopyWith<$Res> {
  factory _$EffectiveAccessDtoCopyWith(_EffectiveAccessDto value, $Res Function(_EffectiveAccessDto) _then) = __$EffectiveAccessDtoCopyWithImpl;
@override @useResult
$Res call({
 List<GateAccessDto> gates, List<ServiceAccessDto> services
});




}
/// @nodoc
class __$EffectiveAccessDtoCopyWithImpl<$Res>
    implements _$EffectiveAccessDtoCopyWith<$Res> {
  __$EffectiveAccessDtoCopyWithImpl(this._self, this._then);

  final _EffectiveAccessDto _self;
  final $Res Function(_EffectiveAccessDto) _then;

/// Create a copy of EffectiveAccessDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? gates = null,Object? services = null,}) {
  return _then(_EffectiveAccessDto(
gates: null == gates ? _self._gates : gates // ignore: cast_nullable_to_non_nullable
as List<GateAccessDto>,services: null == services ? _self._services : services // ignore: cast_nullable_to_non_nullable
as List<ServiceAccessDto>,
  ));
}


}

// dart format on
