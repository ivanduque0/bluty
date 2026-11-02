// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'remote_opening.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RemoteOpeningOutcome {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteOpeningOutcome);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RemoteOpeningOutcome()';
}


}

/// @nodoc
class $RemoteOpeningOutcomeCopyWith<$Res>  {
$RemoteOpeningOutcomeCopyWith(RemoteOpeningOutcome _, $Res Function(RemoteOpeningOutcome) __);
}


/// Adds pattern-matching-related methods to [RemoteOpeningOutcome].
extension RemoteOpeningOutcomePatterns on RemoteOpeningOutcome {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( RemoteOpened value)?  opened,TResult Function( RemoteDenied value)?  denied,TResult Function( RemoteFailed value)?  failed,TResult Function( RemoteUnknown value)?  unknown,required TResult orElse(),}){
final _that = this;
switch (_that) {
case RemoteOpened() when opened != null:
return opened(_that);case RemoteDenied() when denied != null:
return denied(_that);case RemoteFailed() when failed != null:
return failed(_that);case RemoteUnknown() when unknown != null:
return unknown(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( RemoteOpened value)  opened,required TResult Function( RemoteDenied value)  denied,required TResult Function( RemoteFailed value)  failed,required TResult Function( RemoteUnknown value)  unknown,}){
final _that = this;
switch (_that) {
case RemoteOpened():
return opened(_that);case RemoteDenied():
return denied(_that);case RemoteFailed():
return failed(_that);case RemoteUnknown():
return unknown(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( RemoteOpened value)?  opened,TResult? Function( RemoteDenied value)?  denied,TResult? Function( RemoteFailed value)?  failed,TResult? Function( RemoteUnknown value)?  unknown,}){
final _that = this;
switch (_that) {
case RemoteOpened() when opened != null:
return opened(_that);case RemoteDenied() when denied != null:
return denied(_that);case RemoteFailed() when failed != null:
return failed(_that);case RemoteUnknown() when unknown != null:
return unknown(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  opened,TResult Function( RemoteDenialReason reason)?  denied,TResult Function( RemoteFailureReason reason)?  failed,TResult Function()?  unknown,required TResult orElse(),}) {final _that = this;
switch (_that) {
case RemoteOpened() when opened != null:
return opened();case RemoteDenied() when denied != null:
return denied(_that.reason);case RemoteFailed() when failed != null:
return failed(_that.reason);case RemoteUnknown() when unknown != null:
return unknown();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  opened,required TResult Function( RemoteDenialReason reason)  denied,required TResult Function( RemoteFailureReason reason)  failed,required TResult Function()  unknown,}) {final _that = this;
switch (_that) {
case RemoteOpened():
return opened();case RemoteDenied():
return denied(_that.reason);case RemoteFailed():
return failed(_that.reason);case RemoteUnknown():
return unknown();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  opened,TResult? Function( RemoteDenialReason reason)?  denied,TResult? Function( RemoteFailureReason reason)?  failed,TResult? Function()?  unknown,}) {final _that = this;
switch (_that) {
case RemoteOpened() when opened != null:
return opened();case RemoteDenied() when denied != null:
return denied(_that.reason);case RemoteFailed() when failed != null:
return failed(_that.reason);case RemoteUnknown() when unknown != null:
return unknown();case _:
  return null;

}
}

}

/// @nodoc


class RemoteOpened implements RemoteOpeningOutcome {
  const RemoteOpened();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteOpened);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RemoteOpeningOutcome.opened()';
}


}




/// @nodoc


class RemoteDenied implements RemoteOpeningOutcome {
  const RemoteDenied(this.reason);
  

 final  RemoteDenialReason reason;

/// Create a copy of RemoteOpeningOutcome
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RemoteDeniedCopyWith<RemoteDenied> get copyWith => _$RemoteDeniedCopyWithImpl<RemoteDenied>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteDenied&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reason);
}

@override
String toString() {
    return 'RemoteOpeningOutcome.denied(reason: $reason)';
}


}

