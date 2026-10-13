// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'member_user_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MemberUserDto {

 String get id; String get fullName; String get phone; String? get email;
/// Create a copy of MemberUserDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MemberUserDtoCopyWith<MemberUserDto> get copyWith => _$MemberUserDtoCopyWithImpl<MemberUserDto>(this as MemberUserDto, _$identity);

  /// Serializes this MemberUserDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MemberUserDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MemberUserDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.email, _this.email) || other.email == _this.email));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MemberUserDto;
  return Object.hash(runtimeType,_this.id,_this.fullName,_this.phone,_this.email);
}

@override
String toString() {
  final _this = this as MemberUserDto;
  return 'MemberUserDto(id: ${_this.id}, fullName: ${_this.fullName}, phone: ${_this.phone}, email: ${_this.email})';
}


}

/// @nodoc
abstract mixin class $MemberUserDtoCopyWith<$Res>  {
  factory $MemberUserDtoCopyWith(MemberUserDto value, $Res Function(MemberUserDto) _then) = _$MemberUserDtoCopyWithImpl;
@useResult
$Res call({
 String id, String fullName, String phone, String? email
});




}
/// @nodoc
class _$MemberUserDtoCopyWithImpl<$Res>
    implements $MemberUserDtoCopyWith<$Res> {
  _$MemberUserDtoCopyWithImpl(this._self, this._then);

  final MemberUserDto _self;
  final $Res Function(MemberUserDto) _then;

/// Create a copy of MemberUserDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? fullName = null,Object? phone = null,Object? email = freezed,}) {
  return _then(MemberUserDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MemberUserDto].
extension MemberUserDtoPatterns on MemberUserDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MemberUserDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MemberUserDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MemberUserDto value)  $default,){
final _that = this;
switch (_that) {
case _MemberUserDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MemberUserDto value)?  $default,){
final _that = this;
switch (_that) {
case _MemberUserDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String fullName,  String phone,  String? email)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MemberUserDto() when $default != null:
return $default(_that.id,_that.fullName,_that.phone,_that.email);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String fullName,  String phone,  String? email)  $default,) {final _that = this;
switch (_that) {
case _MemberUserDto():
return $default(_that.id,_that.fullName,_that.phone,_that.email);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String fullName,  String phone,  String? email)?  $default,) {final _that = this;
switch (_that) {
case _MemberUserDto() when $default != null:
return $default(_that.id,_that.fullName,_that.phone,_that.email);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MemberUserDto implements MemberUserDto {
  const _MemberUserDto({required this.id, required this.fullName, required this.phone, required this.email});
  factory _MemberUserDto.fromJson(Map<String, dynamic> json) => _$MemberUserDtoFromJson(json);

@override final  String id;
@override final  String fullName;
@override final  String phone;
@override final  String? email;

/// Create a copy of MemberUserDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MemberUserDtoCopyWith<_MemberUserDto> get copyWith => __$MemberUserDtoCopyWithImpl<_MemberUserDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MemberUserDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MemberUserDto&&(identical(other.id, id) || other.id == id)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.email, email) || other.email == email));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fullName,phone,email);
}

@override
String toString() {
    return 'MemberUserDto(id: $id, fullName: $fullName, phone: $phone, email: $email)';
}


}

/// @nodoc
abstract mixin class _$MemberUserDtoCopyWith<$Res> implements $MemberUserDtoCopyWith<$Res> {
  factory _$MemberUserDtoCopyWith(_MemberUserDto value, $Res Function(_MemberUserDto) _then) = __$MemberUserDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String fullName, String phone, String? email
});




}
/// @nodoc
class __$MemberUserDtoCopyWithImpl<$Res>
    implements _$MemberUserDtoCopyWith<$Res> {
  __$MemberUserDtoCopyWithImpl(this._self, this._then);

  final _MemberUserDto _self;
  final $Res Function(_MemberUserDto) _then;

/// Create a copy of MemberUserDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fullName = null,Object? phone = null,Object? email = freezed,}) {
  return _then(_MemberUserDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
