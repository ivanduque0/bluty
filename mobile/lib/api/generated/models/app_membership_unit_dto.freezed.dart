// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_membership_unit_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AppMembershipUnitDto {

 String get id; String get label;
/// Create a copy of AppMembershipUnitDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppMembershipUnitDtoCopyWith<AppMembershipUnitDto> get copyWith => _$AppMembershipUnitDtoCopyWithImpl<AppMembershipUnitDto>(this as AppMembershipUnitDto, _$identity);

  /// Serializes this AppMembershipUnitDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AppMembershipUnitDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppMembershipUnitDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.label, _this.label) || other.label == _this.label));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AppMembershipUnitDto;
  return Object.hash(runtimeType,_this.id,_this.label);
}

@override
String toString() {
  final _this = this as AppMembershipUnitDto;
  return 'AppMembershipUnitDto(id: ${_this.id}, label: ${_this.label})';
}


}

/// @nodoc
abstract mixin class $AppMembershipUnitDtoCopyWith<$Res>  {
  factory $AppMembershipUnitDtoCopyWith(AppMembershipUnitDto value, $Res Function(AppMembershipUnitDto) _then) = _$AppMembershipUnitDtoCopyWithImpl;
@useResult
$Res call({
 String id, String label
});




}
/// @nodoc
class _$AppMembershipUnitDtoCopyWithImpl<$Res>
    implements $AppMembershipUnitDtoCopyWith<$Res> {
  _$AppMembershipUnitDtoCopyWithImpl(this._self, this._then);

  final AppMembershipUnitDto _self;
  final $Res Function(AppMembershipUnitDto) _then;

/// Create a copy of AppMembershipUnitDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? label = null,}) {
  return _then(AppMembershipUnitDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AppMembershipUnitDto].
extension AppMembershipUnitDtoPatterns on AppMembershipUnitDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppMembershipUnitDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppMembershipUnitDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppMembershipUnitDto value)  $default,){
final _that = this;
switch (_that) {
case _AppMembershipUnitDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppMembershipUnitDto value)?  $default,){
final _that = this;
switch (_that) {
case _AppMembershipUnitDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String label)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppMembershipUnitDto() when $default != null:
return $default(_that.id,_that.label);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String label)  $default,) {final _that = this;
switch (_that) {
case _AppMembershipUnitDto():
return $default(_that.id,_that.label);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String label)?  $default,) {final _that = this;
switch (_that) {
case _AppMembershipUnitDto() when $default != null:
return $default(_that.id,_that.label);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppMembershipUnitDto implements AppMembershipUnitDto {
  const _AppMembershipUnitDto({required this.id, required this.label});
  factory _AppMembershipUnitDto.fromJson(Map<String, dynamic> json) => _$AppMembershipUnitDtoFromJson(json);

@override final  String id;
@override final  String label;

/// Create a copy of AppMembershipUnitDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppMembershipUnitDtoCopyWith<_AppMembershipUnitDto> get copyWith => __$AppMembershipUnitDtoCopyWithImpl<_AppMembershipUnitDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppMembershipUnitDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppMembershipUnitDto&&(identical(other.id, id) || other.id == id)&&(identical(other.label, label) || other.label == label));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,label);
}

@override
String toString() {
    return 'AppMembershipUnitDto(id: $id, label: $label)';
}


}

/// @nodoc
abstract mixin class _$AppMembershipUnitDtoCopyWith<$Res> implements $AppMembershipUnitDtoCopyWith<$Res> {
  factory _$AppMembershipUnitDtoCopyWith(_AppMembershipUnitDto value, $Res Function(_AppMembershipUnitDto) _then) = __$AppMembershipUnitDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String label
});




}
/// @nodoc
class __$AppMembershipUnitDtoCopyWithImpl<$Res>
    implements _$AppMembershipUnitDtoCopyWith<$Res> {
  __$AppMembershipUnitDtoCopyWithImpl(this._self, this._then);

  final _AppMembershipUnitDto _self;
  final $Res Function(_AppMembershipUnitDto) _then;

/// Create a copy of AppMembershipUnitDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? label = null,}) {
  return _then(_AppMembershipUnitDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
