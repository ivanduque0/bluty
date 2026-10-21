// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'opening_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OpeningRequest implements DiagnosticableTreeMixin {

 String get controllerId;/// The device seen, to connect to.
 String get deviceId; String? get controllerName; String get contractName; String get gateId; String get gateName;/// The membership it opens with.
 String get membershipId; OpenDirection get direction;/// A locked gate touched, to see why: never opens it.
 bool get explainOnly;
/// Create a copy of OpeningRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OpeningRequestCopyWith<OpeningRequest> get copyWith => _$OpeningRequestCopyWithImpl<OpeningRequest>(this as OpeningRequest, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  final _this = this as OpeningRequest;
  properties
    ..add(DiagnosticsProperty('type', 'OpeningRequest'))
    ..add(DiagnosticsProperty('controllerId', _this.controllerId))..add(DiagnosticsProperty('deviceId', _this.deviceId))..add(DiagnosticsProperty('controllerName', _this.controllerName))..add(DiagnosticsProperty('contractName', _this.contractName))..add(DiagnosticsProperty('gateId', _this.gateId))..add(DiagnosticsProperty('gateName', _this.gateName))..add(DiagnosticsProperty('membershipId', _this.membershipId))..add(DiagnosticsProperty('direction', _this.direction))..add(DiagnosticsProperty('explainOnly', _this.explainOnly));
}

@override
bool operator ==(Object other) {
  final _this = this as OpeningRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OpeningRequest&&(identical(other.controllerId, _this.controllerId) || other.controllerId == _this.controllerId)&&(identical(other.deviceId, _this.deviceId) || other.deviceId == _this.deviceId)&&(identical(other.controllerName, _this.controllerName) || other.controllerName == _this.controllerName)&&(identical(other.contractName, _this.contractName) || other.contractName == _this.contractName)&&(identical(other.gateId, _this.gateId) || other.gateId == _this.gateId)&&(identical(other.gateName, _this.gateName) || other.gateName == _this.gateName)&&(identical(other.membershipId, _this.membershipId) || other.membershipId == _this.membershipId)&&(identical(other.direction, _this.direction) || other.direction == _this.direction)&&(identical(other.explainOnly, _this.explainOnly) || other.explainOnly == _this.explainOnly));
}


@override
int get hashCode {
  final _this = this as OpeningRequest;
  return Object.hash(runtimeType,_this.controllerId,_this.deviceId,_this.controllerName,_this.contractName,_this.gateId,_this.gateName,_this.membershipId,_this.direction,_this.explainOnly);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  final _this = this as OpeningRequest;
  return 'OpeningRequest(controllerId: ${_this.controllerId}, deviceId: ${_this.deviceId}, controllerName: ${_this.controllerName}, contractName: ${_this.contractName}, gateId: ${_this.gateId}, gateName: ${_this.gateName}, membershipId: ${_this.membershipId}, direction: ${_this.direction}, explainOnly: ${_this.explainOnly})';
}


}

