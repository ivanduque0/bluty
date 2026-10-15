// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'access_event_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AccessEventDto {

 AccessEventDtoChannel get channel;/// Entering or leaving, as chosen in the app. Null for events recorded before it was sent.
 AccessEventDtoDirection? get direction; AccessEventDtoResult get result; String get id; String get gateId; String get membershipId; String? get reason;/// When it happened (phone clock).
 DateTime get occurredAt;/// When the backend got the first report.
 DateTime get receivedAt; bool get reportedByApp; bool get reportedByDevice;/// False while only the controller reported it: names were filled in by the backend.
 bool get snapshotFromApp; EventSnapshotDto get snapshot;
/// Create a copy of AccessEventDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AccessEventDtoCopyWith<AccessEventDto> get copyWith => _$AccessEventDtoCopyWithImpl<AccessEventDto>(this as AccessEventDto, _$identity);

  /// Serializes this AccessEventDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AccessEventDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AccessEventDto&&(identical(other.channel, _this.channel) || other.channel == _this.channel)&&(identical(other.direction, _this.direction) || other.direction == _this.direction)&&(identical(other.result, _this.result) || other.result == _this.result)&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.gateId, _this.gateId) || other.gateId == _this.gateId)&&(identical(other.membershipId, _this.membershipId) || other.membershipId == _this.membershipId)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.occurredAt, _this.occurredAt) || other.occurredAt == _this.occurredAt)&&(identical(other.receivedAt, _this.receivedAt) || other.receivedAt == _this.receivedAt)&&(identical(other.reportedByApp, _this.reportedByApp) || other.reportedByApp == _this.reportedByApp)&&(identical(other.reportedByDevice, _this.reportedByDevice) || other.reportedByDevice == _this.reportedByDevice)&&(identical(other.snapshotFromApp, _this.snapshotFromApp) || other.snapshotFromApp == _this.snapshotFromApp)&&(identical(other.snapshot, _this.snapshot) || other.snapshot == _this.snapshot));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AccessEventDto;
  return Object.hash(runtimeType,_this.channel,_this.direction,_this.result,_this.id,_this.gateId,_this.membershipId,_this.reason,_this.occurredAt,_this.receivedAt,_this.reportedByApp,_this.reportedByDevice,_this.snapshotFromApp,_this.snapshot);
}

@override
String toString() {
  final _this = this as AccessEventDto;
  return 'AccessEventDto(channel: ${_this.channel}, direction: ${_this.direction}, result: ${_this.result}, id: ${_this.id}, gateId: ${_this.gateId}, membershipId: ${_this.membershipId}, reason: ${_this.reason}, occurredAt: ${_this.occurredAt}, receivedAt: ${_this.receivedAt}, reportedByApp: ${_this.reportedByApp}, reportedByDevice: ${_this.reportedByDevice}, snapshotFromApp: ${_this.snapshotFromApp}, snapshot: ${_this.snapshot})';
}


}

/// @nodoc
abstract mixin class $AccessEventDtoCopyWith<$Res>  {
  factory $AccessEventDtoCopyWith(AccessEventDto value, $Res Function(AccessEventDto) _then) = _$AccessEventDtoCopyWithImpl;
@useResult
$Res call({
 AccessEventDtoChannel channel, AccessEventDtoDirection? direction, AccessEventDtoResult result, String id, String gateId, String membershipId, String? reason, DateTime occurredAt, DateTime receivedAt, bool reportedByApp, bool reportedByDevice, bool snapshotFromApp, EventSnapshotDto snapshot
});


$EventSnapshotDtoCopyWith<$Res> get snapshot;

}
/// @nodoc
class _$AccessEventDtoCopyWithImpl<$Res>
    implements $AccessEventDtoCopyWith<$Res> {
  _$AccessEventDtoCopyWithImpl(this._self, this._then);

  final AccessEventDto _self;
  final $Res Function(AccessEventDto) _then;

/// Create a copy of AccessEventDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? channel = null,Object? direction = freezed,Object? result = null,Object? id = null,Object? gateId = null,Object? membershipId = null,Object? reason = freezed,Object? occurredAt = null,Object? receivedAt = null,Object? reportedByApp = null,Object? reportedByDevice = null,Object? snapshotFromApp = null,Object? snapshot = null,}) {
  return _then(AccessEventDto(
channel: null == channel ? _self.channel : channel // ignore: cast_nullable_to_non_nullable
as AccessEventDtoChannel,direction: freezed == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as AccessEventDtoDirection?,result: null == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as AccessEventDtoResult,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,gateId: null == gateId ? _self.gateId : gateId // ignore: cast_nullable_to_non_nullable
as String,membershipId: null == membershipId ? _self.membershipId : membershipId // ignore: cast_nullable_to_non_nullable
as String,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,occurredAt: null == occurredAt ? _self.occurredAt : occurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,receivedAt: null == receivedAt ? _self.receivedAt : receivedAt // ignore: cast_nullable_to_non_nullable
as DateTime,reportedByApp: null == reportedByApp ? _self.reportedByApp : reportedByApp // ignore: cast_nullable_to_non_nullable
as bool,reportedByDevice: null == reportedByDevice ? _self.reportedByDevice : reportedByDevice // ignore: cast_nullable_to_non_nullable
as bool,snapshotFromApp: null == snapshotFromApp ? _self.snapshotFromApp : snapshotFromApp // ignore: cast_nullable_to_non_nullable
as bool,snapshot: null == snapshot ? _self.snapshot : snapshot // ignore: cast_nullable_to_non_nullable
as EventSnapshotDto,
  ));
}
/// Create a copy of AccessEventDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EventSnapshotDtoCopyWith<$Res> get snapshot {
  
  return $EventSnapshotDtoCopyWith<$Res>(_self.snapshot, (value) {
    return _then(_self.copyWith(snapshot: value));
  });
}
}


