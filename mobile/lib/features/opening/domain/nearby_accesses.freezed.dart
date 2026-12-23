// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'nearby_accesses.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$KnownController {

 String get id; String get contractId;/// As the CMS shows it ("Lobby principal"); null if synced before the
/// app knew names.
 String? get name; String get bleName; List<String> get gateIds;
/// Create a copy of KnownController
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$KnownControllerCopyWith<KnownController> get copyWith => _$KnownControllerCopyWithImpl<KnownController>(this as KnownController, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as KnownController;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is KnownController&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.contractId, _this.contractId) || other.contractId == _this.contractId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.bleName, _this.bleName) || other.bleName == _this.bleName)&&const DeepCollectionEquality().equals(other.gateIds, _this.gateIds));
}


@override
int get hashCode {
  final _this = this as KnownController;
  return Object.hash(runtimeType,_this.id,_this.contractId,_this.name,_this.bleName,const DeepCollectionEquality().hash(_this.gateIds));
}

@override
String toString() {
  final _this = this as KnownController;
  return 'KnownController(id: ${_this.id}, contractId: ${_this.contractId}, name: ${_this.name}, bleName: ${_this.bleName}, gateIds: ${_this.gateIds})';
}


}

/// @nodoc
abstract mixin class $KnownControllerCopyWith<$Res>  {
  factory $KnownControllerCopyWith(KnownController value, $Res Function(KnownController) _then) = _$KnownControllerCopyWithImpl;
@useResult
$Res call({
 String id, String contractId, String? name, String bleName, List<String> gateIds
});




}
/// @nodoc
class _$KnownControllerCopyWithImpl<$Res>
    implements $KnownControllerCopyWith<$Res> {
  _$KnownControllerCopyWithImpl(this._self, this._then);

  final KnownController _self;
  final $Res Function(KnownController) _then;

/// Create a copy of KnownController
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? contractId = null,Object? name = freezed,Object? bleName = null,Object? gateIds = null,}) {
  return _then(KnownController(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,contractId: null == contractId ? _self.contractId : contractId // ignore: cast_nullable_to_non_nullable
as String,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,bleName: null == bleName ? _self.bleName : bleName // ignore: cast_nullable_to_non_nullable
as String,gateIds: null == gateIds ? _self.gateIds : gateIds // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [KnownController].
extension KnownControllerPatterns on KnownController {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _KnownController value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _KnownController() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _KnownController value)  $default,){
final _that = this;
switch (_that) {
case _KnownController():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _KnownController value)?  $default,){
final _that = this;
switch (_that) {
case _KnownController() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String contractId,  String? name,  String bleName,  List<String> gateIds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _KnownController() when $default != null:
return $default(_that.id,_that.contractId,_that.name,_that.bleName,_that.gateIds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String contractId,  String? name,  String bleName,  List<String> gateIds)  $default,) {final _that = this;
switch (_that) {
case _KnownController():
return $default(_that.id,_that.contractId,_that.name,_that.bleName,_that.gateIds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String contractId,  String? name,  String bleName,  List<String> gateIds)?  $default,) {final _that = this;
switch (_that) {
case _KnownController() when $default != null:
return $default(_that.id,_that.contractId,_that.name,_that.bleName,_that.gateIds);case _:
  return null;

}
}

}

/// @nodoc


class _KnownController implements KnownController {
  const _KnownController({required this.id, required this.contractId, required this.name, required this.bleName, required  List<String> gateIds}): _gateIds = gateIds;
  

@override final  String id;
@override final  String contractId;
/// As the CMS shows it ("Lobby principal"); null if synced before the
/// app knew names.
@override final  String? name;
@override final  String bleName;
 final  List<String> _gateIds;
@override List<String> get gateIds {
  if (_gateIds is EqualUnmodifiableListView) return _gateIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_gateIds);
}


/// Create a copy of KnownController
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$KnownControllerCopyWith<_KnownController> get copyWith => __$KnownControllerCopyWithImpl<_KnownController>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _KnownController&&(identical(other.id, id) || other.id == id)&&(identical(other.contractId, contractId) || other.contractId == contractId)&&(identical(other.name, name) || other.name == name)&&(identical(other.bleName, bleName) || other.bleName == bleName)&&const DeepCollectionEquality().equals(other.gateIds, _gateIds));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,contractId,name,bleName,const DeepCollectionEquality().hash(_gateIds));
}

@override
String toString() {
    return 'KnownController(id: $id, contractId: $contractId, name: $name, bleName: $bleName, gateIds: $gateIds)';
}


}

