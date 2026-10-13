// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'service_restriction_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ServiceRestrictionDto {

 ServiceRestrictionDtoService get service; ServiceRestrictionDtoCreatedByType get createdByType; String get id; String get createdById; DateTime get createdAt;
/// Create a copy of ServiceRestrictionDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServiceRestrictionDtoCopyWith<ServiceRestrictionDto> get copyWith => _$ServiceRestrictionDtoCopyWithImpl<ServiceRestrictionDto>(this as ServiceRestrictionDto, _$identity);

  /// Serializes this ServiceRestrictionDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ServiceRestrictionDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServiceRestrictionDto&&(identical(other.service, _this.service) || other.service == _this.service)&&(identical(other.createdByType, _this.createdByType) || other.createdByType == _this.createdByType)&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.createdById, _this.createdById) || other.createdById == _this.createdById)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ServiceRestrictionDto;
  return Object.hash(runtimeType,_this.service,_this.createdByType,_this.id,_this.createdById,_this.createdAt);
}

@override
String toString() {
  final _this = this as ServiceRestrictionDto;
  return 'ServiceRestrictionDto(service: ${_this.service}, createdByType: ${_this.createdByType}, id: ${_this.id}, createdById: ${_this.createdById}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $ServiceRestrictionDtoCopyWith<$Res>  {
  factory $ServiceRestrictionDtoCopyWith(ServiceRestrictionDto value, $Res Function(ServiceRestrictionDto) _then) = _$ServiceRestrictionDtoCopyWithImpl;
@useResult
$Res call({
 ServiceRestrictionDtoService service, ServiceRestrictionDtoCreatedByType createdByType, String id, String createdById, DateTime createdAt
});




}
/// @nodoc
class _$ServiceRestrictionDtoCopyWithImpl<$Res>
    implements $ServiceRestrictionDtoCopyWith<$Res> {
  _$ServiceRestrictionDtoCopyWithImpl(this._self, this._then);

  final ServiceRestrictionDto _self;
  final $Res Function(ServiceRestrictionDto) _then;

/// Create a copy of ServiceRestrictionDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? service = null,Object? createdByType = null,Object? id = null,Object? createdById = null,Object? createdAt = null,}) {
  return _then(ServiceRestrictionDto(
service: null == service ? _self.service : service // ignore: cast_nullable_to_non_nullable
as ServiceRestrictionDtoService,createdByType: null == createdByType ? _self.createdByType : createdByType // ignore: cast_nullable_to_non_nullable
as ServiceRestrictionDtoCreatedByType,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,createdById: null == createdById ? _self.createdById : createdById // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [ServiceRestrictionDto].
extension ServiceRestrictionDtoPatterns on ServiceRestrictionDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ServiceRestrictionDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ServiceRestrictionDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ServiceRestrictionDto value)  $default,){
final _that = this;
switch (_that) {
case _ServiceRestrictionDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ServiceRestrictionDto value)?  $default,){
final _that = this;
switch (_that) {
case _ServiceRestrictionDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ServiceRestrictionDtoService service,  ServiceRestrictionDtoCreatedByType createdByType,  String id,  String createdById,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ServiceRestrictionDto() when $default != null:
return $default(_that.service,_that.createdByType,_that.id,_that.createdById,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ServiceRestrictionDtoService service,  ServiceRestrictionDtoCreatedByType createdByType,  String id,  String createdById,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _ServiceRestrictionDto():
return $default(_that.service,_that.createdByType,_that.id,_that.createdById,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ServiceRestrictionDtoService service,  ServiceRestrictionDtoCreatedByType createdByType,  String id,  String createdById,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _ServiceRestrictionDto() when $default != null:
return $default(_that.service,_that.createdByType,_that.id,_that.createdById,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ServiceRestrictionDto implements ServiceRestrictionDto {
  const _ServiceRestrictionDto({required this.service, required this.createdByType, required this.id, required this.createdById, required this.createdAt});
  factory _ServiceRestrictionDto.fromJson(Map<String, dynamic> json) => _$ServiceRestrictionDtoFromJson(json);

@override final  ServiceRestrictionDtoService service;
@override final  ServiceRestrictionDtoCreatedByType createdByType;
@override final  String id;
@override final  String createdById;
@override final  DateTime createdAt;

/// Create a copy of ServiceRestrictionDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServiceRestrictionDtoCopyWith<_ServiceRestrictionDto> get copyWith => __$ServiceRestrictionDtoCopyWithImpl<_ServiceRestrictionDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ServiceRestrictionDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServiceRestrictionDto&&(identical(other.service, service) || other.service == service)&&(identical(other.createdByType, createdByType) || other.createdByType == createdByType)&&(identical(other.id, id) || other.id == id)&&(identical(other.createdById, createdById) || other.createdById == createdById)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,service,createdByType,id,createdById,createdAt);
}

@override
String toString() {
    return 'ServiceRestrictionDto(service: $service, createdByType: $createdByType, id: $id, createdById: $createdById, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$ServiceRestrictionDtoCopyWith<$Res> implements $ServiceRestrictionDtoCopyWith<$Res> {
  factory _$ServiceRestrictionDtoCopyWith(_ServiceRestrictionDto value, $Res Function(_ServiceRestrictionDto) _then) = __$ServiceRestrictionDtoCopyWithImpl;
@override @useResult
$Res call({
 ServiceRestrictionDtoService service, ServiceRestrictionDtoCreatedByType createdByType, String id, String createdById, DateTime createdAt
});




}
/// @nodoc
class __$ServiceRestrictionDtoCopyWithImpl<$Res>
    implements _$ServiceRestrictionDtoCopyWith<$Res> {
  __$ServiceRestrictionDtoCopyWithImpl(this._self, this._then);

  final _ServiceRestrictionDto _self;
  final $Res Function(_ServiceRestrictionDto) _then;

/// Create a copy of ServiceRestrictionDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? service = null,Object? createdByType = null,Object? id = null,Object? createdById = null,Object? createdAt = null,}) {
  return _then(_ServiceRestrictionDto(
service: null == service ? _self.service : service // ignore: cast_nullable_to_non_nullable
as ServiceRestrictionDtoService,createdByType: null == createdByType ? _self.createdByType : createdByType // ignore: cast_nullable_to_non_nullable
as ServiceRestrictionDtoCreatedByType,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,createdById: null == createdById ? _self.createdById : createdById // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
