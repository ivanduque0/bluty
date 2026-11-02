// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'open_gate_response_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OpenGateResponseDto {

/// granted: the controller opened the gate. denied: the access rules refused it. failed: it didn't open.
 OpenGateResponseDtoResult get result;/// Null for `granted`. `denied`: the access rule that refused it (e.g. outside_schedule,.
/// service_restricted, membership_suspended). `failed`: controller_offline (no controller.
/// of the gate online, nothing sent), controller_timeout (no reply in 15 s; the log may.
/// still turn it into granted if the controller reports later), actuator_unreachable or.
/// actuator_rejected (the controller's).
 String? get reason; String get eventId;
/// Create a copy of OpenGateResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OpenGateResponseDtoCopyWith<OpenGateResponseDto> get copyWith => _$OpenGateResponseDtoCopyWithImpl<OpenGateResponseDto>(this as OpenGateResponseDto, _$identity);

  /// Serializes this OpenGateResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OpenGateResponseDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OpenGateResponseDto&&(identical(other.result, _this.result) || other.result == _this.result)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.eventId, _this.eventId) || other.eventId == _this.eventId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OpenGateResponseDto;
  return Object.hash(runtimeType,_this.result,_this.reason,_this.eventId);
}

@override
String toString() {
  final _this = this as OpenGateResponseDto;
  return 'OpenGateResponseDto(result: ${_this.result}, reason: ${_this.reason}, eventId: ${_this.eventId})';
}


}

/// @nodoc
abstract mixin class $OpenGateResponseDtoCopyWith<$Res>  {
  factory $OpenGateResponseDtoCopyWith(OpenGateResponseDto value, $Res Function(OpenGateResponseDto) _then) = _$OpenGateResponseDtoCopyWithImpl;
@useResult
$Res call({
 OpenGateResponseDtoResult result, String? reason, String eventId
});




}
/// @nodoc
class _$OpenGateResponseDtoCopyWithImpl<$Res>
    implements $OpenGateResponseDtoCopyWith<$Res> {
  _$OpenGateResponseDtoCopyWithImpl(this._self, this._then);

  final OpenGateResponseDto _self;
  final $Res Function(OpenGateResponseDto) _then;

/// Create a copy of OpenGateResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? result = null,Object? reason = freezed,Object? eventId = null,}) {
  return _then(OpenGateResponseDto(
result: null == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as OpenGateResponseDtoResult,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [OpenGateResponseDto].
extension OpenGateResponseDtoPatterns on OpenGateResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OpenGateResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OpenGateResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OpenGateResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _OpenGateResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OpenGateResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _OpenGateResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( OpenGateResponseDtoResult result,  String? reason,  String eventId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OpenGateResponseDto() when $default != null:
return $default(_that.result,_that.reason,_that.eventId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( OpenGateResponseDtoResult result,  String? reason,  String eventId)  $default,) {final _that = this;
switch (_that) {
case _OpenGateResponseDto():
return $default(_that.result,_that.reason,_that.eventId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( OpenGateResponseDtoResult result,  String? reason,  String eventId)?  $default,) {final _that = this;
switch (_that) {
case _OpenGateResponseDto() when $default != null:
return $default(_that.result,_that.reason,_that.eventId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OpenGateResponseDto implements OpenGateResponseDto {
  const _OpenGateResponseDto({required this.result, required this.reason, required this.eventId});
  factory _OpenGateResponseDto.fromJson(Map<String, dynamic> json) => _$OpenGateResponseDtoFromJson(json);

/// granted: the controller opened the gate. denied: the access rules refused it. failed: it didn't open.
@override final  OpenGateResponseDtoResult result;
/// Null for `granted`. `denied`: the access rule that refused it (e.g. outside_schedule,.
/// service_restricted, membership_suspended). `failed`: controller_offline (no controller.
/// of the gate online, nothing sent), controller_timeout (no reply in 15 s; the log may.
/// still turn it into granted if the controller reports later), actuator_unreachable or.
/// actuator_rejected (the controller's).
@override final  String? reason;
@override final  String eventId;

/// Create a copy of OpenGateResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OpenGateResponseDtoCopyWith<_OpenGateResponseDto> get copyWith => __$OpenGateResponseDtoCopyWithImpl<_OpenGateResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OpenGateResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OpenGateResponseDto&&(identical(other.result, result) || other.result == result)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.eventId, eventId) || other.eventId == eventId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,result,reason,eventId);
}

@override
String toString() {
    return 'OpenGateResponseDto(result: $result, reason: $reason, eventId: $eventId)';
}


}

/// @nodoc
abstract mixin class _$OpenGateResponseDtoCopyWith<$Res> implements $OpenGateResponseDtoCopyWith<$Res> {
  factory _$OpenGateResponseDtoCopyWith(_OpenGateResponseDto value, $Res Function(_OpenGateResponseDto) _then) = __$OpenGateResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 OpenGateResponseDtoResult result, String? reason, String eventId
});




}
/// @nodoc
class __$OpenGateResponseDtoCopyWithImpl<$Res>
    implements _$OpenGateResponseDtoCopyWith<$Res> {
  __$OpenGateResponseDtoCopyWithImpl(this._self, this._then);

  final _OpenGateResponseDto _self;
  final $Res Function(_OpenGateResponseDto) _then;

/// Create a copy of OpenGateResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? result = null,Object? reason = freezed,Object? eventId = null,}) {
  return _then(_OpenGateResponseDto(
result: null == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as OpenGateResponseDtoResult,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
