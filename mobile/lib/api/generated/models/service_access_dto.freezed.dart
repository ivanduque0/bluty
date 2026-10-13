// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'service_access_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ServiceAccessDto {

 ServiceAccessDtoService get service; ServiceAccessDtoRestrictedAt? get restrictedAt; bool get allowed;
/// Create a copy of ServiceAccessDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServiceAccessDtoCopyWith<ServiceAccessDto> get copyWith => _$ServiceAccessDtoCopyWithImpl<ServiceAccessDto>(this as ServiceAccessDto, _$identity);

  /// Serializes this ServiceAccessDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ServiceAccessDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServiceAccessDto&&(identical(other.service, _this.service) || other.service == _this.service)&&(identical(other.restrictedAt, _this.restrictedAt) || other.restrictedAt == _this.restrictedAt)&&(identical(other.allowed, _this.allowed) || other.allowed == _this.allowed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ServiceAccessDto;
  return Object.hash(runtimeType,_this.service,_this.restrictedAt,_this.allowed);
}

@override
String toString() {
  final _this = this as ServiceAccessDto;
  return 'ServiceAccessDto(service: ${_this.service}, restrictedAt: ${_this.restrictedAt}, allowed: ${_this.allowed})';
}


}

/// @nodoc
abstract mixin class $ServiceAccessDtoCopyWith<$Res>  {
  factory $ServiceAccessDtoCopyWith(ServiceAccessDto value, $Res Function(ServiceAccessDto) _then) = _$ServiceAccessDtoCopyWithImpl;
@useResult
$Res call({
 ServiceAccessDtoService service, ServiceAccessDtoRestrictedAt? restrictedAt, bool allowed
});




}
/// @nodoc
class _$ServiceAccessDtoCopyWithImpl<$Res>
    implements $ServiceAccessDtoCopyWith<$Res> {
  _$ServiceAccessDtoCopyWithImpl(this._self, this._then);

  final ServiceAccessDto _self;
  final $Res Function(ServiceAccessDto) _then;

/// Create a copy of ServiceAccessDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? service = null,Object? restrictedAt = freezed,Object? allowed = null,}) {
  return _then(ServiceAccessDto(
service: null == service ? _self.service : service // ignore: cast_nullable_to_non_nullable
as ServiceAccessDtoService,restrictedAt: freezed == restrictedAt ? _self.restrictedAt : restrictedAt // ignore: cast_nullable_to_non_nullable
as ServiceAccessDtoRestrictedAt?,allowed: null == allowed ? _self.allowed : allowed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ServiceAccessDto].
extension ServiceAccessDtoPatterns on ServiceAccessDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ServiceAccessDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ServiceAccessDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ServiceAccessDto value)  $default,){
final _that = this;
switch (_that) {
case _ServiceAccessDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ServiceAccessDto value)?  $default,){
final _that = this;
switch (_that) {
case _ServiceAccessDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ServiceAccessDtoService service,  ServiceAccessDtoRestrictedAt? restrictedAt,  bool allowed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ServiceAccessDto() when $default != null:
return $default(_that.service,_that.restrictedAt,_that.allowed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ServiceAccessDtoService service,  ServiceAccessDtoRestrictedAt? restrictedAt,  bool allowed)  $default,) {final _that = this;
switch (_that) {
case _ServiceAccessDto():
return $default(_that.service,_that.restrictedAt,_that.allowed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ServiceAccessDtoService service,  ServiceAccessDtoRestrictedAt? restrictedAt,  bool allowed)?  $default,) {final _that = this;
switch (_that) {
case _ServiceAccessDto() when $default != null:
return $default(_that.service,_that.restrictedAt,_that.allowed);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ServiceAccessDto implements ServiceAccessDto {
  const _ServiceAccessDto({required this.service, required this.restrictedAt, required this.allowed});
  factory _ServiceAccessDto.fromJson(Map<String, dynamic> json) => _$ServiceAccessDtoFromJson(json);

@override final  ServiceAccessDtoService service;
@override final  ServiceAccessDtoRestrictedAt? restrictedAt;
@override final  bool allowed;

/// Create a copy of ServiceAccessDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServiceAccessDtoCopyWith<_ServiceAccessDto> get copyWith => __$ServiceAccessDtoCopyWithImpl<_ServiceAccessDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ServiceAccessDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServiceAccessDto&&(identical(other.service, service) || other.service == service)&&(identical(other.restrictedAt, restrictedAt) || other.restrictedAt == restrictedAt)&&(identical(other.allowed, allowed) || other.allowed == allowed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,service,restrictedAt,allowed);
}

@override
String toString() {
    return 'ServiceAccessDto(service: $service, restrictedAt: $restrictedAt, allowed: $allowed)';
}


}

/// @nodoc
abstract mixin class _$ServiceAccessDtoCopyWith<$Res> implements $ServiceAccessDtoCopyWith<$Res> {
  factory _$ServiceAccessDtoCopyWith(_ServiceAccessDto value, $Res Function(_ServiceAccessDto) _then) = __$ServiceAccessDtoCopyWithImpl;
@override @useResult
$Res call({
 ServiceAccessDtoService service, ServiceAccessDtoRestrictedAt? restrictedAt, bool allowed
});




}
/// @nodoc
class __$ServiceAccessDtoCopyWithImpl<$Res>
    implements _$ServiceAccessDtoCopyWith<$Res> {
  __$ServiceAccessDtoCopyWithImpl(this._self, this._then);

  final _ServiceAccessDto _self;
  final $Res Function(_ServiceAccessDto) _then;

/// Create a copy of ServiceAccessDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? service = null,Object? restrictedAt = freezed,Object? allowed = null,}) {
  return _then(_ServiceAccessDto(
service: null == service ? _self.service : service // ignore: cast_nullable_to_non_nullable
as ServiceAccessDtoService,restrictedAt: freezed == restrictedAt ? _self.restrictedAt : restrictedAt // ignore: cast_nullable_to_non_nullable
as ServiceAccessDtoRestrictedAt?,allowed: null == allowed ? _self.allowed : allowed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
