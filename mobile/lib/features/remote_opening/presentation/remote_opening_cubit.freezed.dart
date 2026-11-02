// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'remote_opening_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RemoteOpeningRequest {

 String get gateId; String get gateName;/// The membership it opens with.
 String get membershipId; String get contractName; OpenDirection get direction;
/// Create a copy of RemoteOpeningRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RemoteOpeningRequestCopyWith<RemoteOpeningRequest> get copyWith => _$RemoteOpeningRequestCopyWithImpl<RemoteOpeningRequest>(this as RemoteOpeningRequest, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RemoteOpeningRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteOpeningRequest&&(identical(other.gateId, _this.gateId) || other.gateId == _this.gateId)&&(identical(other.gateName, _this.gateName) || other.gateName == _this.gateName)&&(identical(other.membershipId, _this.membershipId) || other.membershipId == _this.membershipId)&&(identical(other.contractName, _this.contractName) || other.contractName == _this.contractName)&&(identical(other.direction, _this.direction) || other.direction == _this.direction));
}


@override
int get hashCode {
  final _this = this as RemoteOpeningRequest;
  return Object.hash(runtimeType,_this.gateId,_this.gateName,_this.membershipId,_this.contractName,_this.direction);
}

@override
String toString() {
  final _this = this as RemoteOpeningRequest;
  return 'RemoteOpeningRequest(gateId: ${_this.gateId}, gateName: ${_this.gateName}, membershipId: ${_this.membershipId}, contractName: ${_this.contractName}, direction: ${_this.direction})';
}


}

/// @nodoc
abstract mixin class $RemoteOpeningRequestCopyWith<$Res>  {
  factory $RemoteOpeningRequestCopyWith(RemoteOpeningRequest value, $Res Function(RemoteOpeningRequest) _then) = _$RemoteOpeningRequestCopyWithImpl;
@useResult
$Res call({
 String gateId, String gateName, String membershipId, String contractName, OpenDirection direction
});




}
/// @nodoc
class _$RemoteOpeningRequestCopyWithImpl<$Res>
    implements $RemoteOpeningRequestCopyWith<$Res> {
  _$RemoteOpeningRequestCopyWithImpl(this._self, this._then);

  final RemoteOpeningRequest _self;
  final $Res Function(RemoteOpeningRequest) _then;

/// Create a copy of RemoteOpeningRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? gateId = null,Object? gateName = null,Object? membershipId = null,Object? contractName = null,Object? direction = null,}) {
  return _then(RemoteOpeningRequest(
gateId: null == gateId ? _self.gateId : gateId // ignore: cast_nullable_to_non_nullable
as String,gateName: null == gateName ? _self.gateName : gateName // ignore: cast_nullable_to_non_nullable
as String,membershipId: null == membershipId ? _self.membershipId : membershipId // ignore: cast_nullable_to_non_nullable
as String,contractName: null == contractName ? _self.contractName : contractName // ignore: cast_nullable_to_non_nullable
as String,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as OpenDirection,
  ));
}

}


/// Adds pattern-matching-related methods to [RemoteOpeningRequest].
extension RemoteOpeningRequestPatterns on RemoteOpeningRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RemoteOpeningRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RemoteOpeningRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RemoteOpeningRequest value)  $default,){
final _that = this;
switch (_that) {
case _RemoteOpeningRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RemoteOpeningRequest value)?  $default,){
final _that = this;
switch (_that) {
case _RemoteOpeningRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String gateId,  String gateName,  String membershipId,  String contractName,  OpenDirection direction)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RemoteOpeningRequest() when $default != null:
return $default(_that.gateId,_that.gateName,_that.membershipId,_that.contractName,_that.direction);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String gateId,  String gateName,  String membershipId,  String contractName,  OpenDirection direction)  $default,) {final _that = this;
switch (_that) {
case _RemoteOpeningRequest():
return $default(_that.gateId,_that.gateName,_that.membershipId,_that.contractName,_that.direction);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String gateId,  String gateName,  String membershipId,  String contractName,  OpenDirection direction)?  $default,) {final _that = this;
switch (_that) {
case _RemoteOpeningRequest() when $default != null:
return $default(_that.gateId,_that.gateName,_that.membershipId,_that.contractName,_that.direction);case _:
  return null;

}
}

}

