// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'remote_gates_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RemoteGate {

 String get gateId; String get name; AccessDecision get decision; GateType get type;
/// Create a copy of RemoteGate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RemoteGateCopyWith<RemoteGate> get copyWith => _$RemoteGateCopyWithImpl<RemoteGate>(this as RemoteGate, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RemoteGate;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteGate&&(identical(other.gateId, _this.gateId) || other.gateId == _this.gateId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.decision, _this.decision) || other.decision == _this.decision)&&(identical(other.type, _this.type) || other.type == _this.type));
}


@override
int get hashCode {
  final _this = this as RemoteGate;
  return Object.hash(runtimeType,_this.gateId,_this.name,_this.decision,_this.type);
}

@override
String toString() {
  final _this = this as RemoteGate;
  return 'RemoteGate(gateId: ${_this.gateId}, name: ${_this.name}, decision: ${_this.decision}, type: ${_this.type})';
}


}

/// @nodoc
abstract mixin class $RemoteGateCopyWith<$Res>  {
  factory $RemoteGateCopyWith(RemoteGate value, $Res Function(RemoteGate) _then) = _$RemoteGateCopyWithImpl;
@useResult
$Res call({
 String gateId, String name, AccessDecision decision, GateType type
});


$AccessDecisionCopyWith<$Res> get decision;

}
/// @nodoc
class _$RemoteGateCopyWithImpl<$Res>
    implements $RemoteGateCopyWith<$Res> {
  _$RemoteGateCopyWithImpl(this._self, this._then);

  final RemoteGate _self;
  final $Res Function(RemoteGate) _then;

/// Create a copy of RemoteGate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? gateId = null,Object? name = null,Object? decision = null,Object? type = null,}) {
  return _then(RemoteGate(
gateId: null == gateId ? _self.gateId : gateId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,decision: null == decision ? _self.decision : decision // ignore: cast_nullable_to_non_nullable
as AccessDecision,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as GateType,
  ));
}
/// Create a copy of RemoteGate
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AccessDecisionCopyWith<$Res> get decision {
  
  return $AccessDecisionCopyWith<$Res>(_self.decision, (value) {
    return _then(_self.copyWith(decision: value));
  });
}
}


/// Adds pattern-matching-related methods to [RemoteGate].
extension RemoteGatePatterns on RemoteGate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RemoteGate value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RemoteGate() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RemoteGate value)  $default,){
final _that = this;
switch (_that) {
case _RemoteGate():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RemoteGate value)?  $default,){
final _that = this;
switch (_that) {
case _RemoteGate() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String gateId,  String name,  AccessDecision decision,  GateType type)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RemoteGate() when $default != null:
return $default(_that.gateId,_that.name,_that.decision,_that.type);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String gateId,  String name,  AccessDecision decision,  GateType type)  $default,) {final _that = this;
switch (_that) {
case _RemoteGate():
return $default(_that.gateId,_that.name,_that.decision,_that.type);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String gateId,  String name,  AccessDecision decision,  GateType type)?  $default,) {final _that = this;
switch (_that) {
case _RemoteGate() when $default != null:
return $default(_that.gateId,_that.name,_that.decision,_that.type);case _:
  return null;

}
}

}

/// @nodoc


class _RemoteGate implements RemoteGate {
  const _RemoteGate({required this.gateId, required this.name, required this.decision, this.type = GateType.unknown});
  

@override final  String gateId;
@override final  String name;
@override final  AccessDecision decision;
@override@JsonKey() final  GateType type;

/// Create a copy of RemoteGate
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RemoteGateCopyWith<_RemoteGate> get copyWith => __$RemoteGateCopyWithImpl<_RemoteGate>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RemoteGate&&(identical(other.gateId, gateId) || other.gateId == gateId)&&(identical(other.name, name) || other.name == name)&&(identical(other.decision, decision) || other.decision == decision)&&(identical(other.type, type) || other.type == type));
}


@override
int get hashCode {
    return Object.hash(runtimeType,gateId,name,decision,type);
}

@override
String toString() {
    return 'RemoteGate(gateId: $gateId, name: $name, decision: $decision, type: $type)';
}


}

/// @nodoc
abstract mixin class _$RemoteGateCopyWith<$Res> implements $RemoteGateCopyWith<$Res> {
  factory _$RemoteGateCopyWith(_RemoteGate value, $Res Function(_RemoteGate) _then) = __$RemoteGateCopyWithImpl;
@override @useResult
$Res call({
 String gateId, String name, AccessDecision decision, GateType type
});


@override $AccessDecisionCopyWith<$Res> get decision;

}
/// @nodoc
class __$RemoteGateCopyWithImpl<$Res>
    implements _$RemoteGateCopyWith<$Res> {
  __$RemoteGateCopyWithImpl(this._self, this._then);

  final _RemoteGate _self;
  final $Res Function(_RemoteGate) _then;

/// Create a copy of RemoteGate
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? gateId = null,Object? name = null,Object? decision = null,Object? type = null,}) {
  return _then(_RemoteGate(
gateId: null == gateId ? _self.gateId : gateId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,decision: null == decision ? _self.decision : decision // ignore: cast_nullable_to_non_nullable
as AccessDecision,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as GateType,
  ));
}

/// Create a copy of RemoteGate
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
mixin _$RemoteGatesState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteGatesState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RemoteGatesState()';
}


}

/// @nodoc
class $RemoteGatesStateCopyWith<$Res>  {
$RemoteGatesStateCopyWith(RemoteGatesState _, $Res Function(RemoteGatesState) __);
}


