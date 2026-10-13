// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_login_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AppLoginDto {

/// Numbers without a country code are read as Venezuelan.
 String get phone; AppLoginDtoPlatform get platform;/// `ANDROID_ID` on Android; an app-generated UUID stored in the Keychain on iOS.
 String get deviceIdentifier;/// Shown in the CMS so staff can recognise the phone.
 String? get deviceName;
/// Create a copy of AppLoginDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppLoginDtoCopyWith<AppLoginDto> get copyWith => _$AppLoginDtoCopyWithImpl<AppLoginDto>(this as AppLoginDto, _$identity);

  /// Serializes this AppLoginDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AppLoginDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppLoginDto&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.platform, _this.platform) || other.platform == _this.platform)&&(identical(other.deviceIdentifier, _this.deviceIdentifier) || other.deviceIdentifier == _this.deviceIdentifier)&&(identical(other.deviceName, _this.deviceName) || other.deviceName == _this.deviceName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AppLoginDto;
  return Object.hash(runtimeType,_this.phone,_this.platform,_this.deviceIdentifier,_this.deviceName);
}

@override
String toString() {
  final _this = this as AppLoginDto;
  return 'AppLoginDto(phone: ${_this.phone}, platform: ${_this.platform}, deviceIdentifier: ${_this.deviceIdentifier}, deviceName: ${_this.deviceName})';
}


}

/// @nodoc
abstract mixin class $AppLoginDtoCopyWith<$Res>  {
  factory $AppLoginDtoCopyWith(AppLoginDto value, $Res Function(AppLoginDto) _then) = _$AppLoginDtoCopyWithImpl;
@useResult
$Res call({
 String phone, AppLoginDtoPlatform platform, String deviceIdentifier, String? deviceName
});




}
/// @nodoc
class _$AppLoginDtoCopyWithImpl<$Res>
    implements $AppLoginDtoCopyWith<$Res> {
  _$AppLoginDtoCopyWithImpl(this._self, this._then);

  final AppLoginDto _self;
  final $Res Function(AppLoginDto) _then;

/// Create a copy of AppLoginDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phone = null,Object? platform = null,Object? deviceIdentifier = null,Object? deviceName = freezed,}) {
  return _then(AppLoginDto(
phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as AppLoginDtoPlatform,deviceIdentifier: null == deviceIdentifier ? _self.deviceIdentifier : deviceIdentifier // ignore: cast_nullable_to_non_nullable
as String,deviceName: freezed == deviceName ? _self.deviceName : deviceName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AppLoginDto].
extension AppLoginDtoPatterns on AppLoginDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppLoginDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppLoginDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppLoginDto value)  $default,){
final _that = this;
switch (_that) {
case _AppLoginDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppLoginDto value)?  $default,){
final _that = this;
switch (_that) {
case _AppLoginDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String phone,  AppLoginDtoPlatform platform,  String deviceIdentifier,  String? deviceName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppLoginDto() when $default != null:
return $default(_that.phone,_that.platform,_that.deviceIdentifier,_that.deviceName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String phone,  AppLoginDtoPlatform platform,  String deviceIdentifier,  String? deviceName)  $default,) {final _that = this;
switch (_that) {
case _AppLoginDto():
return $default(_that.phone,_that.platform,_that.deviceIdentifier,_that.deviceName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String phone,  AppLoginDtoPlatform platform,  String deviceIdentifier,  String? deviceName)?  $default,) {final _that = this;
switch (_that) {
case _AppLoginDto() when $default != null:
return $default(_that.phone,_that.platform,_that.deviceIdentifier,_that.deviceName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppLoginDto implements AppLoginDto {
  const _AppLoginDto({required this.phone, required this.platform, required this.deviceIdentifier, this.deviceName});
  factory _AppLoginDto.fromJson(Map<String, dynamic> json) => _$AppLoginDtoFromJson(json);

/// Numbers without a country code are read as Venezuelan.
@override final  String phone;
@override final  AppLoginDtoPlatform platform;
/// `ANDROID_ID` on Android; an app-generated UUID stored in the Keychain on iOS.
@override final  String deviceIdentifier;
/// Shown in the CMS so staff can recognise the phone.
@override final  String? deviceName;

/// Create a copy of AppLoginDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppLoginDtoCopyWith<_AppLoginDto> get copyWith => __$AppLoginDtoCopyWithImpl<_AppLoginDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppLoginDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppLoginDto&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.platform, platform) || other.platform == platform)&&(identical(other.deviceIdentifier, deviceIdentifier) || other.deviceIdentifier == deviceIdentifier)&&(identical(other.deviceName, deviceName) || other.deviceName == deviceName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,phone,platform,deviceIdentifier,deviceName);
}

@override
String toString() {
    return 'AppLoginDto(phone: $phone, platform: $platform, deviceIdentifier: $deviceIdentifier, deviceName: $deviceName)';
}


}

/// @nodoc
abstract mixin class _$AppLoginDtoCopyWith<$Res> implements $AppLoginDtoCopyWith<$Res> {
  factory _$AppLoginDtoCopyWith(_AppLoginDto value, $Res Function(_AppLoginDto) _then) = __$AppLoginDtoCopyWithImpl;
@override @useResult
$Res call({
 String phone, AppLoginDtoPlatform platform, String deviceIdentifier, String? deviceName
});




}
/// @nodoc
class __$AppLoginDtoCopyWithImpl<$Res>
    implements _$AppLoginDtoCopyWith<$Res> {
  __$AppLoginDtoCopyWithImpl(this._self, this._then);

  final _AppLoginDto _self;
  final $Res Function(_AppLoginDto) _then;

/// Create a copy of AppLoginDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phone = null,Object? platform = null,Object? deviceIdentifier = null,Object? deviceName = freezed,}) {
  return _then(_AppLoginDto(
phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as AppLoginDtoPlatform,deviceIdentifier: null == deviceIdentifier ? _self.deviceIdentifier : deviceIdentifier // ignore: cast_nullable_to_non_nullable
as String,deviceName: freezed == deviceName ? _self.deviceName : deviceName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
