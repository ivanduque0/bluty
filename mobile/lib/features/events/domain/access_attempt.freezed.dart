// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'access_attempt.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AccessAttempt {

/// The command's `eventId` when one was sent, so the controller's own
/// report of it is the same event.
 String get eventId; String get gateId; String get membershipId; OpenDirection get direction; AttemptResult get result; AttemptReason? get reason; DateTime get occurredAt; String get gateName; String get unitLabel; String get contractName;
/// Create a copy of AccessAttempt
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AccessAttemptCopyWith<AccessAttempt> get copyWith => _$AccessAttemptCopyWithImpl<AccessAttempt>(this as AccessAttempt, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AccessAttempt;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AccessAttempt&&(identical(other.eventId, _this.eventId) || other.eventId == _this.eventId)&&(identical(other.gateId, _this.gateId) || other.gateId == _this.gateId)&&(identical(other.membershipId, _this.membershipId) || other.membershipId == _this.membershipId)&&(identical(other.direction, _this.direction) || other.direction == _this.direction)&&(identical(other.result, _this.result) || other.result == _this.result)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.occurredAt, _this.occurredAt) || other.occurredAt == _this.occurredAt)&&(identical(other.gateName, _this.gateName) || other.gateName == _this.gateName)&&(identical(other.unitLabel, _this.unitLabel) || other.unitLabel == _this.unitLabel)&&(identical(other.contractName, _this.contractName) || other.contractName == _this.contractName));
}


@override
int get hashCode {
  final _this = this as AccessAttempt;
  return Object.hash(runtimeType,_this.eventId,_this.gateId,_this.membershipId,_this.direction,_this.result,_this.reason,_this.occurredAt,_this.gateName,_this.unitLabel,_this.contractName);
}

@override
String toString() {
  final _this = this as AccessAttempt;
  return 'AccessAttempt(eventId: ${_this.eventId}, gateId: ${_this.gateId}, membershipId: ${_this.membershipId}, direction: ${_this.direction}, result: ${_this.result}, reason: ${_this.reason}, occurredAt: ${_this.occurredAt}, gateName: ${_this.gateName}, unitLabel: ${_this.unitLabel}, contractName: ${_this.contractName})';
}


}

/// @nodoc
abstract mixin class $AccessAttemptCopyWith<$Res>  {
  factory $AccessAttemptCopyWith(AccessAttempt value, $Res Function(AccessAttempt) _then) = _$AccessAttemptCopyWithImpl;
@useResult
$Res call({
 String eventId, String gateId, String membershipId, OpenDirection direction, AttemptResult result, AttemptReason? reason, DateTime occurredAt, String gateName, String unitLabel, String contractName
});




}
/// @nodoc
class _$AccessAttemptCopyWithImpl<$Res>
    implements $AccessAttemptCopyWith<$Res> {
  _$AccessAttemptCopyWithImpl(this._self, this._then);

  final AccessAttempt _self;
  final $Res Function(AccessAttempt) _then;

/// Create a copy of AccessAttempt
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? eventId = null,Object? gateId = null,Object? membershipId = null,Object? direction = null,Object? result = null,Object? reason = freezed,Object? occurredAt = null,Object? gateName = null,Object? unitLabel = null,Object? contractName = null,}) {
  return _then(AccessAttempt(
eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,gateId: null == gateId ? _self.gateId : gateId // ignore: cast_nullable_to_non_nullable
as String,membershipId: null == membershipId ? _self.membershipId : membershipId // ignore: cast_nullable_to_non_nullable
as String,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as OpenDirection,result: null == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as AttemptResult,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as AttemptReason?,occurredAt: null == occurredAt ? _self.occurredAt : occurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,gateName: null == gateName ? _self.gateName : gateName // ignore: cast_nullable_to_non_nullable
as String,unitLabel: null == unitLabel ? _self.unitLabel : unitLabel // ignore: cast_nullable_to_non_nullable
as String,contractName: null == contractName ? _self.contractName : contractName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AccessAttempt].
extension AccessAttemptPatterns on AccessAttempt {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AccessAttempt value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AccessAttempt() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AccessAttempt value)  $default,){
final _that = this;
switch (_that) {
case _AccessAttempt():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AccessAttempt value)?  $default,){
final _that = this;
switch (_that) {
case _AccessAttempt() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String eventId,  String gateId,  String membershipId,  OpenDirection direction,  AttemptResult result,  AttemptReason? reason,  DateTime occurredAt,  String gateName,  String unitLabel,  String contractName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AccessAttempt() when $default != null:
return $default(_that.eventId,_that.gateId,_that.membershipId,_that.direction,_that.result,_that.reason,_that.occurredAt,_that.gateName,_that.unitLabel,_that.contractName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String eventId,  String gateId,  String membershipId,  OpenDirection direction,  AttemptResult result,  AttemptReason? reason,  DateTime occurredAt,  String gateName,  String unitLabel,  String contractName)  $default,) {final _that = this;
switch (_that) {
case _AccessAttempt():
return $default(_that.eventId,_that.gateId,_that.membershipId,_that.direction,_that.result,_that.reason,_that.occurredAt,_that.gateName,_that.unitLabel,_that.contractName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String eventId,  String gateId,  String membershipId,  OpenDirection direction,  AttemptResult result,  AttemptReason? reason,  DateTime occurredAt,  String gateName,  String unitLabel,  String contractName)?  $default,) {final _that = this;
switch (_that) {
case _AccessAttempt() when $default != null:
return $default(_that.eventId,_that.gateId,_that.membershipId,_that.direction,_that.result,_that.reason,_that.occurredAt,_that.gateName,_that.unitLabel,_that.contractName);case _:
  return null;

}
}

}

/// @nodoc


class _AccessAttempt implements AccessAttempt {
  const _AccessAttempt({required this.eventId, required this.gateId, required this.membershipId, required this.direction, required this.result, required this.reason, required this.occurredAt, required this.gateName, required this.unitLabel, required this.contractName}): assert((result == AttemptResult.granted) == (reason == null), 'a reason, unless granted');
  

/// The command's `eventId` when one was sent, so the controller's own
/// report of it is the same event.
@override final  String eventId;
@override final  String gateId;
@override final  String membershipId;
@override final  OpenDirection direction;
@override final  AttemptResult result;
@override final  AttemptReason? reason;
@override final  DateTime occurredAt;
@override final  String gateName;
@override final  String unitLabel;
@override final  String contractName;

/// Create a copy of AccessAttempt
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AccessAttemptCopyWith<_AccessAttempt> get copyWith => __$AccessAttemptCopyWithImpl<_AccessAttempt>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AccessAttempt&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.gateId, gateId) || other.gateId == gateId)&&(identical(other.membershipId, membershipId) || other.membershipId == membershipId)&&(identical(other.direction, direction) || other.direction == direction)&&(identical(other.result, result) || other.result == result)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.occurredAt, occurredAt) || other.occurredAt == occurredAt)&&(identical(other.gateName, gateName) || other.gateName == gateName)&&(identical(other.unitLabel, unitLabel) || other.unitLabel == unitLabel)&&(identical(other.contractName, contractName) || other.contractName == contractName));
}


