// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_profile_device_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AppProfileDeviceDto {

 String get id; String? get name; AppProfileDeviceDtoPlatform get platform; DateTime get boundAt;
/// Create a copy of AppProfileDeviceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppProfileDeviceDtoCopyWith<AppProfileDeviceDto> get copyWith => _$AppProfileDeviceDtoCopyWithImpl<AppProfileDeviceDto>(this as AppProfileDeviceDto, _$identity);

  /// Serializes this AppProfileDeviceDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AppProfileDeviceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppProfileDeviceDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.platform, _this.platform) || other.platform == _this.platform)&&(identical(other.boundAt, _this.boundAt) || other.boundAt == _this.boundAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AppProfileDeviceDto;
  return Object.hash(runtimeType,_this.id,_this.name,_this.platform,_this.boundAt);
}

@override
String toString() {
  final _this = this as AppProfileDeviceDto;
  return 'AppProfileDeviceDto(id: ${_this.id}, name: ${_this.name}, platform: ${_this.platform}, boundAt: ${_this.boundAt})';
}


}

/// @nodoc
abstract mixin class $AppProfileDeviceDtoCopyWith<$Res>  {
  factory $AppProfileDeviceDtoCopyWith(AppProfileDeviceDto value, $Res Function(AppProfileDeviceDto) _then) = _$AppProfileDeviceDtoCopyWithImpl;
@useResult
$Res call({
 String id, String? name, AppProfileDeviceDtoPlatform platform, DateTime boundAt
});




}
/// @nodoc
class _$AppProfileDeviceDtoCopyWithImpl<$Res>
    implements $AppProfileDeviceDtoCopyWith<$Res> {
  _$AppProfileDeviceDtoCopyWithImpl(this._self, this._then);

  final AppProfileDeviceDto _self;
  final $Res Function(AppProfileDeviceDto) _then;

/// Create a copy of AppProfileDeviceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = freezed,Object? platform = null,Object? boundAt = null,}) {
  return _then(AppProfileDeviceDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as AppProfileDeviceDtoPlatform,boundAt: null == boundAt ? _self.boundAt : boundAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [AppProfileDeviceDto].
extension AppProfileDeviceDtoPatterns on AppProfileDeviceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppProfileDeviceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppProfileDeviceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppProfileDeviceDto value)  $default,){
final _that = this;
switch (_that) {
case _AppProfileDeviceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppProfileDeviceDto value)?  $default,){
final _that = this;
switch (_that) {
case _AppProfileDeviceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? name,  AppProfileDeviceDtoPlatform platform,  DateTime boundAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppProfileDeviceDto() when $default != null:
return $default(_that.id,_that.name,_that.platform,_that.boundAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? name,  AppProfileDeviceDtoPlatform platform,  DateTime boundAt)  $default,) {final _that = this;
switch (_that) {
case _AppProfileDeviceDto():
return $default(_that.id,_that.name,_that.platform,_that.boundAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? name,  AppProfileDeviceDtoPlatform platform,  DateTime boundAt)?  $default,) {final _that = this;
switch (_that) {
case _AppProfileDeviceDto() when $default != null:
return $default(_that.id,_that.name,_that.platform,_that.boundAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppProfileDeviceDto implements AppProfileDeviceDto {
  const _AppProfileDeviceDto({required this.id, required this.name, required this.platform, required this.boundAt});
  factory _AppProfileDeviceDto.fromJson(Map<String, dynamic> json) => _$AppProfileDeviceDtoFromJson(json);

@override final  String id;
@override final  String? name;
@override final  AppProfileDeviceDtoPlatform platform;
@override final  DateTime boundAt;

/// Create a copy of AppProfileDeviceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppProfileDeviceDtoCopyWith<_AppProfileDeviceDto> get copyWith => __$AppProfileDeviceDtoCopyWithImpl<_AppProfileDeviceDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppProfileDeviceDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppProfileDeviceDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.platform, platform) || other.platform == platform)&&(identical(other.boundAt, boundAt) || other.boundAt == boundAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,platform,boundAt);
}

@override
String toString() {
    return 'AppProfileDeviceDto(id: $id, name: $name, platform: $platform, boundAt: $boundAt)';
}


}

/// @nodoc
abstract mixin class _$AppProfileDeviceDtoCopyWith<$Res> implements $AppProfileDeviceDtoCopyWith<$Res> {
  factory _$AppProfileDeviceDtoCopyWith(_AppProfileDeviceDto value, $Res Function(_AppProfileDeviceDto) _then) = __$AppProfileDeviceDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String? name, AppProfileDeviceDtoPlatform platform, DateTime boundAt
});




}
/// @nodoc
class __$AppProfileDeviceDtoCopyWithImpl<$Res>
    implements _$AppProfileDeviceDtoCopyWith<$Res> {
  __$AppProfileDeviceDtoCopyWithImpl(this._self, this._then);

  final _AppProfileDeviceDto _self;
  final $Res Function(_AppProfileDeviceDto) _then;

/// Create a copy of AppProfileDeviceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = freezed,Object? platform = null,Object? boundAt = null,}) {
  return _then(_AppProfileDeviceDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as AppProfileDeviceDtoPlatform,boundAt: null == boundAt ? _self.boundAt : boundAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
