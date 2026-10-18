// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sync_validity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SyncValidity {

 DateTime get syncedAt; int get validityDays;
/// Create a copy of SyncValidity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncValidityCopyWith<SyncValidity> get copyWith => _$SyncValidityCopyWithImpl<SyncValidity>(this as SyncValidity, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SyncValidity;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncValidity&&(identical(other.syncedAt, _this.syncedAt) || other.syncedAt == _this.syncedAt)&&(identical(other.validityDays, _this.validityDays) || other.validityDays == _this.validityDays));
}


@override
int get hashCode {
  final _this = this as SyncValidity;
  return Object.hash(runtimeType,_this.syncedAt,_this.validityDays);
}

@override
String toString() {
  final _this = this as SyncValidity;
  return 'SyncValidity(syncedAt: ${_this.syncedAt}, validityDays: ${_this.validityDays})';
}


}

/// @nodoc
abstract mixin class $SyncValidityCopyWith<$Res>  {
  factory $SyncValidityCopyWith(SyncValidity value, $Res Function(SyncValidity) _then) = _$SyncValidityCopyWithImpl;
@useResult
$Res call({
 DateTime syncedAt, int validityDays
});




}
/// @nodoc
class _$SyncValidityCopyWithImpl<$Res>
    implements $SyncValidityCopyWith<$Res> {
  _$SyncValidityCopyWithImpl(this._self, this._then);

  final SyncValidity _self;
  final $Res Function(SyncValidity) _then;

/// Create a copy of SyncValidity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? syncedAt = null,Object? validityDays = null,}) {
  return _then(SyncValidity(
syncedAt: null == syncedAt ? _self.syncedAt : syncedAt // ignore: cast_nullable_to_non_nullable
as DateTime,validityDays: null == validityDays ? _self.validityDays : validityDays // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SyncValidity].
extension SyncValidityPatterns on SyncValidity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SyncValidity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SyncValidity() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SyncValidity value)  $default,){
final _that = this;
switch (_that) {
case _SyncValidity():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SyncValidity value)?  $default,){
final _that = this;
switch (_that) {
case _SyncValidity() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime syncedAt,  int validityDays)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SyncValidity() when $default != null:
return $default(_that.syncedAt,_that.validityDays);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime syncedAt,  int validityDays)  $default,) {final _that = this;
switch (_that) {
case _SyncValidity():
return $default(_that.syncedAt,_that.validityDays);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime syncedAt,  int validityDays)?  $default,) {final _that = this;
switch (_that) {
case _SyncValidity() when $default != null:
return $default(_that.syncedAt,_that.validityDays);case _:
  return null;

}
}

}

/// @nodoc


class _SyncValidity extends SyncValidity {
  const _SyncValidity({required this.syncedAt, required this.validityDays}): super._();
  

@override final  DateTime syncedAt;
@override final  int validityDays;

/// Create a copy of SyncValidity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SyncValidityCopyWith<_SyncValidity> get copyWith => __$SyncValidityCopyWithImpl<_SyncValidity>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SyncValidity&&(identical(other.syncedAt, syncedAt) || other.syncedAt == syncedAt)&&(identical(other.validityDays, validityDays) || other.validityDays == validityDays));
}


@override
int get hashCode {
    return Object.hash(runtimeType,syncedAt,validityDays);
}

@override
String toString() {
    return 'SyncValidity(syncedAt: $syncedAt, validityDays: $validityDays)';
}


}

/// @nodoc
abstract mixin class _$SyncValidityCopyWith<$Res> implements $SyncValidityCopyWith<$Res> {
  factory _$SyncValidityCopyWith(_SyncValidity value, $Res Function(_SyncValidity) _then) = __$SyncValidityCopyWithImpl;
@override @useResult
$Res call({
 DateTime syncedAt, int validityDays
});




}
/// @nodoc
class __$SyncValidityCopyWithImpl<$Res>
    implements _$SyncValidityCopyWith<$Res> {
  __$SyncValidityCopyWithImpl(this._self, this._then);

  final _SyncValidity _self;
  final $Res Function(_SyncValidity) _then;

/// Create a copy of SyncValidity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? syncedAt = null,Object? validityDays = null,}) {
  return _then(_SyncValidity(
syncedAt: null == syncedAt ? _self.syncedAt : syncedAt // ignore: cast_nullable_to_non_nullable
as DateTime,validityDays: null == validityDays ? _self.validityDays : validityDays // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