@override
int get hashCode {
    return Object.hash(runtimeType,eventId,gateId,membershipId,direction,result,reason,occurredAt,gateName,unitLabel,contractName);
}

@override
String toString() {
    return 'AccessAttempt(eventId: $eventId, gateId: $gateId, membershipId: $membershipId, direction: $direction, result: $result, reason: $reason, occurredAt: $occurredAt, gateName: $gateName, unitLabel: $unitLabel, contractName: $contractName)';
}


}

/// @nodoc
abstract mixin class _$AccessAttemptCopyWith<$Res> implements $AccessAttemptCopyWith<$Res> {
  factory _$AccessAttemptCopyWith(_AccessAttempt value, $Res Function(_AccessAttempt) _then) = __$AccessAttemptCopyWithImpl;
@override @useResult
$Res call({
 String eventId, String gateId, String membershipId, OpenDirection direction, AttemptResult result, AttemptReason? reason, DateTime occurredAt, String gateName, String unitLabel, String contractName
});




}
/// @nodoc
class __$AccessAttemptCopyWithImpl<$Res>
    implements _$AccessAttemptCopyWith<$Res> {
  __$AccessAttemptCopyWithImpl(this._self, this._then);

  final _AccessAttempt _self;
  final $Res Function(_AccessAttempt) _then;

/// Create a copy of AccessAttempt
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? eventId = null,Object? gateId = null,Object? membershipId = null,Object? direction = null,Object? result = null,Object? reason = freezed,Object? occurredAt = null,Object? gateName = null,Object? unitLabel = null,Object? contractName = null,}) {
  return _then(_AccessAttempt(
eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,gateId: null == gateId ? _self.gateId : gateId // ignore: cast_nullable_to_non_nullable
as String,membershipId: null == membershipId ? _self.membershipId : membershipId // ignore: cast_nullable_to_non_nullable
as String,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as OpenDirection,result: null == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as AttemptResult,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as AttemptReason?,occurredAt: null == occurredAt ? _self.occurredAt : occurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,gateName: null == gateName ? _self.gateName : gateName // ignore: cast_nullable_to_non_nullable
as String,unitLabel: null == unitLabel ? _self.unitLabel : unitLabel // ignore: cast_nullable_to_non_nullable
as String,contractName: null == contractName ? _self.contractName : contractName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
