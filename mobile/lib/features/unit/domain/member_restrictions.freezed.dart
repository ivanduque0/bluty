// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'member_restrictions.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MemberRestrictions {

/// Restricted gates, by gate id.
 Map<String, RestrictedBy> get gates;/// Set when opening over the internet is restricted.
 RestrictedBy? get remoteOpen;
/// Create a copy of MemberRestrictions
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MemberRestrictionsCopyWith<MemberRestrictions> get copyWith => _$MemberRestrictionsCopyWithImpl<MemberRestrictions>(this as MemberRestrictions, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MemberRestrictions;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MemberRestrictions&&const DeepCollectionEquality().equals(other.gates, _this.gates)&&(identical(other.remoteOpen, _this.remoteOpen) || other.remoteOpen == _this.remoteOpen));
}


@override
int get hashCode {
  final _this = this as MemberRestrictions;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.gates),_this.remoteOpen);
}

@override
String toString() {
  final _this = this as MemberRestrictions;
  return 'MemberRestrictions(gates: ${_this.gates}, remoteOpen: ${_this.remoteOpen})';
}


}

/// @nodoc
abstract mixin class $MemberRestrictionsCopyWith<$Res>  {
  factory $MemberRestrictionsCopyWith(MemberRestrictions value, $Res Function(MemberRestrictions) _then) = _$MemberRestrictionsCopyWithImpl;
@useResult
$Res call({
 Map<String, RestrictedBy> gates, RestrictedBy? remoteOpen
});




}
/// @nodoc
class _$MemberRestrictionsCopyWithImpl<$Res>
    implements $MemberRestrictionsCopyWith<$Res> {
  _$MemberRestrictionsCopyWithImpl(this._self, this._then);

  final MemberRestrictions _self;
  final $Res Function(MemberRestrictions) _then;

/// Create a copy of MemberRestrictions
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? gates = null,Object? remoteOpen = freezed,}) {
  return _then(MemberRestrictions(
gates: null == gates ? _self.gates : gates // ignore: cast_nullable_to_non_nullable
as Map<String, RestrictedBy>,remoteOpen: freezed == remoteOpen ? _self.remoteOpen : remoteOpen // ignore: cast_nullable_to_non_nullable
as RestrictedBy?,
  ));
}

}


/// Adds pattern-matching-related methods to [MemberRestrictions].
extension MemberRestrictionsPatterns on MemberRestrictions {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MemberRestrictions value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MemberRestrictions() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MemberRestrictions value)  $default,){
final _that = this;
switch (_that) {
case _MemberRestrictions():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MemberRestrictions value)?  $default,){
final _that = this;
switch (_that) {
case _MemberRestrictions() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<String, RestrictedBy> gates,  RestrictedBy? remoteOpen)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MemberRestrictions() when $default != null:
return $default(_that.gates,_that.remoteOpen);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<String, RestrictedBy> gates,  RestrictedBy? remoteOpen)  $default,) {final _that = this;
switch (_that) {
case _MemberRestrictions():
return $default(_that.gates,_that.remoteOpen);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<String, RestrictedBy> gates,  RestrictedBy? remoteOpen)?  $default,) {final _that = this;
switch (_that) {
case _MemberRestrictions() when $default != null:
return $default(_that.gates,_that.remoteOpen);case _:
  return null;

}
}

}

/// @nodoc


class _MemberRestrictions implements MemberRestrictions {
  const _MemberRestrictions({ Map<String, RestrictedBy> gates = const <String, RestrictedBy>{}, this.remoteOpen}): _gates = gates;
  

/// Restricted gates, by gate id.
 final  Map<String, RestrictedBy> _gates;
/// Restricted gates, by gate id.
@override@JsonKey() Map<String, RestrictedBy> get gates {
  if (_gates is EqualUnmodifiableMapView) return _gates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_gates);
}

/// Set when opening over the internet is restricted.
@override final  RestrictedBy? remoteOpen;

/// Create a copy of MemberRestrictions
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MemberRestrictionsCopyWith<_MemberRestrictions> get copyWith => __$MemberRestrictionsCopyWithImpl<_MemberRestrictions>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MemberRestrictions&&const DeepCollectionEquality().equals(other.gates, _gates)&&(identical(other.remoteOpen, remoteOpen) || other.remoteOpen == remoteOpen));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_gates),remoteOpen);
}

@override
String toString() {
    return 'MemberRestrictions(gates: $gates, remoteOpen: $remoteOpen)';
}


}

/// @nodoc
abstract mixin class _$MemberRestrictionsCopyWith<$Res> implements $MemberRestrictionsCopyWith<$Res> {
  factory _$MemberRestrictionsCopyWith(_MemberRestrictions value, $Res Function(_MemberRestrictions) _then) = __$MemberRestrictionsCopyWithImpl;
@override @useResult
$Res call({
 Map<String, RestrictedBy> gates, RestrictedBy? remoteOpen
});




}
/// @nodoc
class __$MemberRestrictionsCopyWithImpl<$Res>
    implements _$MemberRestrictionsCopyWith<$Res> {
  __$MemberRestrictionsCopyWithImpl(this._self, this._then);

  final _MemberRestrictions _self;
  final $Res Function(_MemberRestrictions) _then;

/// Create a copy of MemberRestrictions
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? gates = null,Object? remoteOpen = freezed,}) {
  return _then(_MemberRestrictions(
gates: null == gates ? _self._gates : gates // ignore: cast_nullable_to_non_nullable
as Map<String, RestrictedBy>,remoteOpen: freezed == remoteOpen ? _self.remoteOpen : remoteOpen // ignore: cast_nullable_to_non_nullable
as RestrictedBy?,
  ));
}


}

// dart format on