/// @nodoc
abstract mixin class _$KnownControllerCopyWith<$Res> implements $KnownControllerCopyWith<$Res> {
  factory _$KnownControllerCopyWith(_KnownController value, $Res Function(_KnownController) _then) = __$KnownControllerCopyWithImpl;
@override @useResult
$Res call({
 String id, String contractId, String? name, String bleName, List<String> gateIds
});




}
/// @nodoc
class __$KnownControllerCopyWithImpl<$Res>
    implements _$KnownControllerCopyWith<$Res> {
  __$KnownControllerCopyWithImpl(this._self, this._then);

  final _KnownController _self;
  final $Res Function(_KnownController) _then;

/// Create a copy of KnownController
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? contractId = null,Object? name = freezed,Object? bleName = null,Object? gateIds = null,}) {
  return _then(_KnownController(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,contractId: null == contractId ? _self.contractId : contractId // ignore: cast_nullable_to_non_nullable
as String,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,bleName: null == bleName ? _self.bleName : bleName // ignore: cast_nullable_to_non_nullable
as String,gateIds: null == gateIds ? _self._gateIds : gateIds // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

/// @nodoc
mixin _$NearbyGate {

 String get gateId; String get name;/// The membership it opens with (or the one that says why it can't).
 String get membershipId; AccessDecision get decision; GateType get type;
/// Create a copy of NearbyGate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NearbyGateCopyWith<NearbyGate> get copyWith => _$NearbyGateCopyWithImpl<NearbyGate>(this as NearbyGate, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NearbyGate;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NearbyGate&&(identical(other.gateId, _this.gateId) || other.gateId == _this.gateId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.membershipId, _this.membershipId) || other.membershipId == _this.membershipId)&&(identical(other.decision, _this.decision) || other.decision == _this.decision)&&(identical(other.type, _this.type) || other.type == _this.type));
}


@override
int get hashCode {
  final _this = this as NearbyGate;
  return Object.hash(runtimeType,_this.gateId,_this.name,_this.membershipId,_this.decision,_this.type);
}

@override
String toString() {
  final _this = this as NearbyGate;
  return 'NearbyGate(gateId: ${_this.gateId}, name: ${_this.name}, membershipId: ${_this.membershipId}, decision: ${_this.decision}, type: ${_this.type})';
}


}

/// @nodoc
abstract mixin class $NearbyGateCopyWith<$Res>  {
  factory $NearbyGateCopyWith(NearbyGate value, $Res Function(NearbyGate) _then) = _$NearbyGateCopyWithImpl;
@useResult
$Res call({
 String gateId, String name, String membershipId, AccessDecision decision, GateType type
});


$AccessDecisionCopyWith<$Res> get decision;

}
/// @nodoc
class _$NearbyGateCopyWithImpl<$Res>
    implements $NearbyGateCopyWith<$Res> {
  _$NearbyGateCopyWithImpl(this._self, this._then);

  final NearbyGate _self;
  final $Res Function(NearbyGate) _then;

/// Create a copy of NearbyGate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? gateId = null,Object? name = null,Object? membershipId = null,Object? decision = null,Object? type = null,}) {
  return _then(NearbyGate(
gateId: null == gateId ? _self.gateId : gateId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,membershipId: null == membershipId ? _self.membershipId : membershipId // ignore: cast_nullable_to_non_nullable
as String,decision: null == decision ? _self.decision : decision // ignore: cast_nullable_to_non_nullable
as AccessDecision,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as GateType,
  ));
}
/// Create a copy of NearbyGate
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AccessDecisionCopyWith<$Res> get decision {
  
  return $AccessDecisionCopyWith<$Res>(_self.decision, (value) {
    return _then(_self.copyWith(decision: value));
  });
}
}


/// Adds pattern-matching-related methods to [NearbyGate].
extension NearbyGatePatterns on NearbyGate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NearbyGate value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NearbyGate() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NearbyGate value)  $default,){
final _that = this;
switch (_that) {
case _NearbyGate():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NearbyGate value)?  $default,){
final _that = this;
switch (_that) {
case _NearbyGate() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String gateId,  String name,  String membershipId,  AccessDecision decision,  GateType type)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NearbyGate() when $default != null:
return $default(_that.gateId,_that.name,_that.membershipId,_that.decision,_that.type);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String gateId,  String name,  String membershipId,  AccessDecision decision,  GateType type)  $default,) {final _that = this;
switch (_that) {
case _NearbyGate():
return $default(_that.gateId,_that.name,_that.membershipId,_that.decision,_that.type);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String gateId,  String name,  String membershipId,  AccessDecision decision,  GateType type)?  $default,) {final _that = this;
switch (_that) {
case _NearbyGate() when $default != null:
return $default(_that.gateId,_that.name,_that.membershipId,_that.decision,_that.type);case _:
  return null;

}
}

}

/// @nodoc