/// @nodoc
abstract mixin class $RemoteDeniedCopyWith<$Res> implements $RemoteOpeningOutcomeCopyWith<$Res> {
  factory $RemoteDeniedCopyWith(RemoteDenied value, $Res Function(RemoteDenied) _then) = _$RemoteDeniedCopyWithImpl;
@useResult
$Res call({
 RemoteDenialReason reason
});




}
/// @nodoc
class _$RemoteDeniedCopyWithImpl<$Res>
    implements $RemoteDeniedCopyWith<$Res> {
  _$RemoteDeniedCopyWithImpl(this._self, this._then);

  final RemoteDenied _self;
  final $Res Function(RemoteDenied) _then;

/// Create a copy of RemoteOpeningOutcome
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reason = null,}) {
  return _then(RemoteDenied(
null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as RemoteDenialReason,
  ));
}


}

/// @nodoc


class RemoteFailed implements RemoteOpeningOutcome {
  const RemoteFailed(this.reason);
  

 final  RemoteFailureReason reason;

/// Create a copy of RemoteOpeningOutcome
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RemoteFailedCopyWith<RemoteFailed> get copyWith => _$RemoteFailedCopyWithImpl<RemoteFailed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteFailed&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reason);
}

@override
String toString() {
    return 'RemoteOpeningOutcome.failed(reason: $reason)';
}


}

/// @nodoc
abstract mixin class $RemoteFailedCopyWith<$Res> implements $RemoteOpeningOutcomeCopyWith<$Res> {
  factory $RemoteFailedCopyWith(RemoteFailed value, $Res Function(RemoteFailed) _then) = _$RemoteFailedCopyWithImpl;
@useResult
$Res call({
 RemoteFailureReason reason
});




}
/// @nodoc
class _$RemoteFailedCopyWithImpl<$Res>
    implements $RemoteFailedCopyWith<$Res> {
  _$RemoteFailedCopyWithImpl(this._self, this._then);

  final RemoteFailed _self;
  final $Res Function(RemoteFailed) _then;

/// Create a copy of RemoteOpeningOutcome
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reason = null,}) {
  return _then(RemoteFailed(
null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as RemoteFailureReason,
  ));
}


}

/// @nodoc


class RemoteUnknown implements RemoteOpeningOutcome {
  const RemoteUnknown();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteUnknown);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RemoteOpeningOutcome.unknown()';
}


}




/// @nodoc
mixin _$RemoteOpeningCommand {

 String get gateId; String get membershipId; OpenDirection get direction; String get eventId;
/// Create a copy of RemoteOpeningCommand
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RemoteOpeningCommandCopyWith<RemoteOpeningCommand> get copyWith => _$RemoteOpeningCommandCopyWithImpl<RemoteOpeningCommand>(this as RemoteOpeningCommand, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RemoteOpeningCommand;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteOpeningCommand&&(identical(other.gateId, _this.gateId) || other.gateId == _this.gateId)&&(identical(other.membershipId, _this.membershipId) || other.membershipId == _this.membershipId)&&(identical(other.direction, _this.direction) || other.direction == _this.direction)&&(identical(other.eventId, _this.eventId) || other.eventId == _this.eventId));
}


@override
int get hashCode {
  final _this = this as RemoteOpeningCommand;
  return Object.hash(runtimeType,_this.gateId,_this.membershipId,_this.direction,_this.eventId);
}

@override
String toString() {
  final _this = this as RemoteOpeningCommand;
  return 'RemoteOpeningCommand(gateId: ${_this.gateId}, membershipId: ${_this.membershipId}, direction: ${_this.direction}, eventId: ${_this.eventId})';
}


}

