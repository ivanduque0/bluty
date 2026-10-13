// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_session_tokens_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AppSessionTokensDto {

/// JWT to send as `Authorization: Bearer <token>`.
 String get accessToken;/// Seconds until the access token expires.
 num get expiresIn;/// Opaque "<id>.<secret>" token for POST /app/auth/refresh. Rotated on every use, which.
/// also extends the session: reusing an old one ends every session of the device.
 String get refreshToken;
/// Create a copy of AppSessionTokensDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppSessionTokensDtoCopyWith<AppSessionTokensDto> get copyWith => _$AppSessionTokensDtoCopyWithImpl<AppSessionTokensDto>(this as AppSessionTokensDto, _$identity);

  /// Serializes this AppSessionTokensDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AppSessionTokensDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppSessionTokensDto&&(identical(other.accessToken, _this.accessToken) || other.accessToken == _this.accessToken)&&(identical(other.expiresIn, _this.expiresIn) || other.expiresIn == _this.expiresIn)&&(identical(other.refreshToken, _this.refreshToken) || other.refreshToken == _this.refreshToken));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AppSessionTokensDto;
  return Object.hash(runtimeType,_this.accessToken,_this.expiresIn,_this.refreshToken);
}

@override
String toString() {
  final _this = this as AppSessionTokensDto;
  return 'AppSessionTokensDto(accessToken: ${_this.accessToken}, expiresIn: ${_this.expiresIn}, refreshToken: ${_this.refreshToken})';
}


}

/// @nodoc
abstract mixin class $AppSessionTokensDtoCopyWith<$Res>  {
  factory $AppSessionTokensDtoCopyWith(AppSessionTokensDto value, $Res Function(AppSessionTokensDto) _then) = _$AppSessionTokensDtoCopyWithImpl;
@useResult
$Res call({
 String accessToken, num expiresIn, String refreshToken
});




}
/// @nodoc
class _$AppSessionTokensDtoCopyWithImpl<$Res>
    implements $AppSessionTokensDtoCopyWith<$Res> {
  _$AppSessionTokensDtoCopyWithImpl(this._self, this._then);

  final AppSessionTokensDto _self;
  final $Res Function(AppSessionTokensDto) _then;

/// Create a copy of AppSessionTokensDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? accessToken = null,Object? expiresIn = null,Object? refreshToken = null,}) {
  return _then(AppSessionTokensDto(
accessToken: null == accessToken ? _self.accessToken : accessToken // ignore: cast_nullable_to_non_nullable
as String,expiresIn: null == expiresIn ? _self.expiresIn : expiresIn // ignore: cast_nullable_to_non_nullable
as num,refreshToken: null == refreshToken ? _self.refreshToken : refreshToken // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AppSessionTokensDto].
extension AppSessionTokensDtoPatterns on AppSessionTokensDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppSessionTokensDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppSessionTokensDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppSessionTokensDto value)  $default,){
final _that = this;
switch (_that) {
case _AppSessionTokensDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppSessionTokensDto value)?  $default,){
final _that = this;
switch (_that) {
case _AppSessionTokensDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String accessToken,  num expiresIn,  String refreshToken)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppSessionTokensDto() when $default != null:
return $default(_that.accessToken,_that.expiresIn,_that.refreshToken);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String accessToken,  num expiresIn,  String refreshToken)  $default,) {final _that = this;
switch (_that) {
case _AppSessionTokensDto():
return $default(_that.accessToken,_that.expiresIn,_that.refreshToken);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String accessToken,  num expiresIn,  String refreshToken)?  $default,) {final _that = this;
switch (_that) {
case _AppSessionTokensDto() when $default != null:
return $default(_that.accessToken,_that.expiresIn,_that.refreshToken);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppSessionTokensDto implements AppSessionTokensDto {
  const _AppSessionTokensDto({required this.accessToken, required this.expiresIn, required this.refreshToken});
  factory _AppSessionTokensDto.fromJson(Map<String, dynamic> json) => _$AppSessionTokensDtoFromJson(json);

/// JWT to send as `Authorization: Bearer <token>`.
@override final  String accessToken;
/// Seconds until the access token expires.
@override final  num expiresIn;
/// Opaque "<id>.<secret>" token for POST /app/auth/refresh. Rotated on every use, which.
/// also extends the session: reusing an old one ends every session of the device.
@override final  String refreshToken;

/// Create a copy of AppSessionTokensDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppSessionTokensDtoCopyWith<_AppSessionTokensDto> get copyWith => __$AppSessionTokensDtoCopyWithImpl<_AppSessionTokensDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppSessionTokensDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppSessionTokensDto&&(identical(other.accessToken, accessToken) || other.accessToken == accessToken)&&(identical(other.expiresIn, expiresIn) || other.expiresIn == expiresIn)&&(identical(other.refreshToken, refreshToken) || other.refreshToken == refreshToken));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,accessToken,expiresIn,refreshToken);
}

@override
String toString() {
    return 'AppSessionTokensDto(accessToken: $accessToken, expiresIn: $expiresIn, refreshToken: $refreshToken)';
}


}

/// @nodoc
abstract mixin class _$AppSessionTokensDtoCopyWith<$Res> implements $AppSessionTokensDtoCopyWith<$Res> {
  factory _$AppSessionTokensDtoCopyWith(_AppSessionTokensDto value, $Res Function(_AppSessionTokensDto) _then) = __$AppSessionTokensDtoCopyWithImpl;
@override @useResult
$Res call({
 String accessToken, num expiresIn, String refreshToken
});




}
/// @nodoc
class __$AppSessionTokensDtoCopyWithImpl<$Res>
    implements _$AppSessionTokensDtoCopyWith<$Res> {
  __$AppSessionTokensDtoCopyWithImpl(this._self, this._then);

  final _AppSessionTokensDto _self;
  final $Res Function(_AppSessionTokensDto) _then;

/// Create a copy of AppSessionTokensDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? accessToken = null,Object? expiresIn = null,Object? refreshToken = null,}) {
  return _then(_AppSessionTokensDto(
accessToken: null == accessToken ? _self.accessToken : accessToken // ignore: cast_nullable_to_non_nullable
as String,expiresIn: null == expiresIn ? _self.expiresIn : expiresIn // ignore: cast_nullable_to_non_nullable
as num,refreshToken: null == refreshToken ? _self.refreshToken : refreshToken // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