/// @nodoc


class _RemoteOpeningRequest implements RemoteOpeningRequest {
  const _RemoteOpeningRequest({required this.gateId, required this.gateName, required this.membershipId, required this.contractName, required this.direction});
  

@override final  String gateId;
@override final  String gateName;
/// The membership it opens with.
@override final  String membershipId;
@override final  String contractName;
@override final  OpenDirection direction;

/// Create a copy of RemoteOpeningRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RemoteOpeningRequestCopyWith<_RemoteOpeningRequest> get copyWith => __$RemoteOpeningRequestCopyWithImpl<_RemoteOpeningRequest>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RemoteOpeningRequest&&(identical(other.gateId, gateId) || other.gateId == gateId)&&(identical(other.gateName, gateName) || other.gateName == gateName)&&(identical(other.membershipId, membershipId) || other.membershipId == membershipId)&&(identical(other.contractName, contractName) || other.contractName == contractName)&&(identical(other.direction, direction) || other.direction == direction));
}


@override
int get hashCode {
    return Object.hash(runtimeType,gateId,gateName,membershipId,contractName,direction);
}

@override
String toString() {
    return 'RemoteOpeningRequest(gateId: $gateId, gateName: $gateName, membershipId: $membershipId, contractName: $contractName, direction: $direction)';
}


}

/// @nodoc
abstract mixin class _$RemoteOpeningRequestCopyWith<$Res> implements $RemoteOpeningRequestCopyWith<$Res> {
  factory _$RemoteOpeningRequestCopyWith(_RemoteOpeningRequest value, $Res Function(_RemoteOpeningRequest) _then) = __$RemoteOpeningRequestCopyWithImpl;
@override @useResult
$Res call({
 String gateId, String gateName, String membershipId, String contractName, OpenDirection direction
});




}
/// @nodoc
class __$RemoteOpeningRequestCopyWithImpl<$Res>
    implements _$RemoteOpeningRequestCopyWith<$Res> {
  __$RemoteOpeningRequestCopyWithImpl(this._self, this._then);

  final _RemoteOpeningRequest _self;
  final $Res Function(_RemoteOpeningRequest) _then;

/// Create a copy of RemoteOpeningRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? gateId = null,Object? gateName = null,Object? membershipId = null,Object? contractName = null,Object? direction = null,}) {
  return _then(_RemoteOpeningRequest(
gateId: null == gateId ? _self.gateId : gateId // ignore: cast_nullable_to_non_nullable
as String,gateName: null == gateName ? _self.gateName : gateName // ignore: cast_nullable_to_non_nullable
as String,membershipId: null == membershipId ? _self.membershipId : membershipId // ignore: cast_nullable_to_non_nullable
as String,contractName: null == contractName ? _self.contractName : contractName // ignore: cast_nullable_to_non_nullable
as String,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as OpenDirection,
  ));
}


}

/// @nodoc
mixin _$RemoteOpeningState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteOpeningState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RemoteOpeningState()';
}


}

/// @nodoc
class $RemoteOpeningStateCopyWith<$Res>  {
$RemoteOpeningStateCopyWith(RemoteOpeningState _, $Res Function(RemoteOpeningState) __);
}


