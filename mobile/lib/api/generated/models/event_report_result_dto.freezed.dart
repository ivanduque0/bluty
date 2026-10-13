// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event_report_result_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EventReportResultDto {

/// stored or duplicate: done. rejected: will never be accepted. Remove all three from the queue.
 EventReportResultDtoStatus get status; String get eventId; EventReportResultDtoReason? get reason;
/// Create a copy of EventReportResultDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventReportResultDtoCopyWith<EventReportResultDto> get copyWith => _$EventReportResultDtoCopyWithImpl<EventReportResultDto>(this as EventReportResultDto, _$identity);

  /// Serializes this EventReportResultDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as EventReportResultDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventReportResultDto&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.eventId, _this.eventId) || other.eventId == _this.eventId)&&(identical(other.reason, _this.reason) || other.reason == _this.reason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as EventReportResultDto;
  return Object.hash(runtimeType,_this.status,_this.eventId,_this.reason);
}

@override
String toString() {
  final _this = this as EventReportResultDto;
  return 'EventReportResultDto(status: ${_this.status}, eventId: ${_this.eventId}, reason: ${_this.reason})';
}


}

/// @nodoc
abstract mixin class $EventReportResultDtoCopyWith<$Res>  {
  factory $EventReportResultDtoCopyWith(EventReportResultDto value, $Res Function(EventReportResultDto) _then) = _$EventReportResultDtoCopyWithImpl;
@useResult
$Res call({
 EventReportResultDtoStatus status, String eventId, EventReportResultDtoReason? reason
});




}
/// @nodoc
class _$EventReportResultDtoCopyWithImpl<$Res>
    implements $EventReportResultDtoCopyWith<$Res> {
  _$EventReportResultDtoCopyWithImpl(this._self, this._then);

  final EventReportResultDto _self;
  final $Res Function(EventReportResultDto) _then;

/// Create a copy of EventReportResultDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? eventId = null,Object? reason = freezed,}) {
  return _then(EventReportResultDto(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as EventReportResultDtoStatus,eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as EventReportResultDtoReason?,
  ));
}

}


/// Adds pattern-matching-related methods to [EventReportResultDto].
extension EventReportResultDtoPatterns on EventReportResultDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EventReportResultDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EventReportResultDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EventReportResultDto value)  $default,){
final _that = this;
switch (_that) {
case _EventReportResultDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EventReportResultDto value)?  $default,){
final _that = this;
switch (_that) {
case _EventReportResultDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( EventReportResultDtoStatus status,  String eventId,  EventReportResultDtoReason? reason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EventReportResultDto() when $default != null:
return $default(_that.status,_that.eventId,_that.reason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( EventReportResultDtoStatus status,  String eventId,  EventReportResultDtoReason? reason)  $default,) {final _that = this;
switch (_that) {
case _EventReportResultDto():
return $default(_that.status,_that.eventId,_that.reason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( EventReportResultDtoStatus status,  String eventId,  EventReportResultDtoReason? reason)?  $default,) {final _that = this;
switch (_that) {
case _EventReportResultDto() when $default != null:
return $default(_that.status,_that.eventId,_that.reason);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EventReportResultDto implements EventReportResultDto {
  const _EventReportResultDto({required this.status, required this.eventId, this.reason});
  factory _EventReportResultDto.fromJson(Map<String, dynamic> json) => _$EventReportResultDtoFromJson(json);

/// stored or duplicate: done. rejected: will never be accepted. Remove all three from the queue.
@override final  EventReportResultDtoStatus status;
@override final  String eventId;
@override final  EventReportResultDtoReason? reason;

/// Create a copy of EventReportResultDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventReportResultDtoCopyWith<_EventReportResultDto> get copyWith => __$EventReportResultDtoCopyWithImpl<_EventReportResultDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EventReportResultDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventReportResultDto&&(identical(other.status, status) || other.status == status)&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.reason, reason) || other.reason == reason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,status,eventId,reason);
}

@override
String toString() {
    return 'EventReportResultDto(status: $status, eventId: $eventId, reason: $reason)';
}


}

/// @nodoc
abstract mixin class _$EventReportResultDtoCopyWith<$Res> implements $EventReportResultDtoCopyWith<$Res> {
  factory _$EventReportResultDtoCopyWith(_EventReportResultDto value, $Res Function(_EventReportResultDto) _then) = __$EventReportResultDtoCopyWithImpl;
@override @useResult
$Res call({
 EventReportResultDtoStatus status, String eventId, EventReportResultDtoReason? reason
});




}
/// @nodoc
class __$EventReportResultDtoCopyWithImpl<$Res>
    implements _$EventReportResultDtoCopyWith<$Res> {
  __$EventReportResultDtoCopyWithImpl(this._self, this._then);

  final _EventReportResultDto _self;
  final $Res Function(_EventReportResultDto) _then;

/// Create a copy of EventReportResultDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? eventId = null,Object? reason = freezed,}) {
  return _then(_EventReportResultDto(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as EventReportResultDtoStatus,eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as EventReportResultDtoReason?,
  ));
}


}

// dart format on
