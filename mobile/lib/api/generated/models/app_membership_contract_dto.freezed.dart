// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_membership_contract_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AppMembershipContractDto {

 String get id; String get name; String get timezone;
/// Create a copy of AppMembershipContractDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppMembershipContractDtoCopyWith<AppMembershipContractDto> get copyWith => _$AppMembershipContractDtoCopyWithImpl<AppMembershipContractDto>(this as AppMembershipContractDto, _$identity);

  /// Serializes this AppMembershipContractDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AppMembershipContractDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppMembershipContractDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AppMembershipContractDto;
  return Object.hash(runtimeType,_this.id,_this.name,_this.timezone);
}

@override
String toString() {
  final _this = this as AppMembershipContractDto;
  return 'AppMembershipContractDto(id: ${_this.id}, name: ${_this.name}, timezone: ${_this.timezone})';
}


}

/// @nodoc
abstract mixin class $AppMembershipContractDtoCopyWith<$Res>  {
  factory $AppMembershipContractDtoCopyWith(AppMembershipContractDto value, $Res Function(AppMembershipContractDto) _then) = _$AppMembershipContractDtoCopyWithImpl;
@useResult
$Res call({
 String id, String name, String timezone
});




}
/// @nodoc
class _$AppMembershipContractDtoCopyWithImpl<$Res>
    implements $AppMembershipContractDtoCopyWith<$Res> {
  _$AppMembershipContractDtoCopyWithImpl(this._self, this._then);

  final AppMembershipContractDto _self;
  final $Res Function(AppMembershipContractDto) _then;

/// Create a copy of AppMembershipContractDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? timezone = null,}) {
  return _then(AppMembershipContractDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AppMembershipContractDto].
extension AppMembershipContractDtoPatterns on AppMembershipContractDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppMembershipContractDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppMembershipContractDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppMembershipContractDto value)  $default,){
final _that = this;
switch (_that) {
case _AppMembershipContractDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppMembershipContractDto value)?  $default,){
final _that = this;
switch (_that) {
case _AppMembershipContractDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String timezone)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppMembershipContractDto() when $default != null:
return $default(_that.id,_that.name,_that.timezone);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String timezone)  $default,) {final _that = this;
switch (_that) {
case _AppMembershipContractDto():
return $default(_that.id,_that.name,_that.timezone);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String timezone)?  $default,) {final _that = this;
switch (_that) {
case _AppMembershipContractDto() when $default != null:
return $default(_that.id,_that.name,_that.timezone);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppMembershipContractDto implements AppMembershipContractDto {
  const _AppMembershipContractDto({required this.id, required this.name, required this.timezone});
  factory _AppMembershipContractDto.fromJson(Map<String, dynamic> json) => _$AppMembershipContractDtoFromJson(json);

@override final  String id;
@override final  String name;
@override final  String timezone;

/// Create a copy of AppMembershipContractDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppMembershipContractDtoCopyWith<_AppMembershipContractDto> get copyWith => __$AppMembershipContractDtoCopyWithImpl<_AppMembershipContractDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppMembershipContractDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppMembershipContractDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.timezone, timezone) || other.timezone == timezone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,timezone);
}

@override
String toString() {
    return 'AppMembershipContractDto(id: $id, name: $name, timezone: $timezone)';
}


}

/// @nodoc
abstract mixin class _$AppMembershipContractDtoCopyWith<$Res> implements $AppMembershipContractDtoCopyWith<$Res> {
  factory _$AppMembershipContractDtoCopyWith(_AppMembershipContractDto value, $Res Function(_AppMembershipContractDto) _then) = __$AppMembershipContractDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String timezone
});




}
/// @nodoc
class __$AppMembershipContractDtoCopyWithImpl<$Res>
    implements _$AppMembershipContractDtoCopyWith<$Res> {
  __$AppMembershipContractDtoCopyWithImpl(this._self, this._then);

  final _AppMembershipContractDto _self;
  final $Res Function(_AppMembershipContractDto) _then;

/// Create a copy of AppMembershipContractDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? timezone = null,}) {
  return _then(_AppMembershipContractDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