/// Adds pattern-matching-related methods to [RemoteOpeningState].
extension RemoteOpeningStatePatterns on RemoteOpeningState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( RemoteOpeningChecking value)?  checking,TResult Function( RemoteOpeningInProgress value)?  opening,TResult Function( RemoteOpeningOpened value)?  opened,TResult Function( RemoteOpeningDenied value)?  denied,TResult Function( RemoteOpeningUnsuccessful value)?  failed,TResult Function( RemoteOpeningOffline value)?  offline,TResult Function( RemoteOpeningError value)?  error,TResult Function( RemoteOpeningCancelled value)?  cancelled,required TResult orElse(),}){
final _that = this;
switch (_that) {
case RemoteOpeningChecking() when checking != null:
return checking(_that);case RemoteOpeningInProgress() when opening != null:
return opening(_that);case RemoteOpeningOpened() when opened != null:
return opened(_that);case RemoteOpeningDenied() when denied != null:
return denied(_that);case RemoteOpeningUnsuccessful() when failed != null:
return failed(_that);case RemoteOpeningOffline() when offline != null:
return offline(_that);case RemoteOpeningError() when error != null:
return error(_that);case RemoteOpeningCancelled() when cancelled != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( RemoteOpeningChecking value)  checking,required TResult Function( RemoteOpeningInProgress value)  opening,required TResult Function( RemoteOpeningOpened value)  opened,required TResult Function( RemoteOpeningDenied value)  denied,required TResult Function( RemoteOpeningUnsuccessful value)  failed,required TResult Function( RemoteOpeningOffline value)  offline,required TResult Function( RemoteOpeningError value)  error,required TResult Function( RemoteOpeningCancelled value)  cancelled,}){
final _that = this;
switch (_that) {
case RemoteOpeningChecking():
return checking(_that);case RemoteOpeningInProgress():
return opening(_that);case RemoteOpeningOpened():
return opened(_that);case RemoteOpeningDenied():
return denied(_that);case RemoteOpeningUnsuccessful():
return failed(_that);case RemoteOpeningOffline():
return offline(_that);case RemoteOpeningError():
return error(_that);case RemoteOpeningCancelled():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( RemoteOpeningChecking value)?  checking,TResult? Function( RemoteOpeningInProgress value)?  opening,TResult? Function( RemoteOpeningOpened value)?  opened,TResult? Function( RemoteOpeningDenied value)?  denied,TResult? Function( RemoteOpeningUnsuccessful value)?  failed,TResult? Function( RemoteOpeningOffline value)?  offline,TResult? Function( RemoteOpeningError value)?  error,TResult? Function( RemoteOpeningCancelled value)?  cancelled,}){
final _that = this;
switch (_that) {
case RemoteOpeningChecking() when checking != null:
return checking(_that);case RemoteOpeningInProgress() when opening != null:
return opening(_that);case RemoteOpeningOpened() when opened != null:
return opened(_that);case RemoteOpeningDenied() when denied != null:
return denied(_that);case RemoteOpeningUnsuccessful() when failed != null:
return failed(_that);case RemoteOpeningOffline() when offline != null:
return offline(_that);case RemoteOpeningError() when error != null:
return error(_that);case RemoteOpeningCancelled() when cancelled != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  checking,TResult Function()?  opening,TResult Function( DateTime at)?  opened,TResult Function( RemoteDenialReason reason)?  denied,TResult Function( RemoteFailureReason reason)?  failed,TResult Function()?  offline,TResult Function( RemoteOpeningFailure failure)?  error,TResult Function()?  cancelled,required TResult orElse(),}) {final _that = this;
switch (_that) {
case RemoteOpeningChecking() when checking != null:
return checking();case RemoteOpeningInProgress() when opening != null:
return opening();case RemoteOpeningOpened() when opened != null:
return opened(_that.at);case RemoteOpeningDenied() when denied != null:
return denied(_that.reason);case RemoteOpeningUnsuccessful() when failed != null:
return failed(_that.reason);case RemoteOpeningOffline() when offline != null:
return offline();case RemoteOpeningError() when error != null:
return error(_that.failure);case RemoteOpeningCancelled() when cancelled != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  checking,required TResult Function()  opening,required TResult Function( DateTime at)  opened,required TResult Function( RemoteDenialReason reason)  denied,required TResult Function( RemoteFailureReason reason)  failed,required TResult Function()  offline,required TResult Function( RemoteOpeningFailure failure)  error,required TResult Function()  cancelled,}) {final _that = this;
switch (_that) {
case RemoteOpeningChecking():
return checking();case RemoteOpeningInProgress():
return opening();case RemoteOpeningOpened():
return opened(_that.at);case RemoteOpeningDenied():
return denied(_that.reason);case RemoteOpeningUnsuccessful():
return failed(_that.reason);case RemoteOpeningOffline():
return offline();case RemoteOpeningError():
return error(_that.failure);case RemoteOpeningCancelled():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  checking,TResult? Function()?  opening,TResult? Function( DateTime at)?  opened,TResult? Function( RemoteDenialReason reason)?  denied,TResult? Function( RemoteFailureReason reason)?  failed,TResult? Function()?  offline,TResult? Function( RemoteOpeningFailure failure)?  error,TResult? Function()?  cancelled,}) {final _that = this;
switch (_that) {
case RemoteOpeningChecking() when checking != null:
return checking();case RemoteOpeningInProgress() when opening != null:
return opening();case RemoteOpeningOpened() when opened != null:
return opened(_that.at);case RemoteOpeningDenied() when denied != null:
return denied(_that.reason);case RemoteOpeningUnsuccessful() when failed != null:
return failed(_that.reason);case RemoteOpeningOffline() when offline != null:
return offline();case RemoteOpeningError() when error != null:
return error(_that.failure);case RemoteOpeningCancelled() when cancelled != null:
return cancelled();case _:
  return null;

}
}

}