class _NearbyGate implements NearbyGate {
  const _NearbyGate({required this.gateId, required this.name, required this.membershipId, required this.decision, this.type = GateType.unknown});
  

@override final  String gateId;
@override final  String name;
/// The membership it opens with (or the one that says why it can't).
@override final  String membershipId;
@override final  AccessDecision decision;
@override@JsonKey() final  GateType type;

/// Create a copy of NearbyGate
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NearbyGateCopyWith<_NearbyGate> get copyWith => __$NearbyGateCopyWithImpl<_NearbyGate>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NearbyGate&&(identical(other.gateId, gateId) || other.gateId == gateId)&&(identical(other.name, name) || other.name == name)&&(identical(other.membershipId, membershipId) || other.membershipId == membershipId)&&(identical(other.decision, decision) || other.decision == decision)&&(identical(other.type, type) || other.type == type));
}


@override
int get hashCode {
    return Object.hash(runtimeType,gateId,name,membershipId,decision,type);
}

@override
String toString() {
    return 'NearbyGate(gateId: $gateId, name: $name, membershipId: $membershipId, decision: $decision, type: $type)';
}


}

/// @nodoc
abstract mixin class _$NearbyGateCopyWith<$Res> implements $NearbyGateCopyWith<$Res> {
  factory _$NearbyGateCopyWith(_NearbyGate value, $Res Function(_NearbyGate) _then) = __$NearbyGateCopyWithImpl;
@override @useResult
$Res call({
 String gateId, String name, String membershipId, AccessDecision decision, GateType type
});


@override $AccessDecisionCopyWith<$Res> get decision;

}
/// @nodoc
class __$NearbyGateCopyWithImpl<$Res>
    implements _$NearbyGateCopyWith<$Res> {
  __$NearbyGateCopyWithImpl(this._self, this._then);

  final _NearbyGate _self;
  final $Res Function(_NearbyGate) _then;

/// Create a copy of NearbyGate
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? gateId = null,Object? name = null,Object? membershipId = null,Object? decision = null,Object? type = null,}) {
  return _then(_NearbyGate(
gateId: null == gateId ? _self.gateId : gateId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,membershipId: null == membershipId ? _self.membershipId : membershipId // ignore: cast_nullable_to_non_nullable
as String,decision: null == decision ? _self.decision : decision // ignore: cast_nullable_to_non_nullable
as AccessDecision,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as GateType,
  ));
}

/// Create a copy of NearbyGate
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AccessDecisionCopyWith<$Res> get decision {
  
  return $AccessDecisionCopyWith<$Res>(_self.decision, (value) {
    return _then(_self.copyWith(decision: value));
  });
}
}

/// @nodoc
mixin _$NearbyController {

 String get controllerId;/// The device seen, to connect to.
 String get deviceId; String? get name; String get contractName; Signal? get signal; List<NearbyGate> get gates;
/// Create a copy of NearbyController
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NearbyControllerCopyWith<NearbyController> get copyWith => _$NearbyControllerCopyWithImpl<NearbyController>(this as NearbyController, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NearbyController;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NearbyController&&(identical(other.controllerId, _this.controllerId) || other.controllerId == _this.controllerId)&&(identical(other.deviceId, _this.deviceId) || other.deviceId == _this.deviceId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.contractName, _this.contractName) || other.contractName == _this.contractName)&&(identical(other.signal, _this.signal) || other.signal == _this.signal)&&const DeepCollectionEquality().equals(other.gates, _this.gates));
}


@override
int get hashCode {
  final _this = this as NearbyController;
  return Object.hash(runtimeType,_this.controllerId,_this.deviceId,_this.name,_this.contractName,_this.signal,const DeepCollectionEquality().hash(_this.gates));
}

@override
String toString() {
  final _this = this as NearbyController;
  return 'NearbyController(controllerId: ${_this.controllerId}, deviceId: ${_this.deviceId}, name: ${_this.name}, contractName: ${_this.contractName}, signal: ${_this.signal}, gates: ${_this.gates})';
}


}

/// @nodoc
abstract mixin class $NearbyControllerCopyWith<$Res>  {
  factory $NearbyControllerCopyWith(NearbyController value, $Res Function(NearbyController) _then) = _$NearbyControllerCopyWithImpl;
@useResult
$Res call({
 String controllerId, String deviceId, String? name, String contractName, Signal? signal, List<NearbyGate> gates
});




}
/// @nodoc
class _$NearbyControllerCopyWithImpl<$Res>
    implements $NearbyControllerCopyWith<$Res> {
  _$NearbyControllerCopyWithImpl(this._self, this._then);

  final NearbyController _self;
  final $Res Function(NearbyController) _then;

/// Create a copy of NearbyController
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? controllerId = null,Object? deviceId = null,Object? name = freezed,Object? contractName = null,Object? signal = freezed,Object? gates = null,}) {
  return _then(NearbyController(
controllerId: null == controllerId ? _self.controllerId : controllerId // ignore: cast_nullable_to_non_nullable
as String,deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,contractName: null == contractName ? _self.contractName : contractName // ignore: cast_nullable_to_non_nullable
as String,signal: freezed == signal ? _self.signal : signal // ignore: cast_nullable_to_non_nullable
as Signal?,gates: null == gates ? _self.gates : gates // ignore: cast_nullable_to_non_nullable
as List<NearbyGate>,
  ));
}

}


