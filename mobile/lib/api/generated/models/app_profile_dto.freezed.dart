// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_profile_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AppProfileDto {

 AppProfileUserDto get user; AppProfileDeviceDto get device;/// Ordered by building name, then unit label.
 List<AppMembershipDto> get memberships;
/// Create a copy of AppProfileDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppProfileDtoCopyWith<AppProfileDto> get copyWith => _$AppProfileDtoCopyWithImpl<AppProfileDto>(this as AppProfileDto, _$identity);

  /// Serializes this AppProfileDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AppProfileDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppProfileDto&&(identical(other.user, _this.user) || other.user == _this.user)&&(identical(other.device, _this.device) || other.device == _this.device)&&const DeepCollectionEquality().equals(other.memberships, _this.memberships));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AppProfileDto;
  return Object.hash(runtimeType,_this.user,_this.device,const DeepCollectionEquality().hash(_this.memberships));
}

@override
String toString() {
  final _this = this as AppProfileDto;
  return 'AppProfileDto(user: ${_this.user}, device: ${_this.device}, memberships: ${_this.memberships})';
}


}

/// @nodoc
abstract mixin class $AppProfileDtoCopyWith<$Res>  {
  factory $AppProfileDtoCopyWith(AppProfileDto value, $Res Function(AppProfileDto) _then) = _$AppProfileDtoCopyWithImpl;
@useResult
$Res call({
 AppProfileUserDto user, AppProfileDeviceDto device, List<AppMembershipDto> memberships
});


$AppProfileUserDtoCopyWith<$Res> get user;$AppProfileDeviceDtoCopyWith<$Res> get device;

}
/// @nodoc
class _$AppProfileDtoCopyWithImpl<$Res>
    implements $AppProfileDtoCopyWith<$Res> {
  _$AppProfileDtoCopyWithImpl(this._self, this._then);

  final AppProfileDto _self;
  final $Res Function(AppProfileDto) _then;

/// Create a copy of AppProfileDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? user = null,Object? device = null,Object? memberships = null,}) {
  return _then(AppProfileDto(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as AppProfileUserDto,device: null == device ? _self.device : device // ignore: cast_nullable_to_non_nullable
as AppProfileDeviceDto,memberships: null == memberships ? _self.memberships : memberships // ignore: cast_nullable_to_non_nullable
as List<AppMembershipDto>,
  ));
}
/// Create a copy of AppProfileDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppProfileUserDtoCopyWith<$Res> get user {
  
  return $AppProfileUserDtoCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}/// Create a copy of AppProfileDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppProfileDeviceDtoCopyWith<$Res> get device {
  
  return $AppProfileDeviceDtoCopyWith<$Res>(_self.device, (value) {
    return _then(_self.copyWith(device: value));
  });
}
}


/// Adds pattern-matching-related methods to [AppProfileDto].
extension AppProfileDtoPatterns on AppProfileDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppProfileDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppProfileDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppProfileDto value)  $default,){
final _that = this;
switch (_that) {
case _AppProfileDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppProfileDto value)?  $default,){
final _that = this;
switch (_that) {
case _AppProfileDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AppProfileUserDto user,  AppProfileDeviceDto device,  List<AppMembershipDto> memberships)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppProfileDto() when $default != null:
return $default(_that.user,_that.device,_that.memberships);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AppProfileUserDto user,  AppProfileDeviceDto device,  List<AppMembershipDto> memberships)  $default,) {final _that = this;
switch (_that) {
case _AppProfileDto():
return $default(_that.user,_that.device,_that.memberships);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AppProfileUserDto user,  AppProfileDeviceDto device,  List<AppMembershipDto> memberships)?  $default,) {final _that = this;
switch (_that) {
case _AppProfileDto() when $default != null:
return $default(_that.user,_that.device,_that.memberships);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppProfileDto implements AppProfileDto {
  const _AppProfileDto({required this.user, required this.device, required  List<AppMembershipDto> memberships}): _memberships = memberships;
  factory _AppProfileDto.fromJson(Map<String, dynamic> json) => _$AppProfileDtoFromJson(json);

@override final  AppProfileUserDto user;
@override final  AppProfileDeviceDto device;
/// Ordered by building name, then unit label.
 final  List<AppMembershipDto> _memberships;
/// Ordered by building name, then unit label.
@override List<AppMembershipDto> get memberships {
  if (_memberships is EqualUnmodifiableListView) return _memberships;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_memberships);
}


/// Create a copy of AppProfileDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppProfileDtoCopyWith<_AppProfileDto> get copyWith => __$AppProfileDtoCopyWithImpl<_AppProfileDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppProfileDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppProfileDto&&(identical(other.user, user) || other.user == user)&&(identical(other.device, device) || other.device == device)&&const DeepCollectionEquality().equals(other.memberships, _memberships));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,user,device,const DeepCollectionEquality().hash(_memberships));
}

@override
String toString() {
    return 'AppProfileDto(user: $user, device: $device, memberships: $memberships)';
}


}

/// @nodoc
abstract mixin class _$AppProfileDtoCopyWith<$Res> implements $AppProfileDtoCopyWith<$Res> {
  factory _$AppProfileDtoCopyWith(_AppProfileDto value, $Res Function(_AppProfileDto) _then) = __$AppProfileDtoCopyWithImpl;
@override @useResult
$Res call({
 AppProfileUserDto user, AppProfileDeviceDto device, List<AppMembershipDto> memberships
});


@override $AppProfileUserDtoCopyWith<$Res> get user;@override $AppProfileDeviceDtoCopyWith<$Res> get device;

}
/// @nodoc
class __$AppProfileDtoCopyWithImpl<$Res>
    implements _$AppProfileDtoCopyWith<$Res> {
  __$AppProfileDtoCopyWithImpl(this._self, this._then);

  final _AppProfileDto _self;
  final $Res Function(_AppProfileDto) _then;

/// Create a copy of AppProfileDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? user = null,Object? device = null,Object? memberships = null,}) {
  return _then(_AppProfileDto(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as AppProfileUserDto,device: null == device ? _self.device : device // ignore: cast_nullable_to_non_nullable
as AppProfileDeviceDto,memberships: null == memberships ? _self._memberships : memberships // ignore: cast_nullable_to_non_nullable
as List<AppMembershipDto>,
  ));
}

/// Create a copy of AppProfileDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppProfileUserDtoCopyWith<$Res> get user {
  
  return $AppProfileUserDtoCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}/// Create a copy of AppProfileDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppProfileDeviceDtoCopyWith<$Res> get device {
  
  return $AppProfileDeviceDtoCopyWith<$Res>(_self.device, (value) {
    return _then(_self.copyWith(device: value));
  });
}
}

// dart format on