/// @nodoc
abstract mixin class $OpeningRequestCopyWith<$Res>  {
  factory $OpeningRequestCopyWith(OpeningRequest value, $Res Function(OpeningRequest) _then) = _$OpeningRequestCopyWithImpl;
@useResult
$Res call({
 String controllerId, String deviceId, String? controllerName, String contractName, String gateId, String gateName, String membershipId, OpenDirection direction, bool explainOnly
});




}
/// @nodoc
class _$OpeningRequestCopyWithImpl<$Res>
    implements $OpeningRequestCopyWith<$Res> {
  _$OpeningRequestCopyWithImpl(this._self, this._then);

  final OpeningRequest _self;
  final $Res Function(OpeningRequest) _then;

/// Create a copy of OpeningRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? controllerId = null,Object? deviceId = null,Object? controllerName = freezed,Object? contractName = null,Object? gateId = null,Object? gateName = null,Object? membershipId = null,Object? direction = null,Object? explainOnly = null,}) {
  return _then(OpeningRequest(
controllerId: null == controllerId ? _self.controllerId : controllerId // ignore: cast_nullable_to_non_nullable
as String,deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,controllerName: freezed == controllerName ? _self.controllerName : controllerName // ignore: cast_nullable_to_non_nullable
as String?,contractName: null == contractName ? _self.contractName : contractName // ignore: cast_nullable_to_non_nullable
as String,gateId: null == gateId ? _self.gateId : gateId // ignore: cast_nullable_to_non_nullable
as String,gateName: null == gateName ? _self.gateName : gateName // ignore: cast_nullable_to_non_nullable
as String,membershipId: null == membershipId ? _self.membershipId : membershipId // ignore: cast_nullable_to_non_nullable
as String,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as OpenDirection,explainOnly: null == explainOnly ? _self.explainOnly : explainOnly // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [OpeningRequest].
extension OpeningRequestPatterns on OpeningRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OpeningRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OpeningRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OpeningRequest value)  $default,){
final _that = this;
switch (_that) {
case _OpeningRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OpeningRequest value)?  $default,){
final _that = this;
switch (_that) {
case _OpeningRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String controllerId,  String deviceId,  String? controllerName,  String contractName,  String gateId,  String gateName,  String membershipId,  OpenDirection direction,  bool explainOnly)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OpeningRequest() when $default != null:
return $default(_that.controllerId,_that.deviceId,_that.controllerName,_that.contractName,_that.gateId,_that.gateName,_that.membershipId,_that.direction,_that.explainOnly);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String controllerId,  String deviceId,  String? controllerName,  String contractName,  String gateId,  String gateName,  String membershipId,  OpenDirection direction,  bool explainOnly)  $default,) {final _that = this;
switch (_that) {
case _OpeningRequest():
return $default(_that.controllerId,_that.deviceId,_that.controllerName,_that.contractName,_that.gateId,_that.gateName,_that.membershipId,_that.direction,_that.explainOnly);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String controllerId,  String deviceId,  String? controllerName,  String contractName,  String gateId,  String gateName,  String membershipId,  OpenDirection direction,  bool explainOnly)?  $default,) {final _that = this;
switch (_that) {
case _OpeningRequest() when $default != null:
return $default(_that.controllerId,_that.deviceId,_that.controllerName,_that.contractName,_that.gateId,_that.gateName,_that.membershipId,_that.direction,_that.explainOnly);case _:
  return null;

}
}

}

/// @nodoc


class _OpeningRequest with DiagnosticableTreeMixin implements OpeningRequest {
  const _OpeningRequest({required this.controllerId, required this.deviceId, required this.controllerName, required this.contractName, required this.gateId, required this.gateName, required this.membershipId, required this.direction, this.explainOnly = false});
  

@override final  String controllerId;
/// The device seen, to connect to.
@override final  String deviceId;
@override final  String? controllerName;
@override final  String contractName;
@override final  String gateId;
@override final  String gateName;
/// The membership it opens with.
@override final  String membershipId;
@override final  OpenDirection direction;
/// A locked gate touched, to see why: never opens it.
@override@JsonKey() final  bool explainOnly;

/// Create a copy of OpeningRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OpeningRequestCopyWith<_OpeningRequest> get copyWith => __$OpeningRequestCopyWithImpl<_OpeningRequest>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'OpeningRequest'))
    ..add(DiagnosticsProperty('controllerId', controllerId))..add(DiagnosticsProperty('deviceId', deviceId))..add(DiagnosticsProperty('controllerName', controllerName))..add(DiagnosticsProperty('contractName', contractName))..add(DiagnosticsProperty('gateId', gateId))..add(DiagnosticsProperty('gateName', gateName))..add(DiagnosticsProperty('membershipId', membershipId))..add(DiagnosticsProperty('direction', direction))..add(DiagnosticsProperty('explainOnly', explainOnly));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OpeningRequest&&(identical(other.controllerId, controllerId) || other.controllerId == controllerId)&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId)&&(identical(other.controllerName, controllerName) || other.controllerName == controllerName)&&(identical(other.contractName, contractName) || other.contractName == contractName)&&(identical(other.gateId, gateId) || other.gateId == gateId)&&(identical(other.gateName, gateName) || other.gateName == gateName)&&(identical(other.membershipId, membershipId) || other.membershipId == membershipId)&&(identical(other.direction, direction) || other.direction == direction)&&(identical(other.explainOnly, explainOnly) || other.explainOnly == explainOnly));
}


@override
int get hashCode {
    return Object.hash(runtimeType,controllerId,deviceId,controllerName,contractName,gateId,gateName,membershipId,direction,explainOnly);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'OpeningRequest(controllerId: $controllerId, deviceId: $deviceId, controllerName: $controllerName, contractName: $contractName, gateId: $gateId, gateName: $gateName, membershipId: $membershipId, direction: $direction, explainOnly: $explainOnly)';
}


}

