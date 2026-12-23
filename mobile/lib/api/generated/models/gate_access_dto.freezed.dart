// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'gate_access_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GateAccessDto {

/// Who it is for.
 GateAccessDtoType get type;/// Widest level that restricts it; null when allowed.
 GateAccessDtoRestrictedAt? get restrictedAt; String get gateId; String get name; bool get allowed;
/// Create a copy of GateAccessDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GateAccessDtoCopyWith<GateAccessDto> get copyWith => _$GateAccessDtoCopyWithImpl<GateAccessDto>(this as GateAccessDto, _$identity);

  /// Serializes this GateAccessDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GateAccessDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GateAccessDto&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.restrictedAt, _this.restrictedAt) || other.restrictedAt == _this.restrictedAt)&&(identical(other.gateId, _this.gateId) || other.gateId == _this.gateId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.allowed, _this.allowed) || other.allowed == _this.allowed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GateAccessDto;
  return Object.hash(runtimeType,_this.type,_this.restrictedAt,_this.gateId,_this.name,_this.allowed);
}

@override
String toString() {
  final _this = this as GateAccessDto;
  return 'GateAccessDto(type: ${_this.type}, restrictedAt: ${_this.restrictedAt}, gateId: ${_this.gateId}, name: ${_this.name}, allowed: ${_this.allowed})';
}


}

/// @nodoc
abstract mixin class $GateAccessDtoCopyWith<$Res>  {
  factory $GateAccessDtoCopyWith(GateAccessDto value, $Res Function(GateAccessDto) _then) = _$GateAccessDtoCopyWithImpl;
@useResult
$Res call({
 GateAccessDtoType type, GateAccessDtoRestrictedAt? restrictedAt, String gateId, String name, bool allowed
});




}
/// @nodoc
class _$GateAccessDtoCopyWithImpl<$Res>
    implements $GateAccessDtoCopyWith<$Res> {
  _$GateAccessDtoCopyWithImpl(this._self, this._then);

  final GateAccessDto _self;
  final $Res Function(GateAccessDto) _then;

/// Create a copy of GateAccessDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? restrictedAt = freezed,Object? gateId = null,Object? name = null,Object? allowed = null,}) {
  return _then(GateAccessDto(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as GateAccessDtoType,restrictedAt: freezed == restrictedAt ? _self.restrictedAt : restrictedAt // ignore: cast_nullable_to_non_nullable
as GateAccessDtoRestrictedAt?,gateId: null == gateId ? _self.gateId : gateId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,allowed: null == allowed ? _self.allowed : allowed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [GateAccessDto].
extension GateAccessDtoPatterns on GateAccessDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GateAccessDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GateAccessDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GateAccessDto value)  $default,){
final _that = this;
switch (_that) {
case _GateAccessDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GateAccessDto value)?  $default,){
final _that = this;
switch (_that) {
case _GateAccessDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( GateAccessDtoType type,  GateAccessDtoRestrictedAt? restrictedAt,  String gateId,  String name,  bool allowed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GateAccessDto() when $default != null:
return $default(_that.type,_that.restrictedAt,_that.gateId,_that.name,_that.allowed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( GateAccessDtoType type,  GateAccessDtoRestrictedAt? restrictedAt,  String gateId,  String name,  bool allowed)  $default,) {final _that = this;
switch (_that) {
case _GateAccessDto():
return $default(_that.type,_that.restrictedAt,_that.gateId,_that.name,_that.allowed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( GateAccessDtoType type,  GateAccessDtoRestrictedAt? restrictedAt,  String gateId,  String name,  bool allowed)?  $default,) {final _that = this;
switch (_that) {
case _GateAccessDto() when $default != null:
return $default(_that.type,_that.restrictedAt,_that.gateId,_that.name,_that.allowed);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GateAccessDto implements GateAccessDto {
  const _GateAccessDto({required this.type, required this.restrictedAt, required this.gateId, required this.name, required this.allowed});
  factory _GateAccessDto.fromJson(Map<String, dynamic> json) => _$GateAccessDtoFromJson(json);

/// Who it is for.
@override final  GateAccessDtoType type;
/// Widest level that restricts it; null when allowed.
@override final  GateAccessDtoRestrictedAt? restrictedAt;
@override final  String gateId;
@override final  String name;
@override final  bool allowed;

/// Create a copy of GateAccessDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GateAccessDtoCopyWith<_GateAccessDto> get copyWith => __$GateAccessDtoCopyWithImpl<_GateAccessDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GateAccessDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GateAccessDto&&(identical(other.type, type) || other.type == type)&&(identical(other.restrictedAt, restrictedAt) || other.restrictedAt == restrictedAt)&&(identical(other.gateId, gateId) || other.gateId == gateId)&&(identical(other.name, name) || other.name == name)&&(identical(other.allowed, allowed) || other.allowed == allowed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,type,restrictedAt,gateId,name,allowed);
}

@override
String toString() {
    return 'GateAccessDto(type: $type, restrictedAt: $restrictedAt, gateId: $gateId, name: $name, allowed: $allowed)';
}


}

/// @nodoc
abstract mixin class _$GateAccessDtoCopyWith<$Res> implements $GateAccessDtoCopyWith<$Res> {
  factory _$GateAccessDtoCopyWith(_GateAccessDto value, $Res Function(_GateAccessDto) _then) = __$GateAccessDtoCopyWithImpl;
@override @useResult
$Res call({
 GateAccessDtoType type, GateAccessDtoRestrictedAt? restrictedAt, String gateId, String name, bool allowed
});




}
/// @nodoc
class __$GateAccessDtoCopyWithImpl<$Res>
    implements _$GateAccessDtoCopyWith<$Res> {
  __$GateAccessDtoCopyWithImpl(this._self, this._then);

  final _GateAccessDto _self;
  final $Res Function(_GateAccessDto) _then;

/// Create a copy of GateAccessDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? restrictedAt = freezed,Object? gateId = null,Object? name = null,Object? allowed = null,}) {
  return _then(_GateAccessDto(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as GateAccessDtoType,restrictedAt: freezed == restrictedAt ? _self.restrictedAt : restrictedAt // ignore: cast_nullable_to_non_nullable
as GateAccessDtoRestrictedAt?,gateId: null == gateId ? _self.gateId : gateId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,allowed: null == allowed ? _self.allowed : allowed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