/// @nodoc


class RemoteOpeningChecking implements RemoteOpeningState {
  const RemoteOpeningChecking();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteOpeningChecking);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RemoteOpeningState.checking()';
}


}




/// @nodoc


class RemoteOpeningInProgress implements RemoteOpeningState {
  const RemoteOpeningInProgress();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteOpeningInProgress);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RemoteOpeningState.opening()';
}


}




/// @nodoc


class RemoteOpeningOpened implements RemoteOpeningState {
  const RemoteOpeningOpened({required this.at});
  

 final  DateTime at;

/// Create a copy of RemoteOpeningState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RemoteOpeningOpenedCopyWith<RemoteOpeningOpened> get copyWith => _$RemoteOpeningOpenedCopyWithImpl<RemoteOpeningOpened>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteOpeningOpened&&(identical(other.at, at) || other.at == at));
}


@override
int get hashCode {
    return Object.hash(runtimeType,at);
}

@override
String toString() {
    return 'RemoteOpeningState.opened(at: $at)';
}


}

/// @nodoc
abstract mixin class $RemoteOpeningOpenedCopyWith<$Res> implements $RemoteOpeningStateCopyWith<$Res> {
  factory $RemoteOpeningOpenedCopyWith(RemoteOpeningOpened value, $Res Function(RemoteOpeningOpened) _then) = _$RemoteOpeningOpenedCopyWithImpl;
@useResult
$Res call({
 DateTime at
});




}
/// @nodoc
class _$RemoteOpeningOpenedCopyWithImpl<$Res>
    implements $RemoteOpeningOpenedCopyWith<$Res> {
  _$RemoteOpeningOpenedCopyWithImpl(this._self, this._then);

  final RemoteOpeningOpened _self;
  final $Res Function(RemoteOpeningOpened) _then;

/// Create a copy of RemoteOpeningState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? at = null,}) {
  return _then(RemoteOpeningOpened(
at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc


class RemoteOpeningDenied implements RemoteOpeningState {
  const RemoteOpeningDenied(this.reason);
  

 final  RemoteDenialReason reason;

/// Create a copy of RemoteOpeningState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RemoteOpeningDeniedCopyWith<RemoteOpeningDenied> get copyWith => _$RemoteOpeningDeniedCopyWithImpl<RemoteOpeningDenied>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteOpeningDenied&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reason);
}

@override
String toString() {
    return 'RemoteOpeningState.denied(reason: $reason)';
}


}

/// @nodoc
abstract mixin class $RemoteOpeningDeniedCopyWith<$Res> implements $RemoteOpeningStateCopyWith<$Res> {
  factory $RemoteOpeningDeniedCopyWith(RemoteOpeningDenied value, $Res Function(RemoteOpeningDenied) _then) = _$RemoteOpeningDeniedCopyWithImpl;
@useResult
$Res call({
 RemoteDenialReason reason
});




}
/// @nodoc
class _$RemoteOpeningDeniedCopyWithImpl<$Res>
    implements $RemoteOpeningDeniedCopyWith<$Res> {
  _$RemoteOpeningDeniedCopyWithImpl(this._self, this._then);

  final RemoteOpeningDenied _self;
  final $Res Function(RemoteOpeningDenied) _then;

/// Create a copy of RemoteOpeningState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reason = null,}) {
  return _then(RemoteOpeningDenied(
null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as RemoteDenialReason,
  ));
}


}

/// @nodoc


class RemoteOpeningUnsuccessful implements RemoteOpeningState {
  const RemoteOpeningUnsuccessful(this.reason);
  

 final  RemoteFailureReason reason;

/// Create a copy of RemoteOpeningState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RemoteOpeningUnsuccessfulCopyWith<RemoteOpeningUnsuccessful> get copyWith => _$RemoteOpeningUnsuccessfulCopyWithImpl<RemoteOpeningUnsuccessful>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteOpeningUnsuccessful&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reason);
}

@override
String toString() {
    return 'RemoteOpeningState.failed(reason: $reason)';
}


}