/// @nodoc
abstract mixin class _$OpeningRequestCopyWith<$Res> implements $OpeningRequestCopyWith<$Res> {
  factory _$OpeningRequestCopyWith(_OpeningRequest value, $Res Function(_OpeningRequest) _then) = __$OpeningRequestCopyWithImpl;
@override @useResult
$Res call({
 String controllerId, String deviceId, String? controllerName, String contractName, String gateId, String gateName, String membershipId, OpenDirection direction, bool explainOnly
});




}
/// @nodoc
class __$OpeningRequestCopyWithImpl<$Res>
    implements _$OpeningRequestCopyWith<$Res> {
  __$OpeningRequestCopyWithImpl(this._self, this._then);

  final _OpeningRequest _self;
  final $Res Function(_OpeningRequest) _then;

/// Create a copy of OpeningRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? controllerId = null,Object? deviceId = null,Object? controllerName = freezed,Object? contractName = null,Object? gateId = null,Object? gateName = null,Object? membershipId = null,Object? direction = null,Object? explainOnly = null,}) {
  return _then(_OpeningRequest(
controllerId: null == controllerId ? _self.controllerId : controllerId // ignore: cast_nullable_to_non_nullable
as String,deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,controllerName: freezed == controllerName ? _self.controllerName : controllerName // ignore: cast_nullable_to_non_nullable
as String?,contractName: null == contractName ? _self.contractName : contractName // ignore: cast_nullable_to_non_nullable
as String,gateId: null == gateId ? _self.gateId : gateId // ignore: cast_nullable_to_non_nullable
as String,gateName: null == gateName ? _self.gateName : gateName // ignore: cast_nullable_to_non_nullable
as String,membershipId: null == membershipId ? _self.membershipId : membershipId // ignore: cast_nullable_to_non_nullable
as String,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as OpenDirection,explainOnly: null == explainOnly ? _self.explainOnly : explainOnly // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$OpeningState implements DiagnosticableTreeMixin {




@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'OpeningState'))
    ;
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OpeningState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'OpeningState()';
}


}

/// @nodoc
class $OpeningStateCopyWith<$Res>  {
$OpeningStateCopyWith(OpeningState _, $Res Function(OpeningState) __);
}


/// Adds pattern-matching-related methods to [OpeningState].
extension OpeningStatePatterns on OpeningState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( OpeningChecking value)?  checking,TResult Function( OpeningInProgress value)?  connecting,TResult Function( OpeningOpened value)?  opened,TResult Function( OpeningUnsuccessful value)?  failed,TResult Function( OpeningDenied value)?  denied,TResult Function( OpeningCancelled value)?  cancelled,required TResult orElse(),}){
final _that = this;
switch (_that) {
case OpeningChecking() when checking != null:
return checking(_that);case OpeningInProgress() when connecting != null:
return connecting(_that);case OpeningOpened() when opened != null:
return opened(_that);case OpeningUnsuccessful() when failed != null:
return failed(_that);case OpeningDenied() when denied != null:
return denied(_that);case OpeningCancelled() when cancelled != null:
return cancelled(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( OpeningChecking value)  checking,required TResult Function( OpeningInProgress value)  connecting,required TResult Function( OpeningOpened value)  opened,required TResult Function( OpeningUnsuccessful value)  failed,required TResult Function( OpeningDenied value)  denied,required TResult Function( OpeningCancelled value)  cancelled,}){
final _that = this;
switch (_that) {
case OpeningChecking():
return checking(_that);case OpeningInProgress():
return connecting(_that);case OpeningOpened():
return opened(_that);case OpeningUnsuccessful():
return failed(_that);case OpeningDenied():
return denied(_that);case OpeningCancelled():
return cancelled(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( OpeningChecking value)?  checking,TResult? Function( OpeningInProgress value)?  connecting,TResult? Function( OpeningOpened value)?  opened,TResult? Function( OpeningUnsuccessful value)?  failed,TResult? Function( OpeningDenied value)?  denied,TResult? Function( OpeningCancelled value)?  cancelled,}){
final _that = this;
switch (_that) {
case OpeningChecking() when checking != null:
return checking(_that);case OpeningInProgress() when connecting != null:
return connecting(_that);case OpeningOpened() when opened != null:
return opened(_that);case OpeningUnsuccessful() when failed != null:
return failed(_that);case OpeningDenied() when denied != null:
return denied(_that);case OpeningCancelled() when cancelled != null:
return cancelled(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  checking,TResult Function( OpeningStep step)?  connecting,TResult Function( DateTime at)?  opened,TResult Function( OpeningFailure failure)?  failed,TResult Function( AccessDenied decision,  OpeningMembership? membership)?  denied,TResult Function()?  cancelled,required TResult orElse(),}) {final _that = this;
switch (_that) {
case OpeningChecking() when checking != null:
return checking();case OpeningInProgress() when connecting != null:
return connecting(_that.step);case OpeningOpened() when opened != null:
return opened(_that.at);case OpeningUnsuccessful() when failed != null:
return failed(_that.failure);case OpeningDenied() when denied != null:
return denied(_that.decision,_that.membership);case OpeningCancelled() when cancelled != null:
return cancelled();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  checking,required TResult Function( OpeningStep step)  connecting,required TResult Function( DateTime at)  opened,required TResult Function( OpeningFailure failure)  failed,required TResult Function( AccessDenied decision,  OpeningMembership? membership)  denied,required TResult Function()  cancelled,}) {final _that = this;
switch (_that) {
case OpeningChecking():
return checking();case OpeningInProgress():
return connecting(_that.step);case OpeningOpened():
return opened(_that.at);case OpeningUnsuccessful():
return failed(_that.failure);case OpeningDenied():
return denied(_that.decision,_that.membership);case OpeningCancelled():
return cancelled();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  checking,TResult? Function( OpeningStep step)?  connecting,TResult? Function( DateTime at)?  opened,TResult? Function( OpeningFailure failure)?  failed,TResult? Function( AccessDenied decision,  OpeningMembership? membership)?  denied,TResult? Function()?  cancelled,}) {final _that = this;
switch (_that) {
case OpeningChecking() when checking != null:
return checking();case OpeningInProgress() when connecting != null:
return connecting(_that.step);case OpeningOpened() when opened != null:
return opened(_that.at);case OpeningUnsuccessful() when failed != null:
return failed(_that.failure);case OpeningDenied() when denied != null:
return denied(_that.decision,_that.membership);case OpeningCancelled() when cancelled != null:
return cancelled();case _:
  return null;

}
}

}

/// @nodoc


class OpeningChecking with DiagnosticableTreeMixin implements OpeningState {
  const OpeningChecking();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'OpeningState.checking'))
    ;
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OpeningChecking);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'OpeningState.checking()';
}


}




