// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'bluetooth_gateway.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SeenController {

 String get deviceId;/// Its `bleName` (from the scan response); null if not received.
 String? get name;/// Signal strength, dBm.
 int? get rssi;
/// Create a copy of SeenController
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SeenControllerCopyWith<SeenController> get copyWith => _$SeenControllerCopyWithImpl<SeenController>(this as SeenController, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SeenController;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SeenController&&(identical(other.deviceId, _this.deviceId) || other.deviceId == _this.deviceId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.rssi, _this.rssi) || other.rssi == _this.rssi));
}


@override
int get hashCode {
  final _this = this as SeenController;
  return Object.hash(runtimeType,_this.deviceId,_this.name,_this.rssi);
}

@override
String toString() {
  final _this = this as SeenController;
  return 'SeenController(deviceId: ${_this.deviceId}, name: ${_this.name}, rssi: ${_this.rssi})';
}


}

/// @nodoc
abstract mixin class $SeenControllerCopyWith<$Res>  {
  factory $SeenControllerCopyWith(SeenController value, $Res Function(SeenController) _then) = _$SeenControllerCopyWithImpl;
@useResult
$Res call({
 String deviceId, String? name, int? rssi
});




}
/// @nodoc
class _$SeenControllerCopyWithImpl<$Res>
    implements $SeenControllerCopyWith<$Res> {
  _$SeenControllerCopyWithImpl(this._self, this._then);

  final SeenController _self;
  final $Res Function(SeenController) _then;

/// Create a copy of SeenController
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? deviceId = null,Object? name = freezed,Object? rssi = freezed,}) {
  return _then(SeenController(
deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,rssi: freezed == rssi ? _self.rssi : rssi // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [SeenController].
extension SeenControllerPatterns on SeenController {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SeenController value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SeenController() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SeenController value)  $default,){
final _that = this;
switch (_that) {
case _SeenController():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SeenController value)?  $default,){
final _that = this;
switch (_that) {
case _SeenController() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String deviceId,  String? name,  int? rssi)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SeenController() when $default != null:
return $default(_that.deviceId,_that.name,_that.rssi);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String deviceId,  String? name,  int? rssi)  $default,) {final _that = this;
switch (_that) {
case _SeenController():
return $default(_that.deviceId,_that.name,_that.rssi);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String deviceId,  String? name,  int? rssi)?  $default,) {final _that = this;
switch (_that) {
case _SeenController() when $default != null:
return $default(_that.deviceId,_that.name,_that.rssi);case _:
  return null;

}
}

}

/// @nodoc


class _SeenController implements SeenController {
  const _SeenController({required this.deviceId, required this.name, required this.rssi});
  

@override final  String deviceId;
/// Its `bleName` (from the scan response); null if not received.
@override final  String? name;
/// Signal strength, dBm.
@override final  int? rssi;

/// Create a copy of SeenController
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SeenControllerCopyWith<_SeenController> get copyWith => __$SeenControllerCopyWithImpl<_SeenController>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SeenController&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId)&&(identical(other.name, name) || other.name == name)&&(identical(other.rssi, rssi) || other.rssi == rssi));
}


@override
int get hashCode {
    return Object.hash(runtimeType,deviceId,name,rssi);
}

@override
String toString() {
    return 'SeenController(deviceId: $deviceId, name: $name, rssi: $rssi)';
}


}

/// @nodoc
abstract mixin class _$SeenControllerCopyWith<$Res> implements $SeenControllerCopyWith<$Res> {
  factory _$SeenControllerCopyWith(_SeenController value, $Res Function(_SeenController) _then) = __$SeenControllerCopyWithImpl;
@override @useResult
$Res call({
 String deviceId, String? name, int? rssi
});




}
/// @nodoc
class __$SeenControllerCopyWithImpl<$Res>
    implements _$SeenControllerCopyWith<$Res> {
  __$SeenControllerCopyWithImpl(this._self, this._then);

  final _SeenController _self;
  final $Res Function(_SeenController) _then;

/// Create a copy of SeenController
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? deviceId = null,Object? name = freezed,Object? rssi = freezed,}) {
  return _then(_SeenController(
deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,rssi: freezed == rssi ? _self.rssi : rssi // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
