// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sync_unit_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SyncUnitDto {

 String get id; String get label;
/// Create a copy of SyncUnitDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncUnitDtoCopyWith<SyncUnitDto> get copyWith => _$SyncUnitDtoCopyWithImpl<SyncUnitDto>(this as SyncUnitDto, _$identity);

  /// Serializes this SyncUnitDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SyncUnitDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncUnitDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.label, _this.label) || other.label == _this.label));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SyncUnitDto;
  return Object.hash(runtimeType,_this.id,_this.label);
}

@override
String toString() {
  final _this = this as SyncUnitDto;
  return 'SyncUnitDto(id: ${_this.id}, label: ${_this.label})';
}


}

/// @nodoc
abstract mixin class $SyncUnitDtoCopyWith<$Res>  {
  factory $SyncUnitDtoCopyWith(SyncUnitDto value, $Res Function(SyncUnitDto) _then) = _$SyncUnitDtoCopyWithImpl;
@useResult
$Res call({
 String id, String label
});




}
/// @nodoc
class _$SyncUnitDtoCopyWithImpl<$Res>
    implements $SyncUnitDtoCopyWith<$Res> {
  _$SyncUnitDtoCopyWithImpl(this._self, this._then);

  final SyncUnitDto _self;
  final $Res Function(SyncUnitDto) _then;

/// Create a copy of SyncUnitDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? label = null,}) {
  return _then(SyncUnitDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SyncUnitDto].
extension SyncUnitDtoPatterns on SyncUnitDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SyncUnitDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SyncUnitDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SyncUnitDto value)  $default,){
final _that = this;
switch (_that) {
case _SyncUnitDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SyncUnitDto value)?  $default,){
final _that = this;
switch (_that) {
case _SyncUnitDto() when $default != null:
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
case _SyncUnitDto() when $default != null:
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
case _SyncUnitDto():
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
case _SyncUnitDto() when $default != null:
return $default(_that.id,_that.label);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SyncUnitDto implements SyncUnitDto {
  const _SyncUnitDto({required this.id, required this.label});
  factory _SyncUnitDto.fromJson(Map<String, dynamic> json) => _$SyncUnitDtoFromJson(json);

@override final  String id;
@override final  String label;

/// Create a copy of SyncUnitDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SyncUnitDtoCopyWith<_SyncUnitDto> get copyWith => __$SyncUnitDtoCopyWithImpl<_SyncUnitDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SyncUnitDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SyncUnitDto&&(identical(other.id, id) || other.id == id)&&(identical(other.label, label) || other.label == label));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,label);
}

@override
String toString() {
    return 'SyncUnitDto(id: $id, label: $label)';
}


}

/// @nodoc
abstract mixin class _$SyncUnitDtoCopyWith<$Res> implements $SyncUnitDtoCopyWith<$Res> {
  factory _$SyncUnitDtoCopyWith(_SyncUnitDto value, $Res Function(_SyncUnitDto) _then) = __$SyncUnitDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String label
});




}
/// @nodoc
class __$SyncUnitDtoCopyWithImpl<$Res>
    implements _$SyncUnitDtoCopyWith<$Res> {
  __$SyncUnitDtoCopyWithImpl(this._self, this._then);

  final _SyncUnitDto _self;
  final $Res Function(_SyncUnitDto) _then;

/// Create a copy of SyncUnitDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? label = null,}) {
  return _then(_SyncUnitDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