/// @nodoc


class OpeningInProgress with DiagnosticableTreeMixin implements OpeningState {
  const OpeningInProgress(this.step);
  

 final  OpeningStep step;

/// Create a copy of OpeningState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OpeningInProgressCopyWith<OpeningInProgress> get copyWith => _$OpeningInProgressCopyWithImpl<OpeningInProgress>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'OpeningState.connecting'))
    ..add(DiagnosticsProperty('step', step));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OpeningInProgress&&(identical(other.step, step) || other.step == step));
}


@override
int get hashCode {
    return Object.hash(runtimeType,step);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'OpeningState.connecting(step: $step)';
}


}

/// @nodoc
abstract mixin class $OpeningInProgressCopyWith<$Res> implements $OpeningStateCopyWith<$Res> {
  factory $OpeningInProgressCopyWith(OpeningInProgress value, $Res Function(OpeningInProgress) _then) = _$OpeningInProgressCopyWithImpl;
@useResult
$Res call({
 OpeningStep step
});




}
/// @nodoc
class _$OpeningInProgressCopyWithImpl<$Res>
    implements $OpeningInProgressCopyWith<$Res> {
  _$OpeningInProgressCopyWithImpl(this._self, this._then);

  final OpeningInProgress _self;
  final $Res Function(OpeningInProgress) _then;

/// Create a copy of OpeningState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? step = null,}) {
  return _then(OpeningInProgress(
null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as OpeningStep,
  ));
}


}

/// @nodoc


class OpeningOpened with DiagnosticableTreeMixin implements OpeningState {
  const OpeningOpened({required this.at});
  

 final  DateTime at;

/// Create a copy of OpeningState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OpeningOpenedCopyWith<OpeningOpened> get copyWith => _$OpeningOpenedCopyWithImpl<OpeningOpened>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'OpeningState.opened'))
    ..add(DiagnosticsProperty('at', at));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OpeningOpened&&(identical(other.at, at) || other.at == at));
}


@override
int get hashCode {
    return Object.hash(runtimeType,at);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'OpeningState.opened(at: $at)';
}


}