/// Adds pattern-matching-related methods to [AccessEventDto].
extension AccessEventDtoPatterns on AccessEventDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AccessEventDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AccessEventDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AccessEventDto value)  $default,){
final _that = this;
switch (_that) {
case _AccessEventDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AccessEventDto value)?  $default,){
final _that = this;
switch (_that) {
case _AccessEventDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AccessEventDtoChannel channel,  AccessEventDtoDirection? direction,  AccessEventDtoResult result,  String id,  String gateId,  String membershipId,  String? reason,  DateTime occurredAt,  DateTime receivedAt,  bool reportedByApp,  bool reportedByDevice,  bool snapshotFromApp,  EventSnapshotDto snapshot)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AccessEventDto() when $default != null:
return $default(_that.channel,_that.direction,_that.result,_that.id,_that.gateId,_that.membershipId,_that.reason,_that.occurredAt,_that.receivedAt,_that.reportedByApp,_that.reportedByDevice,_that.snapshotFromApp,_that.snapshot);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AccessEventDtoChannel channel,  AccessEventDtoDirection? direction,  AccessEventDtoResult result,  String id,  String gateId,  String membershipId,  String? reason,  DateTime occurredAt,  DateTime receivedAt,  bool reportedByApp,  bool reportedByDevice,  bool snapshotFromApp,  EventSnapshotDto snapshot)  $default,) {final _that = this;
switch (_that) {
case _AccessEventDto():
return $default(_that.channel,_that.direction,_that.result,_that.id,_that.gateId,_that.membershipId,_that.reason,_that.occurredAt,_that.receivedAt,_that.reportedByApp,_that.reportedByDevice,_that.snapshotFromApp,_that.snapshot);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AccessEventDtoChannel channel,  AccessEventDtoDirection? direction,  AccessEventDtoResult result,  String id,  String gateId,  String membershipId,  String? reason,  DateTime occurredAt,  DateTime receivedAt,  bool reportedByApp,  bool reportedByDevice,  bool snapshotFromApp,  EventSnapshotDto snapshot)?  $default,) {final _that = this;
switch (_that) {
case _AccessEventDto() when $default != null:
return $default(_that.channel,_that.direction,_that.result,_that.id,_that.gateId,_that.membershipId,_that.reason,_that.occurredAt,_that.receivedAt,_that.reportedByApp,_that.reportedByDevice,_that.snapshotFromApp,_that.snapshot);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AccessEventDto implements AccessEventDto {
  const _AccessEventDto({required this.channel, required this.direction, required this.result, required this.id, required this.gateId, required this.membershipId, required this.reason, required this.occurredAt, required this.receivedAt, required this.reportedByApp, required this.reportedByDevice, required this.snapshotFromApp, required this.snapshot});
  factory _AccessEventDto.fromJson(Map<String, dynamic> json) => _$AccessEventDtoFromJson(json);

@override final  AccessEventDtoChannel channel;
/// Entering or leaving, as chosen in the app. Null for events recorded before it was sent.
@override final  AccessEventDtoDirection? direction;
@override final  AccessEventDtoResult result;
@override final  String id;
@override final  String gateId;
@override final  String membershipId;
@override final  String? reason;
/// When it happened (phone clock).
@override final  DateTime occurredAt;
/// When the backend got the first report.
@override final  DateTime receivedAt;
@override final  bool reportedByApp;
@override final  bool reportedByDevice;
/// False while only the controller reported it: names were filled in by the backend.
@override final  bool snapshotFromApp;
@override final  EventSnapshotDto snapshot;

/// Create a copy of AccessEventDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AccessEventDtoCopyWith<_AccessEventDto> get copyWith => __$AccessEventDtoCopyWithImpl<_AccessEventDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AccessEventDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AccessEventDto&&(identical(other.channel, channel) || other.channel == channel)&&(identical(other.direction, direction) || other.direction == direction)&&(identical(other.result, result) || other.result == result)&&(identical(other.id, id) || other.id == id)&&(identical(other.gateId, gateId) || other.gateId == gateId)&&(identical(other.membershipId, membershipId) || other.membershipId == membershipId)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.occurredAt, occurredAt) || other.occurredAt == occurredAt)&&(identical(other.receivedAt, receivedAt) || other.receivedAt == receivedAt)&&(identical(other.reportedByApp, reportedByApp) || other.reportedByApp == reportedByApp)&&(identical(other.reportedByDevice, reportedByDevice) || other.reportedByDevice == reportedByDevice)&&(identical(other.snapshotFromApp, snapshotFromApp) || other.snapshotFromApp == snapshotFromApp)&&(identical(other.snapshot, snapshot) || other.snapshot == snapshot));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,channel,direction,result,id,gateId,membershipId,reason,occurredAt,receivedAt,reportedByApp,reportedByDevice,snapshotFromApp,snapshot);
}

@override
String toString() {
    return 'AccessEventDto(channel: $channel, direction: $direction, result: $result, id: $id, gateId: $gateId, membershipId: $membershipId, reason: $reason, occurredAt: $occurredAt, receivedAt: $receivedAt, reportedByApp: $reportedByApp, reportedByDevice: $reportedByDevice, snapshotFromApp: $snapshotFromApp, snapshot: $snapshot)';
}


}

/// @nodoc
abstract mixin class _$AccessEventDtoCopyWith<$Res> implements $AccessEventDtoCopyWith<$Res> {
  factory _$AccessEventDtoCopyWith(_AccessEventDto value, $Res Function(_AccessEventDto) _then) = __$AccessEventDtoCopyWithImpl;
@override @useResult
$Res call({
 AccessEventDtoChannel channel, AccessEventDtoDirection? direction, AccessEventDtoResult result, String id, String gateId, String membershipId, String? reason, DateTime occurredAt, DateTime receivedAt, bool reportedByApp, bool reportedByDevice, bool snapshotFromApp, EventSnapshotDto snapshot
});


@override $EventSnapshotDtoCopyWith<$Res> get snapshot;

}
/// @nodoc
class __$AccessEventDtoCopyWithImpl<$Res>
    implements _$AccessEventDtoCopyWith<$Res> {
  __$AccessEventDtoCopyWithImpl(this._self, this._then);

  final _AccessEventDto _self;
  final $Res Function(_AccessEventDto) _then;

/// Create a copy of AccessEventDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? channel = null,Object? direction = freezed,Object? result = null,Object? id = null,Object? gateId = null,Object? membershipId = null,Object? reason = freezed,Object? occurredAt = null,Object? receivedAt = null,Object? reportedByApp = null,Object? reportedByDevice = null,Object? snapshotFromApp = null,Object? snapshot = null,}) {
  return _then(_AccessEventDto(
channel: null == channel ? _self.channel : channel // ignore: cast_nullable_to_non_nullable
as AccessEventDtoChannel,direction: freezed == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as AccessEventDtoDirection?,result: null == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as AccessEventDtoResult,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,gateId: null == gateId ? _self.gateId : gateId // ignore: cast_nullable_to_non_nullable
as String,membershipId: null == membershipId ? _self.membershipId : membershipId // ignore: cast_nullable_to_non_nullable
as String,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,occurredAt: null == occurredAt ? _self.occurredAt : occurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,receivedAt: null == receivedAt ? _self.receivedAt : receivedAt // ignore: cast_nullable_to_non_nullable
as DateTime,reportedByApp: null == reportedByApp ? _self.reportedByApp : reportedByApp // ignore: cast_nullable_to_non_nullable
as bool,reportedByDevice: null == reportedByDevice ? _self.reportedByDevice : reportedByDevice // ignore: cast_nullable_to_non_nullable
as bool,snapshotFromApp: null == snapshotFromApp ? _self.snapshotFromApp : snapshotFromApp // ignore: cast_nullable_to_non_nullable
as bool,snapshot: null == snapshot ? _self.snapshot : snapshot // ignore: cast_nullable_to_non_nullable
as EventSnapshotDto,
  ));
}

/// Create a copy of AccessEventDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EventSnapshotDtoCopyWith<$Res> get snapshot {
  
  return $EventSnapshotDtoCopyWith<$Res>(_self.snapshot, (value) {
    return _then(_self.copyWith(snapshot: value));
  });
}
}

// dart format on
