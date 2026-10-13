// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'gate_restriction_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GateRestrictionDto {

/// Who created it. Restrictions set from the CMS can't be lifted by members.
 GateRestrictionDtoCreatedByType get createdByType; String get id; String get gateId; String get gateName; String get createdById; DateTime get createdAt;
/// Create a copy of GateRestrictionDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GateRestrictionDtoCopyWith<GateRestrictionDto> get copyWith => _$GateRestrictionDtoCopyWithImpl<GateRestrictionDto>(this as GateRestrictionDto, _$identity);

  /// Serializes this GateRestrictionDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GateRestrictionDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GateRestrictionDto&&(identical(other.createdByType, _this.createdByType) || other.createdByType == _this.createdByType)&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.gateId, _this.gateId) || other.gateId == _this.gateId)&&(identical(other.gateName, _this.gateName) || other.gateName == _this.gateName)&&(identical(other.createdById, _this.createdById) || other.createdById == _this.createdById)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GateRestrictionDto;
  return Object.hash(runtimeType,_this.createdByType,_this.id,_this.gateId,_this.gateName,_this.createdById,_this.createdAt);
}

@override
String toString() {
  final _this = this as GateRestrictionDto;
  return 'GateRestrictionDto(createdByType: ${_this.createdByType}, id: ${_this.id}, gateId: ${_this.gateId}, gateName: ${_this.gateName}, createdById: ${_this.createdById}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $GateRestrictionDtoCopyWith<$Res>  {
  factory $GateRestrictionDtoCopyWith(GateRestrictionDto value, $Res Function(GateRestrictionDto) _then) = _$GateRestrictionDtoCopyWithImpl;
@useResult
$Res call({
 GateRestrictionDtoCreatedByType createdByType, String id, String gateId, String gateName, String createdById, DateTime createdAt
});




}
/// @nodoc
class _$GateRestrictionDtoCopyWithImpl<$Res>
    implements $GateRestrictionDtoCopyWith<$Res> {
  _$GateRestrictionDtoCopyWithImpl(this._self, this._then);

  final GateRestrictionDto _self;
  final $Res Function(GateRestrictionDto) _then;

/// Create a copy of GateRestrictionDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? createdByType = null,Object? id = null,Object? gateId = null,Object? gateName = null,Object? createdById = null,Object? createdAt = null,}) {
  return _then(GateRestrictionDto(
createdByType: null == createdByType ? _self.createdByType : createdByType // ignore: cast_nullable_to_non_nullable
as GateRestrictionDtoCreatedByType,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,gateId: null == gateId ? _self.gateId : gateId // ignore: cast_nullable_to_non_nullable
as String,gateName: null == gateName ? _self.gateName : gateName // ignore: cast_nullable_to_non_nullable
as String,createdById: null == createdById ? _self.createdById : createdById // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [GateRestrictionDto].
extension GateRestrictionDtoPatterns on GateRestrictionDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GateRestrictionDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GateRestrictionDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GateRestrictionDto value)  $default,){
final _that = this;
switch (_that) {
case _GateRestrictionDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GateRestrictionDto value)?  $default,){
final _that = this;
switch (_that) {
case _GateRestrictionDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( GateRestrictionDtoCreatedByType createdByType,  String id,  String gateId,  String gateName,  String createdById,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GateRestrictionDto() when $default != null:
return $default(_that.createdByType,_that.id,_that.gateId,_that.gateName,_that.createdById,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( GateRestrictionDtoCreatedByType createdByType,  String id,  String gateId,  String gateName,  String createdById,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _GateRestrictionDto():
return $default(_that.createdByType,_that.id,_that.gateId,_that.gateName,_that.createdById,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( GateRestrictionDtoCreatedByType createdByType,  String id,  String gateId,  String gateName,  String createdById,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _GateRestrictionDto() when $default != null:
return $default(_that.createdByType,_that.id,_that.gateId,_that.gateName,_that.createdById,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GateRestrictionDto implements GateRestrictionDto {
  const _GateRestrictionDto({required this.createdByType, required this.id, required this.gateId, required this.gateName, required this.createdById, required this.createdAt});
  factory _GateRestrictionDto.fromJson(Map<String, dynamic> json) => _$GateRestrictionDtoFromJson(json);

/// Who created it. Restrictions set from the CMS can't be lifted by members.
@override final  GateRestrictionDtoCreatedByType createdByType;
@override final  String id;
@override final  String gateId;
@override final  String gateName;
@override final  String createdById;
@override final  DateTime createdAt;

/// Create a copy of GateRestrictionDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GateRestrictionDtoCopyWith<_GateRestrictionDto> get copyWith => __$GateRestrictionDtoCopyWithImpl<_GateRestrictionDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GateRestrictionDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GateRestrictionDto&&(identical(other.createdByType, createdByType) || other.createdByType == createdByType)&&(identical(other.id, id) || other.id == id)&&(identical(other.gateId, gateId) || other.gateId == gateId)&&(identical(other.gateName, gateName) || other.gateName == gateName)&&(identical(other.createdById, createdById) || other.createdById == createdById)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,createdByType,id,gateId,gateName,createdById,createdAt);
}

@override
String toString() {
    return 'GateRestrictionDto(createdByType: $createdByType, id: $id, gateId: $gateId, gateName: $gateName, createdById: $createdById, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$GateRestrictionDtoCopyWith<$Res> implements $GateRestrictionDtoCopyWith<$Res> {
  factory _$GateRestrictionDtoCopyWith(_GateRestrictionDto value, $Res Function(_GateRestrictionDto) _then) = __$GateRestrictionDtoCopyWithImpl;
@override @useResult
$Res call({
 GateRestrictionDtoCreatedByType createdByType, String id, String gateId, String gateName, String createdById, DateTime createdAt
});




}
/// @nodoc
class __$GateRestrictionDtoCopyWithImpl<$Res>
    implements _$GateRestrictionDtoCopyWith<$Res> {
  __$GateRestrictionDtoCopyWithImpl(this._self, this._then);

  final _GateRestrictionDto _self;
  final $Res Function(_GateRestrictionDto) _then;

/// Create a copy of GateRestrictionDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? createdByType = null,Object? id = null,Object? gateId = null,Object? gateName = null,Object? createdById = null,Object? createdAt = null,}) {
  return _then(_GateRestrictionDto(
createdByType: null == createdByType ? _self.createdByType : createdByType // ignore: cast_nullable_to_non_nullable
as GateRestrictionDtoCreatedByType,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,gateId: null == gateId ? _self.gateId : gateId // ignore: cast_nullable_to_non_nullable
as String,gateName: null == gateName ? _self.gateName : gateName // ignore: cast_nullable_to_non_nullable
as String,createdById: null == createdById ? _self.createdById : createdById // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
