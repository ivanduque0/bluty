// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'phone_lookup_response_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PhoneLookupResponseDto {

/// The number as it will be stored.
 String get phone;/// Name of the existing account with this phone, or null if there is none (then a name.
/// must be sent when adding). The app only gets a partial name, e.g. "María G.".
 String? get existingUserName;/// The person is already a member of this unit.
 bool get alreadyInUnit;
/// Create a copy of PhoneLookupResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PhoneLookupResponseDtoCopyWith<PhoneLookupResponseDto> get copyWith => _$PhoneLookupResponseDtoCopyWithImpl<PhoneLookupResponseDto>(this as PhoneLookupResponseDto, _$identity);

  /// Serializes this PhoneLookupResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PhoneLookupResponseDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PhoneLookupResponseDto&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.existingUserName, _this.existingUserName) || other.existingUserName == _this.existingUserName)&&(identical(other.alreadyInUnit, _this.alreadyInUnit) || other.alreadyInUnit == _this.alreadyInUnit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PhoneLookupResponseDto;
  return Object.hash(runtimeType,_this.phone,_this.existingUserName,_this.alreadyInUnit);
}

@override
String toString() {
  final _this = this as PhoneLookupResponseDto;
  return 'PhoneLookupResponseDto(phone: ${_this.phone}, existingUserName: ${_this.existingUserName}, alreadyInUnit: ${_this.alreadyInUnit})';
}


}

/// @nodoc
abstract mixin class $PhoneLookupResponseDtoCopyWith<$Res>  {
  factory $PhoneLookupResponseDtoCopyWith(PhoneLookupResponseDto value, $Res Function(PhoneLookupResponseDto) _then) = _$PhoneLookupResponseDtoCopyWithImpl;
@useResult
$Res call({
 String phone, String? existingUserName, bool alreadyInUnit
});




}
/// @nodoc
class _$PhoneLookupResponseDtoCopyWithImpl<$Res>
    implements $PhoneLookupResponseDtoCopyWith<$Res> {
  _$PhoneLookupResponseDtoCopyWithImpl(this._self, this._then);

  final PhoneLookupResponseDto _self;
  final $Res Function(PhoneLookupResponseDto) _then;

/// Create a copy of PhoneLookupResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phone = null,Object? existingUserName = freezed,Object? alreadyInUnit = null,}) {
  return _then(PhoneLookupResponseDto(
phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,existingUserName: freezed == existingUserName ? _self.existingUserName : existingUserName // ignore: cast_nullable_to_non_nullable
as String?,alreadyInUnit: null == alreadyInUnit ? _self.alreadyInUnit : alreadyInUnit // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PhoneLookupResponseDto].
extension PhoneLookupResponseDtoPatterns on PhoneLookupResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PhoneLookupResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PhoneLookupResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PhoneLookupResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _PhoneLookupResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PhoneLookupResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _PhoneLookupResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String phone,  String? existingUserName,  bool alreadyInUnit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PhoneLookupResponseDto() when $default != null:
return $default(_that.phone,_that.existingUserName,_that.alreadyInUnit);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String phone,  String? existingUserName,  bool alreadyInUnit)  $default,) {final _that = this;
switch (_that) {
case _PhoneLookupResponseDto():
return $default(_that.phone,_that.existingUserName,_that.alreadyInUnit);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String phone,  String? existingUserName,  bool alreadyInUnit)?  $default,) {final _that = this;
switch (_that) {
case _PhoneLookupResponseDto() when $default != null:
return $default(_that.phone,_that.existingUserName,_that.alreadyInUnit);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PhoneLookupResponseDto implements PhoneLookupResponseDto {
  const _PhoneLookupResponseDto({required this.phone, required this.existingUserName, required this.alreadyInUnit});
  factory _PhoneLookupResponseDto.fromJson(Map<String, dynamic> json) => _$PhoneLookupResponseDtoFromJson(json);

/// The number as it will be stored.
@override final  String phone;
/// Name of the existing account with this phone, or null if there is none (then a name.
/// must be sent when adding). The app only gets a partial name, e.g. "María G.".
@override final  String? existingUserName;
/// The person is already a member of this unit.
@override final  bool alreadyInUnit;

/// Create a copy of PhoneLookupResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PhoneLookupResponseDtoCopyWith<_PhoneLookupResponseDto> get copyWith => __$PhoneLookupResponseDtoCopyWithImpl<_PhoneLookupResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PhoneLookupResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PhoneLookupResponseDto&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.existingUserName, existingUserName) || other.existingUserName == existingUserName)&&(identical(other.alreadyInUnit, alreadyInUnit) || other.alreadyInUnit == alreadyInUnit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,phone,existingUserName,alreadyInUnit);
}

@override
String toString() {
    return 'PhoneLookupResponseDto(phone: $phone, existingUserName: $existingUserName, alreadyInUnit: $alreadyInUnit)';
}


}

/// @nodoc
abstract mixin class _$PhoneLookupResponseDtoCopyWith<$Res> implements $PhoneLookupResponseDtoCopyWith<$Res> {
  factory _$PhoneLookupResponseDtoCopyWith(_PhoneLookupResponseDto value, $Res Function(_PhoneLookupResponseDto) _then) = __$PhoneLookupResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 String phone, String? existingUserName, bool alreadyInUnit
});




}
/// @nodoc
class __$PhoneLookupResponseDtoCopyWithImpl<$Res>
    implements _$PhoneLookupResponseDtoCopyWith<$Res> {
  __$PhoneLookupResponseDtoCopyWithImpl(this._self, this._then);

  final _PhoneLookupResponseDto _self;
  final $Res Function(_PhoneLookupResponseDto) _then;

/// Create a copy of PhoneLookupResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phone = null,Object? existingUserName = freezed,Object? alreadyInUnit = null,}) {
  return _then(_PhoneLookupResponseDto(
phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,existingUserName: freezed == existingUserName ? _self.existingUserName : existingUserName // ignore: cast_nullable_to_non_nullable
as String?,alreadyInUnit: null == alreadyInUnit ? _self.alreadyInUnit : alreadyInUnit // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