/// @nodoc
abstract mixin class $OpeningOpenedCopyWith<$Res> implements $OpeningStateCopyWith<$Res> {
  factory $OpeningOpenedCopyWith(OpeningOpened value, $Res Function(OpeningOpened) _then) = _$OpeningOpenedCopyWithImpl;
@useResult
$Res call({
 DateTime at
});




}
/// @nodoc
class _$OpeningOpenedCopyWithImpl<$Res>
    implements $OpeningOpenedCopyWith<$Res> {
  _$OpeningOpenedCopyWithImpl(this._self, this._then);

  final OpeningOpened _self;
  final $Res Function(OpeningOpened) _then;

/// Create a copy of OpeningState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? at = null,}) {
  return _then(OpeningOpened(
at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc


class OpeningUnsuccessful with DiagnosticableTreeMixin implements OpeningState {
  const OpeningUnsuccessful(this.failure);
  

 final  OpeningFailure failure;

/// Create a copy of OpeningState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OpeningUnsuccessfulCopyWith<OpeningUnsuccessful> get copyWith => _$OpeningUnsuccessfulCopyWithImpl<OpeningUnsuccessful>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'OpeningState.failed'))
    ..add(DiagnosticsProperty('failure', failure));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OpeningUnsuccessful&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'OpeningState.failed(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $OpeningUnsuccessfulCopyWith<$Res> implements $OpeningStateCopyWith<$Res> {
  factory $OpeningUnsuccessfulCopyWith(OpeningUnsuccessful value, $Res Function(OpeningUnsuccessful) _then) = _$OpeningUnsuccessfulCopyWithImpl;
@useResult
$Res call({
 OpeningFailure failure
});




}
/// @nodoc
class _$OpeningUnsuccessfulCopyWithImpl<$Res>
    implements $OpeningUnsuccessfulCopyWith<$Res> {
  _$OpeningUnsuccessfulCopyWithImpl(this._self, this._then);

  final OpeningUnsuccessful _self;
  final $Res Function(OpeningUnsuccessful) _then;

/// Create a copy of OpeningState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(OpeningUnsuccessful(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as OpeningFailure,
  ));
}


}

/// @nodoc


class OpeningDenied with DiagnosticableTreeMixin implements OpeningState {
  const OpeningDenied(this.decision, this.membership);
  

 final  AccessDenied decision;
 final  OpeningMembership? membership;

/// Create a copy of OpeningState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OpeningDeniedCopyWith<OpeningDenied> get copyWith => _$OpeningDeniedCopyWithImpl<OpeningDenied>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'OpeningState.denied'))
    ..add(DiagnosticsProperty('decision', decision))..add(DiagnosticsProperty('membership', membership));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OpeningDenied&&const DeepCollectionEquality().equals(other.decision, decision)&&(identical(other.membership, membership) || other.membership == membership));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(decision),membership);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'OpeningState.denied(decision: $decision, membership: $membership)';
}


}

/// @nodoc
abstract mixin class $OpeningDeniedCopyWith<$Res> implements $OpeningStateCopyWith<$Res> {
  factory $OpeningDeniedCopyWith(OpeningDenied value, $Res Function(OpeningDenied) _then) = _$OpeningDeniedCopyWithImpl;
@useResult
$Res call({
 AccessDenied decision, OpeningMembership? membership
});


$OpeningMembershipCopyWith<$Res>? get membership;

}
/// @nodoc
class _$OpeningDeniedCopyWithImpl<$Res>
    implements $OpeningDeniedCopyWith<$Res> {
  _$OpeningDeniedCopyWithImpl(this._self, this._then);

  final OpeningDenied _self;
  final $Res Function(OpeningDenied) _then;

/// Create a copy of OpeningState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? decision = freezed,Object? membership = freezed,}) {
  return _then(OpeningDenied(
freezed == decision ? _self.decision : decision // ignore: cast_nullable_to_non_nullable
as AccessDenied,freezed == membership ? _self.membership : membership // ignore: cast_nullable_to_non_nullable
as OpeningMembership?,
  ));
}

/// Create a copy of OpeningState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OpeningMembershipCopyWith<$Res>? get membership {
    if (_self.membership == null) {
    return null;
  }

  return $OpeningMembershipCopyWith<$Res>(_self.membership!, (value) {
    return _then(_self.copyWith(membership: value));
  });
}
}

/// @nodoc


class OpeningCancelled with DiagnosticableTreeMixin implements OpeningState {
  const OpeningCancelled();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'OpeningState.cancelled'))
    ;
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OpeningCancelled);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'OpeningState.cancelled()';
}


}




// dart format on