/// Adds pattern-matching-related methods to [RemoteGatesState].
extension RemoteGatesStatePatterns on RemoteGatesState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( RemoteGatesLoading value)?  loading,TResult Function( RemoteGatesLoaded value)?  loaded,TResult Function( RemoteGatesEmpty value)?  empty,required TResult orElse(),}){
final _that = this;
switch (_that) {
case RemoteGatesLoading() when loading != null:
return loading(_that);case RemoteGatesLoaded() when loaded != null:
return loaded(_that);case RemoteGatesEmpty() when empty != null:
return empty(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( RemoteGatesLoading value)  loading,required TResult Function( RemoteGatesLoaded value)  loaded,required TResult Function( RemoteGatesEmpty value)  empty,}){
final _that = this;
switch (_that) {
case RemoteGatesLoading():
return loading(_that);case RemoteGatesLoaded():
return loaded(_that);case RemoteGatesEmpty():
return empty(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( RemoteGatesLoading value)?  loading,TResult? Function( RemoteGatesLoaded value)?  loaded,TResult? Function( RemoteGatesEmpty value)?  empty,}){
final _that = this;
switch (_that) {
case RemoteGatesLoading() when loading != null:
return loading(_that);case RemoteGatesLoaded() when loaded != null:
return loaded(_that);case RemoteGatesEmpty() when empty != null:
return empty(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( String membershipId,  String contractName,  List<RemoteGate> gates)?  loaded,TResult Function()?  empty,required TResult orElse(),}) {final _that = this;
switch (_that) {
case RemoteGatesLoading() when loading != null:
return loading();case RemoteGatesLoaded() when loaded != null:
return loaded(_that.membershipId,_that.contractName,_that.gates);case RemoteGatesEmpty() when empty != null:
return empty();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( String membershipId,  String contractName,  List<RemoteGate> gates)  loaded,required TResult Function()  empty,}) {final _that = this;
switch (_that) {
case RemoteGatesLoading():
return loading();case RemoteGatesLoaded():
return loaded(_that.membershipId,_that.contractName,_that.gates);case RemoteGatesEmpty():
return empty();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( String membershipId,  String contractName,  List<RemoteGate> gates)?  loaded,TResult? Function()?  empty,}) {final _that = this;
switch (_that) {
case RemoteGatesLoading() when loading != null:
return loading();case RemoteGatesLoaded() when loaded != null:
return loaded(_that.membershipId,_that.contractName,_that.gates);case RemoteGatesEmpty() when empty != null:
return empty();case _:
  return null;

}
}

}

/// @nodoc


class RemoteGatesLoading implements RemoteGatesState {
  const RemoteGatesLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteGatesLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RemoteGatesState.loading()';
}


}




/// @nodoc


class RemoteGatesLoaded implements RemoteGatesState {
  const RemoteGatesLoaded({required this.membershipId, required this.contractName, required  List<RemoteGate> gates}): _gates = gates;
  

 final  String membershipId;
 final  String contractName;
 final  List<RemoteGate> _gates;
 List<RemoteGate> get gates {
  if (_gates is EqualUnmodifiableListView) return _gates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_gates);
}


/// Create a copy of RemoteGatesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RemoteGatesLoadedCopyWith<RemoteGatesLoaded> get copyWith => _$RemoteGatesLoadedCopyWithImpl<RemoteGatesLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteGatesLoaded&&(identical(other.membershipId, membershipId) || other.membershipId == membershipId)&&(identical(other.contractName, contractName) || other.contractName == contractName)&&const DeepCollectionEquality().equals(other.gates, _gates));
}


@override
int get hashCode {
    return Object.hash(runtimeType,membershipId,contractName,const DeepCollectionEquality().hash(_gates));
}

@override
String toString() {
    return 'RemoteGatesState.loaded(membershipId: $membershipId, contractName: $contractName, gates: $gates)';
}


}

/// @nodoc
abstract mixin class $RemoteGatesLoadedCopyWith<$Res> implements $RemoteGatesStateCopyWith<$Res> {
  factory $RemoteGatesLoadedCopyWith(RemoteGatesLoaded value, $Res Function(RemoteGatesLoaded) _then) = _$RemoteGatesLoadedCopyWithImpl;
@useResult
$Res call({
 String membershipId, String contractName, List<RemoteGate> gates
});




}
/// @nodoc
class _$RemoteGatesLoadedCopyWithImpl<$Res>
    implements $RemoteGatesLoadedCopyWith<$Res> {
  _$RemoteGatesLoadedCopyWithImpl(this._self, this._then);

  final RemoteGatesLoaded _self;
  final $Res Function(RemoteGatesLoaded) _then;

/// Create a copy of RemoteGatesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? membershipId = null,Object? contractName = null,Object? gates = null,}) {
  return _then(RemoteGatesLoaded(
membershipId: null == membershipId ? _self.membershipId : membershipId // ignore: cast_nullable_to_non_nullable
as String,contractName: null == contractName ? _self.contractName : contractName // ignore: cast_nullable_to_non_nullable
as String,gates: null == gates ? _self._gates : gates // ignore: cast_nullable_to_non_nullable
as List<RemoteGate>,
  ));
}


}

/// @nodoc


class RemoteGatesEmpty implements RemoteGatesState {
  const RemoteGatesEmpty();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteGatesEmpty);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RemoteGatesState.empty()';
}


}




// dart format on
