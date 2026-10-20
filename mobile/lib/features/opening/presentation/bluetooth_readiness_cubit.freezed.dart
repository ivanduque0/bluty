// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'bluetooth_readiness_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BluetoothReadinessState {

/// Null until checked.
 RadioState? get radio;/// Asking the person or the system.
 bool get busy;
/// Create a copy of BluetoothReadinessState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BluetoothReadinessStateCopyWith<BluetoothReadinessState> get copyWith => _$BluetoothReadinessStateCopyWithImpl<BluetoothReadinessState>(this as BluetoothReadinessState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BluetoothReadinessState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BluetoothReadinessState&&(identical(other.radio, _this.radio) || other.radio == _this.radio)&&(identical(other.busy, _this.busy) || other.busy == _this.busy));
}


@override
int get hashCode {
  final _this = this as BluetoothReadinessState;
  return Object.hash(runtimeType,_this.radio,_this.busy);
}

@override
String toString() {
  final _this = this as BluetoothReadinessState;
  return 'BluetoothReadinessState(radio: ${_this.radio}, busy: ${_this.busy})';
}


}

/// @nodoc
abstract mixin class $BluetoothReadinessStateCopyWith<$Res>  {
  factory $BluetoothReadinessStateCopyWith(BluetoothReadinessState value, $Res Function(BluetoothReadinessState) _then) = _$BluetoothReadinessStateCopyWithImpl;
@useResult
$Res call({
 RadioState? radio, bool busy
});




}
/// @nodoc
class _$BluetoothReadinessStateCopyWithImpl<$Res>
    implements $BluetoothReadinessStateCopyWith<$Res> {
  _$BluetoothReadinessStateCopyWithImpl(this._self, this._then);

  final BluetoothReadinessState _self;
  final $Res Function(BluetoothReadinessState) _then;

/// Create a copy of BluetoothReadinessState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? radio = freezed,Object? busy = null,}) {
  return _then(BluetoothReadinessState(
radio: freezed == radio ? _self.radio : radio // ignore: cast_nullable_to_non_nullable
as RadioState?,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [BluetoothReadinessState].
extension BluetoothReadinessStatePatterns on BluetoothReadinessState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BluetoothReadinessState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BluetoothReadinessState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BluetoothReadinessState value)  $default,){
final _that = this;
switch (_that) {
case _BluetoothReadinessState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BluetoothReadinessState value)?  $default,){
final _that = this;
switch (_that) {
case _BluetoothReadinessState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( RadioState? radio,  bool busy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BluetoothReadinessState() when $default != null:
return $default(_that.radio,_that.busy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( RadioState? radio,  bool busy)  $default,) {final _that = this;
switch (_that) {
case _BluetoothReadinessState():
return $default(_that.radio,_that.busy);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( RadioState? radio,  bool busy)?  $default,) {final _that = this;
switch (_that) {
case _BluetoothReadinessState() when $default != null:
return $default(_that.radio,_that.busy);case _:
  return null;

}
}

}

/// @nodoc


class _BluetoothReadinessState implements BluetoothReadinessState {
  const _BluetoothReadinessState({this.radio, this.busy = false});
  

/// Null until checked.
@override final  RadioState? radio;
/// Asking the person or the system.
@override@JsonKey() final  bool busy;

/// Create a copy of BluetoothReadinessState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BluetoothReadinessStateCopyWith<_BluetoothReadinessState> get copyWith => __$BluetoothReadinessStateCopyWithImpl<_BluetoothReadinessState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BluetoothReadinessState&&(identical(other.radio, radio) || other.radio == radio)&&(identical(other.busy, busy) || other.busy == busy));
}


@override
int get hashCode {
    return Object.hash(runtimeType,radio,busy);
}

@override
String toString() {
    return 'BluetoothReadinessState(radio: $radio, busy: $busy)';
}


}

/// @nodoc
abstract mixin class _$BluetoothReadinessStateCopyWith<$Res> implements $BluetoothReadinessStateCopyWith<$Res> {
  factory _$BluetoothReadinessStateCopyWith(_BluetoothReadinessState value, $Res Function(_BluetoothReadinessState) _then) = __$BluetoothReadinessStateCopyWithImpl;
@override @useResult
$Res call({
 RadioState? radio, bool busy
});




}
/// @nodoc
class __$BluetoothReadinessStateCopyWithImpl<$Res>
    implements _$BluetoothReadinessStateCopyWith<$Res> {
  __$BluetoothReadinessStateCopyWithImpl(this._self, this._then);

  final _BluetoothReadinessState _self;
  final $Res Function(_BluetoothReadinessState) _then;

/// Create a copy of BluetoothReadinessState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? radio = freezed,Object? busy = null,}) {
  return _then(_BluetoothReadinessState(
radio: freezed == radio ? _self.radio : radio // ignore: cast_nullable_to_non_nullable
as RadioState?,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