/// @nodoc
abstract mixin class $RemoteOpeningUnsuccessfulCopyWith<$Res> implements $RemoteOpeningStateCopyWith<$Res> {
  factory $RemoteOpeningUnsuccessfulCopyWith(RemoteOpeningUnsuccessful value, $Res Function(RemoteOpeningUnsuccessful) _then) = _$RemoteOpeningUnsuccessfulCopyWithImpl;
@useResult
$Res call({
 RemoteFailureReason reason
});




}
/// @nodoc
class _$RemoteOpeningUnsuccessfulCopyWithImpl<$Res>
    implements $RemoteOpeningUnsuccessfulCopyWith<$Res> {
  _$RemoteOpeningUnsuccessfulCopyWithImpl(this._self, this._then);

  final RemoteOpeningUnsuccessful _self;
  final $Res Function(RemoteOpeningUnsuccessful) _then;

/// Create a copy of RemoteOpeningState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reason = null,}) {
  return _then(RemoteOpeningUnsuccessful(
null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as RemoteFailureReason,
  ));
}


}

/// @nodoc


class RemoteOpeningOffline implements RemoteOpeningState {
  const RemoteOpeningOffline();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteOpeningOffline);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RemoteOpeningState.offline()';
}


}




/// @nodoc


class RemoteOpeningError implements RemoteOpeningState {
  const RemoteOpeningError(this.failure);
  

 final  RemoteOpeningFailure failure;

/// Create a copy of RemoteOpeningState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RemoteOpeningErrorCopyWith<RemoteOpeningError> get copyWith => _$RemoteOpeningErrorCopyWithImpl<RemoteOpeningError>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteOpeningError&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'RemoteOpeningState.error(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $RemoteOpeningErrorCopyWith<$Res> implements $RemoteOpeningStateCopyWith<$Res> {
  factory $RemoteOpeningErrorCopyWith(RemoteOpeningError value, $Res Function(RemoteOpeningError) _then) = _$RemoteOpeningErrorCopyWithImpl;
@useResult
$Res call({
 RemoteOpeningFailure failure
});




}
/// @nodoc
class _$RemoteOpeningErrorCopyWithImpl<$Res>
    implements $RemoteOpeningErrorCopyWith<$Res> {
  _$RemoteOpeningErrorCopyWithImpl(this._self, this._then);

  final RemoteOpeningError _self;
  final $Res Function(RemoteOpeningError) _then;

/// Create a copy of RemoteOpeningState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(RemoteOpeningError(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as RemoteOpeningFailure,
  ));
}


}

/// @nodoc


class RemoteOpeningCancelled implements RemoteOpeningState {
  const RemoteOpeningCancelled();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteOpeningCancelled);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RemoteOpeningState.cancelled()';
}


}




// dart format on