/// Adds pattern-matching-related methods to [NearbyController].
extension NearbyControllerPatterns on NearbyController {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NearbyController value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NearbyController() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NearbyController value)  $default,){
final _that = this;
switch (_that) {
case _NearbyController():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NearbyController value)?  $default,){
final _that = this;
switch (_that) {
case _NearbyController() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String controllerId,  String deviceId,  String? name,  String contractName,  Signal? signal,  List<NearbyGate> gates)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NearbyController() when $default != null:
return $default(_that.controllerId,_that.deviceId,_that.name,_that.contractName,_that.signal,_that.gates);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String controllerId,  String deviceId,  String? name,  String contractName,  Signal? signal,  List<NearbyGate> gates)  $default,) {final _that = this;
switch (_that) {
case _NearbyController():
return $default(_that.controllerId,_that.deviceId,_that.name,_that.contractName,_that.signal,_that.gates);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String controllerId,  String deviceId,  String? name,  String contractName,  Signal? signal,  List<NearbyGate> gates)?  $default,) {final _that = this;
switch (_that) {
case _NearbyController() when $default != null:
return $default(_that.controllerId,_that.deviceId,_that.name,_that.contractName,_that.signal,_that.gates);case _:
  return null;

}
}

}

/// @nodoc


class _NearbyController implements NearbyController {
  const _NearbyController({required this.controllerId, required this.deviceId, required this.name, required this.contractName, required this.signal, required  List<NearbyGate> gates}): _gates = gates;
  

@override final  String controllerId;
/// The device seen, to connect to.
@override final  String deviceId;
@override final  String? name;
@override final  String contractName;
@override final  Signal? signal;
 final  List<NearbyGate> _gates;
@override List<NearbyGate> get gates {
  if (_gates is EqualUnmodifiableListView) return _gates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_gates);
}


/// Create a copy of NearbyController
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NearbyControllerCopyWith<_NearbyController> get copyWith => __$NearbyControllerCopyWithImpl<_NearbyController>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NearbyController&&(identical(other.controllerId, controllerId) || other.controllerId == controllerId)&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId)&&(identical(other.name, name) || other.name == name)&&(identical(other.contractName, contractName) || other.contractName == contractName)&&(identical(other.signal, signal) || other.signal == signal)&&const DeepCollectionEquality().equals(other.gates, _gates));
}


@override
int get hashCode {
    return Object.hash(runtimeType,controllerId,deviceId,name,contractName,signal,const DeepCollectionEquality().hash(_gates));
}

@override
String toString() {
    return 'NearbyController(controllerId: $controllerId, deviceId: $deviceId, name: $name, contractName: $contractName, signal: $signal, gates: $gates)';
}


}

/// @nodoc
abstract mixin class _$NearbyControllerCopyWith<$Res> implements $NearbyControllerCopyWith<$Res> {
  factory _$NearbyControllerCopyWith(_NearbyController value, $Res Function(_NearbyController) _then) = __$NearbyControllerCopyWithImpl;
@override @useResult
$Res call({
 String controllerId, String deviceId, String? name, String contractName, Signal? signal, List<NearbyGate> gates
});




}
/// @nodoc
class __$NearbyControllerCopyWithImpl<$Res>
    implements _$NearbyControllerCopyWith<$Res> {
  __$NearbyControllerCopyWithImpl(this._self, this._then);

  final _NearbyController _self;
  final $Res Function(_NearbyController) _then;

/// Create a copy of NearbyController
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? controllerId = null,Object? deviceId = null,Object? name = freezed,Object? contractName = null,Object? signal = freezed,Object? gates = null,}) {
  return _then(_NearbyController(
controllerId: null == controllerId ? _self.controllerId : controllerId // ignore: cast_nullable_to_non_nullable
as String,deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,contractName: null == contractName ? _self.contractName : contractName // ignore: cast_nullable_to_non_nullable
as String,signal: freezed == signal ? _self.signal : signal // ignore: cast_nullable_to_non_nullable
as Signal?,gates: null == gates ? _self._gates : gates // ignore: cast_nullable_to_non_nullable
as List<NearbyGate>,
  ));
}


}

// dart format on
