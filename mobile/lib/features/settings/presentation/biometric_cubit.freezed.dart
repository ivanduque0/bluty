// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'biometric_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BiometricState {

 bool get available; bool get enabled;/// False until both are known.
 bool get loaded;
/// Create a copy of BiometricState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BiometricStateCopyWith<BiometricState> get copyWith => _$BiometricStateCopyWithImpl<BiometricState>(this as BiometricState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BiometricState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BiometricState&&(identical(other.available, _this.available) || other.available == _this.available)&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&(identical(other.loaded, _this.loaded) || other.loaded == _this.loaded));
}


@override
int get hashCode {
  final _this = this as BiometricState;
  return Object.hash(runtimeType,_this.available,_this.enabled,_this.loaded);
}

@override
String toString() {
  final _this = this as BiometricState;
  return 'BiometricState(available: ${_this.available}, enabled: ${_this.enabled}, loaded: ${_this.loaded})';
}


}

/// @nodoc
abstract mixin class $BiometricStateCopyWith<$Res>  {
  factory $BiometricStateCopyWith(BiometricState value, $Res Function(BiometricState) _then) = _$BiometricStateCopyWithImpl;
@useResult
$Res call({
 bool available, bool enabled, bool loaded
});




}
/// @nodoc
class _$BiometricStateCopyWithImpl<$Res>
    implements $BiometricStateCopyWith<$Res> {
  _$BiometricStateCopyWithImpl(this._self, this._then);

  final BiometricState _self;
  final $Res Function(BiometricState) _then;

/// Create a copy of BiometricState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? available = null,Object? enabled = null,Object? loaded = null,}) {
  return _then(BiometricState(
available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,loaded: null == loaded ? _self.loaded : loaded // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [BiometricState].
extension BiometricStatePatterns on BiometricState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BiometricState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BiometricState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BiometricState value)  $default,){
final _that = this;
switch (_that) {
case _BiometricState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BiometricState value)?  $default,){
final _that = this;
switch (_that) {
case _BiometricState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool available,  bool enabled,  bool loaded)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BiometricState() when $default != null:
return $default(_that.available,_that.enabled,_that.loaded);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool available,  bool enabled,  bool loaded)  $default,) {final _that = this;
switch (_that) {
case _BiometricState():
return $default(_that.available,_that.enabled,_that.loaded);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool available,  bool enabled,  bool loaded)?  $default,) {final _that = this;
switch (_that) {
case _BiometricState() when $default != null:
return $default(_that.available,_that.enabled,_that.loaded);case _:
  return null;

}
}

}

/// @nodoc


class _BiometricState extends BiometricState {
  const _BiometricState({this.available = false, this.enabled = false, this.loaded = false}): super._();
  

@override@JsonKey() final  bool available;
@override@JsonKey() final  bool enabled;
/// False until both are known.
@override@JsonKey() final  bool loaded;

/// Create a copy of BiometricState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BiometricStateCopyWith<_BiometricState> get copyWith => __$BiometricStateCopyWithImpl<_BiometricState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BiometricState&&(identical(other.available, available) || other.available == available)&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.loaded, loaded) || other.loaded == loaded));
}


@override
int get hashCode {
    return Object.hash(runtimeType,available,enabled,loaded);
}

@override
String toString() {
    return 'BiometricState(available: $available, enabled: $enabled, loaded: $loaded)';
}


}

/// @nodoc
abstract mixin class _$BiometricStateCopyWith<$Res> implements $BiometricStateCopyWith<$Res> {
  factory _$BiometricStateCopyWith(_BiometricState value, $Res Function(_BiometricState) _then) = __$BiometricStateCopyWithImpl;
@override @useResult
$Res call({
 bool available, bool enabled, bool loaded
});




}
/// @nodoc
class __$BiometricStateCopyWithImpl<$Res>
    implements _$BiometricStateCopyWith<$Res> {
  __$BiometricStateCopyWithImpl(this._self, this._then);

  final _BiometricState _self;
  final $Res Function(_BiometricState) _then;

/// Create a copy of BiometricState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? available = null,Object? enabled = null,Object? loaded = null,}) {
  return _then(_BiometricState(
available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,loaded: null == loaded ? _self.loaded : loaded // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