/// @nodoc
abstract mixin class $RemoteOpeningCommandCopyWith<$Res>  {
  factory $RemoteOpeningCommandCopyWith(RemoteOpeningCommand value, $Res Function(RemoteOpeningCommand) _then) = _$RemoteOpeningCommandCopyWithImpl;
@useResult
$Res call({
 String gateId, String membershipId, OpenDirection direction, String eventId
});




}
/// @nodoc
class _$RemoteOpeningCommandCopyWithImpl<$Res>
    implements $RemoteOpeningCommandCopyWith<$Res> {
  _$RemoteOpeningCommandCopyWithImpl(this._self, this._then);

  final RemoteOpeningCommand _self;
  final $Res Function(RemoteOpeningCommand) _then;

/// Create a copy of RemoteOpeningCommand
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? gateId = null,Object? membershipId = null,Object? direction = null,Object? eventId = null,}) {
  return _then(RemoteOpeningCommand(
gateId: null == gateId ? _self.gateId : gateId // ignore: cast_nullable_to_non_nullable
as String,membershipId: null == membershipId ? _self.membershipId : membershipId // ignore: cast_nullable_to_non_nullable
as String,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as OpenDirection,eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [RemoteOpeningCommand].
extension RemoteOpeningCommandPatterns on RemoteOpeningCommand {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RemoteOpeningCommand value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RemoteOpeningCommand() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RemoteOpeningCommand value)  $default,){
final _that = this;
switch (_that) {
case _RemoteOpeningCommand():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RemoteOpeningCommand value)?  $default,){
final _that = this;
switch (_that) {
case _RemoteOpeningCommand() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String gateId,  String membershipId,  OpenDirection direction,  String eventId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RemoteOpeningCommand() when $default != null:
return $default(_that.gateId,_that.membershipId,_that.direction,_that.eventId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String gateId,  String membershipId,  OpenDirection direction,  String eventId)  $default,) {final _that = this;
switch (_that) {
case _RemoteOpeningCommand():
return $default(_that.gateId,_that.membershipId,_that.direction,_that.eventId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String gateId,  String membershipId,  OpenDirection direction,  String eventId)?  $default,) {final _that = this;
switch (_that) {
case _RemoteOpeningCommand() when $default != null:
return $default(_that.gateId,_that.membershipId,_that.direction,_that.eventId);case _:
  return null;

}
}

}

/// @nodoc


class _RemoteOpeningCommand implements RemoteOpeningCommand {
  const _RemoteOpeningCommand({required this.gateId, required this.membershipId, required this.direction, required this.eventId});
  

@override final  String gateId;
@override final  String membershipId;
@override final  OpenDirection direction;
@override final  String eventId;

/// Create a copy of RemoteOpeningCommand
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RemoteOpeningCommandCopyWith<_RemoteOpeningCommand> get copyWith => __$RemoteOpeningCommandCopyWithImpl<_RemoteOpeningCommand>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RemoteOpeningCommand&&(identical(other.gateId, gateId) || other.gateId == gateId)&&(identical(other.membershipId, membershipId) || other.membershipId == membershipId)&&(identical(other.direction, direction) || other.direction == direction)&&(identical(other.eventId, eventId) || other.eventId == eventId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,gateId,membershipId,direction,eventId);
}

@override
String toString() {
    return 'RemoteOpeningCommand(gateId: $gateId, membershipId: $membershipId, direction: $direction, eventId: $eventId)';
}


}

/// @nodoc
abstract mixin class _$RemoteOpeningCommandCopyWith<$Res> implements $RemoteOpeningCommandCopyWith<$Res> {
  factory _$RemoteOpeningCommandCopyWith(_RemoteOpeningCommand value, $Res Function(_RemoteOpeningCommand) _then) = __$RemoteOpeningCommandCopyWithImpl;
@override @useResult
$Res call({
 String gateId, String membershipId, OpenDirection direction, String eventId
});




}
/// @nodoc
class __$RemoteOpeningCommandCopyWithImpl<$Res>
    implements _$RemoteOpeningCommandCopyWith<$Res> {
  __$RemoteOpeningCommandCopyWithImpl(this._self, this._then);

  final _RemoteOpeningCommand _self;
  final $Res Function(_RemoteOpeningCommand) _then;

/// Create a copy of RemoteOpeningCommand
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? gateId = null,Object? membershipId = null,Object? direction = null,Object? eventId = null,}) {
  return _then(_RemoteOpeningCommand(
gateId: null == gateId ? _self.gateId : gateId // ignore: cast_nullable_to_non_nullable
as String,membershipId: null == membershipId ? _self.membershipId : membershipId // ignore: cast_nullable_to_non_nullable
as String,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as OpenDirection,eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
