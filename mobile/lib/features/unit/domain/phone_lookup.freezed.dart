// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'phone_lookup.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PhoneLookup {

/// E.164, as the backend read it.
 String get phone;/// Partial ("José P."), when the phone already has an account: it's added
/// with that name. Null for a new person, who needs one.
 String? get existingName;/// Already a member of this unit: can't be added again.
 bool get alreadyInUnit;
/// Create a copy of PhoneLookup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PhoneLookupCopyWith<PhoneLookup> get copyWith => _$PhoneLookupCopyWithImpl<PhoneLookup>(this as PhoneLookup, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PhoneLookup;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PhoneLookup&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.existingName, _this.existingName) || other.existingName == _this.existingName)&&(identical(other.alreadyInUnit, _this.alreadyInUnit) || other.alreadyInUnit == _this.alreadyInUnit));
}


@override
int get hashCode {
  final _this = this as PhoneLookup;
  return Object.hash(runtimeType,_this.phone,_this.existingName,_this.alreadyInUnit);
}

@override
String toString() {
  final _this = this as PhoneLookup;
  return 'PhoneLookup(phone: ${_this.phone}, existingName: ${_this.existingName}, alreadyInUnit: ${_this.alreadyInUnit})';
}


}

/// @nodoc
abstract mixin class $PhoneLookupCopyWith<$Res>  {
  factory $PhoneLookupCopyWith(PhoneLookup value, $Res Function(PhoneLookup) _then) = _$PhoneLookupCopyWithImpl;
@useResult
$Res call({
 String phone, String? existingName, bool alreadyInUnit
});




}
/// @nodoc
class _$PhoneLookupCopyWithImpl<$Res>
    implements $PhoneLookupCopyWith<$Res> {
  _$PhoneLookupCopyWithImpl(this._self, this._then);

  final PhoneLookup _self;
  final $Res Function(PhoneLookup) _then;

/// Create a copy of PhoneLookup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phone = null,Object? existingName = freezed,Object? alreadyInUnit = null,}) {
  return _then(PhoneLookup(
phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,existingName: freezed == existingName ? _self.existingName : existingName // ignore: cast_nullable_to_non_nullable
as String?,alreadyInUnit: null == alreadyInUnit ? _self.alreadyInUnit : alreadyInUnit // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PhoneLookup].
extension PhoneLookupPatterns on PhoneLookup {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PhoneLookup value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PhoneLookup() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PhoneLookup value)  $default,){
final _that = this;
switch (_that) {
case _PhoneLookup():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PhoneLookup value)?  $default,){
final _that = this;
switch (_that) {
case _PhoneLookup() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String phone,  String? existingName,  bool alreadyInUnit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PhoneLookup() when $default != null:
return $default(_that.phone,_that.existingName,_that.alreadyInUnit);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String phone,  String? existingName,  bool alreadyInUnit)  $default,) {final _that = this;
switch (_that) {
case _PhoneLookup():
return $default(_that.phone,_that.existingName,_that.alreadyInUnit);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String phone,  String? existingName,  bool alreadyInUnit)?  $default,) {final _that = this;
switch (_that) {
case _PhoneLookup() when $default != null:
return $default(_that.phone,_that.existingName,_that.alreadyInUnit);case _:
  return null;

}
}

}

/// @nodoc


class _PhoneLookup implements PhoneLookup {
  const _PhoneLookup({required this.phone, required this.existingName, required this.alreadyInUnit});
  

/// E.164, as the backend read it.
@override final  String phone;
/// Partial ("José P."), when the phone already has an account: it's added
/// with that name. Null for a new person, who needs one.
@override final  String? existingName;
/// Already a member of this unit: can't be added again.
@override final  bool alreadyInUnit;

/// Create a copy of PhoneLookup
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PhoneLookupCopyWith<_PhoneLookup> get copyWith => __$PhoneLookupCopyWithImpl<_PhoneLookup>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PhoneLookup&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.existingName, existingName) || other.existingName == existingName)&&(identical(other.alreadyInUnit, alreadyInUnit) || other.alreadyInUnit == alreadyInUnit));
}


@override
int get hashCode {
    return Object.hash(runtimeType,phone,existingName,alreadyInUnit);
}

@override
String toString() {
    return 'PhoneLookup(phone: $phone, existingName: $existingName, alreadyInUnit: $alreadyInUnit)';
}


}

/// @nodoc
abstract mixin class _$PhoneLookupCopyWith<$Res> implements $PhoneLookupCopyWith<$Res> {
  factory _$PhoneLookupCopyWith(_PhoneLookup value, $Res Function(_PhoneLookup) _then) = __$PhoneLookupCopyWithImpl;
@override @useResult
$Res call({
 String phone, String? existingName, bool alreadyInUnit
});




}
/// @nodoc
class __$PhoneLookupCopyWithImpl<$Res>
    implements _$PhoneLookupCopyWith<$Res> {
  __$PhoneLookupCopyWithImpl(this._self, this._then);

  final _PhoneLookup _self;
  final $Res Function(_PhoneLookup) _then;

/// Create a copy of PhoneLookup
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phone = null,Object? existingName = freezed,Object? alreadyInUnit = null,}) {
  return _then(_PhoneLookup(
phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,existingName: freezed == existingName ? _self.existingName : existingName // ignore: cast_nullable_to_non_nullable
as String?,alreadyInUnit: null == alreadyInUnit ? _self.alreadyInUnit : alreadyInUnit // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
