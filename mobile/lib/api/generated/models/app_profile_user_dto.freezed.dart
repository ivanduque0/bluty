// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_profile_user_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AppProfileUserDto {

 String get id; String get fullName; String get phone; String? get email;
/// Create a copy of AppProfileUserDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppProfileUserDtoCopyWith<AppProfileUserDto> get copyWith => _$AppProfileUserDtoCopyWithImpl<AppProfileUserDto>(this as AppProfileUserDto, _$identity);

  /// Serializes this AppProfileUserDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AppProfileUserDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppProfileUserDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.email, _this.email) || other.email == _this.email));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AppProfileUserDto;
  return Object.hash(runtimeType,_this.id,_this.fullName,_this.phone,_this.email);
}

@override
String toString() {
  final _this = this as AppProfileUserDto;
  return 'AppProfileUserDto(id: ${_this.id}, fullName: ${_this.fullName}, phone: ${_this.phone}, email: ${_this.email})';
}


}

/// @nodoc
abstract mixin class $AppProfileUserDtoCopyWith<$Res>  {
  factory $AppProfileUserDtoCopyWith(AppProfileUserDto value, $Res Function(AppProfileUserDto) _then) = _$AppProfileUserDtoCopyWithImpl;
@useResult
$Res call({
 String id, String fullName, String phone, String? email
});




}
/// @nodoc
class _$AppProfileUserDtoCopyWithImpl<$Res>
    implements $AppProfileUserDtoCopyWith<$Res> {
  _$AppProfileUserDtoCopyWithImpl(this._self, this._then);

  final AppProfileUserDto _self;
  final $Res Function(AppProfileUserDto) _then;

/// Create a copy of AppProfileUserDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? fullName = null,Object? phone = null,Object? email = freezed,}) {
  return _then(AppProfileUserDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AppProfileUserDto].
extension AppProfileUserDtoPatterns on AppProfileUserDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppProfileUserDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppProfileUserDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppProfileUserDto value)  $default,){
final _that = this;
switch (_that) {
case _AppProfileUserDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppProfileUserDto value)?  $default,){
final _that = this;
switch (_that) {
case _AppProfileUserDto() when $default != null:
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
case _AppProfileUserDto() when $default != null:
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
case _AppProfileUserDto():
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
case _AppProfileUserDto() when $default != null:
return $default(_that.id,_that.fullName,_that.phone,_that.email);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppProfileUserDto implements AppProfileUserDto {
  const _AppProfileUserDto({required this.id, required this.fullName, required this.phone, required this.email});
  factory _AppProfileUserDto.fromJson(Map<String, dynamic> json) => _$AppProfileUserDtoFromJson(json);

@override final  String id;
@override final  String fullName;
@override final  String phone;
@override final  String? email;

/// Create a copy of AppProfileUserDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppProfileUserDtoCopyWith<_AppProfileUserDto> get copyWith => __$AppProfileUserDtoCopyWithImpl<_AppProfileUserDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppProfileUserDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppProfileUserDto&&(identical(other.id, id) || other.id == id)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.email, email) || other.email == email));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fullName,phone,email);
}

@override
String toString() {
    return 'AppProfileUserDto(id: $id, fullName: $fullName, phone: $phone, email: $email)';
}


}

/// @nodoc
abstract mixin class _$AppProfileUserDtoCopyWith<$Res> implements $AppProfileUserDtoCopyWith<$Res> {
  factory _$AppProfileUserDtoCopyWith(_AppProfileUserDto value, $Res Function(_AppProfileUserDto) _then) = __$AppProfileUserDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String fullName, String phone, String? email
});




}
/// @nodoc
class __$AppProfileUserDtoCopyWithImpl<$Res>
    implements _$AppProfileUserDtoCopyWith<$Res> {
  __$AppProfileUserDtoCopyWithImpl(this._self, this._then);

  final _AppProfileUserDto _self;
  final $Res Function(_AppProfileUserDto) _then;

/// Create a copy of AppProfileUserDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fullName = null,Object? phone = null,Object? email = freezed,}) {
  return _then(_AppProfileUserDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
