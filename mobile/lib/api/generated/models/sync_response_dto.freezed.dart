// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sync_response_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SyncResponseDto {

/// Ordered by building name, then unit label.
 List<SyncMembershipDto> get memberships; List<SyncControllerDto> get controllers; DateTime get syncedAt;/// BLE opens are refused this many days after `syncedAt` until the app syncs again.
 num get validityDays;
/// Create a copy of SyncResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncResponseDtoCopyWith<SyncResponseDto> get copyWith => _$SyncResponseDtoCopyWithImpl<SyncResponseDto>(this as SyncResponseDto, _$identity);

  /// Serializes this SyncResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SyncResponseDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncResponseDto&&const DeepCollectionEquality().equals(other.memberships, _this.memberships)&&const DeepCollectionEquality().equals(other.controllers, _this.controllers)&&(identical(other.syncedAt, _this.syncedAt) || other.syncedAt == _this.syncedAt)&&(identical(other.validityDays, _this.validityDays) || other.validityDays == _this.validityDays));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SyncResponseDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.memberships),const DeepCollectionEquality().hash(_this.controllers),_this.syncedAt,_this.validityDays);
}

@override
String toString() {
  final _this = this as SyncResponseDto;
  return 'SyncResponseDto(memberships: ${_this.memberships}, controllers: ${_this.controllers}, syncedAt: ${_this.syncedAt}, validityDays: ${_this.validityDays})';
}


}

/// @nodoc
abstract mixin class $SyncResponseDtoCopyWith<$Res>  {
  factory $SyncResponseDtoCopyWith(SyncResponseDto value, $Res Function(SyncResponseDto) _then) = _$SyncResponseDtoCopyWithImpl;
@useResult
$Res call({
 List<SyncMembershipDto> memberships, List<SyncControllerDto> controllers, DateTime syncedAt, num validityDays
});




}
/// @nodoc
class _$SyncResponseDtoCopyWithImpl<$Res>
    implements $SyncResponseDtoCopyWith<$Res> {
  _$SyncResponseDtoCopyWithImpl(this._self, this._then);

  final SyncResponseDto _self;
  final $Res Function(SyncResponseDto) _then;

/// Create a copy of SyncResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? memberships = null,Object? controllers = null,Object? syncedAt = null,Object? validityDays = null,}) {
  return _then(SyncResponseDto(
memberships: null == memberships ? _self.memberships : memberships // ignore: cast_nullable_to_non_nullable
as List<SyncMembershipDto>,controllers: null == controllers ? _self.controllers : controllers // ignore: cast_nullable_to_non_nullable
as List<SyncControllerDto>,syncedAt: null == syncedAt ? _self.syncedAt : syncedAt // ignore: cast_nullable_to_non_nullable
as DateTime,validityDays: null == validityDays ? _self.validityDays : validityDays // ignore: cast_nullable_to_non_nullable
as num,
  ));
}

}


/// Adds pattern-matching-related methods to [SyncResponseDto].
extension SyncResponseDtoPatterns on SyncResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SyncResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SyncResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SyncResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _SyncResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SyncResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _SyncResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<SyncMembershipDto> memberships,  List<SyncControllerDto> controllers,  DateTime syncedAt,  num validityDays)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SyncResponseDto() when $default != null:
return $default(_that.memberships,_that.controllers,_that.syncedAt,_that.validityDays);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<SyncMembershipDto> memberships,  List<SyncControllerDto> controllers,  DateTime syncedAt,  num validityDays)  $default,) {final _that = this;
switch (_that) {
case _SyncResponseDto():
return $default(_that.memberships,_that.controllers,_that.syncedAt,_that.validityDays);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<SyncMembershipDto> memberships,  List<SyncControllerDto> controllers,  DateTime syncedAt,  num validityDays)?  $default,) {final _that = this;
switch (_that) {
case _SyncResponseDto() when $default != null:
return $default(_that.memberships,_that.controllers,_that.syncedAt,_that.validityDays);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SyncResponseDto implements SyncResponseDto {
  const _SyncResponseDto({required  List<SyncMembershipDto> memberships, required  List<SyncControllerDto> controllers, required this.syncedAt, required this.validityDays}): _memberships = memberships,_controllers = controllers;
  factory _SyncResponseDto.fromJson(Map<String, dynamic> json) => _$SyncResponseDtoFromJson(json);

/// Ordered by building name, then unit label.
 final  List<SyncMembershipDto> _memberships;
/// Ordered by building name, then unit label.
@override List<SyncMembershipDto> get memberships {
  if (_memberships is EqualUnmodifiableListView) return _memberships;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_memberships);
}

 final  List<SyncControllerDto> _controllers;
@override List<SyncControllerDto> get controllers {
  if (_controllers is EqualUnmodifiableListView) return _controllers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_controllers);
}

@override final  DateTime syncedAt;
/// BLE opens are refused this many days after `syncedAt` until the app syncs again.
@override final  num validityDays;

/// Create a copy of SyncResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SyncResponseDtoCopyWith<_SyncResponseDto> get copyWith => __$SyncResponseDtoCopyWithImpl<_SyncResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SyncResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SyncResponseDto&&const DeepCollectionEquality().equals(other.memberships, _memberships)&&const DeepCollectionEquality().equals(other.controllers, _controllers)&&(identical(other.syncedAt, syncedAt) || other.syncedAt == syncedAt)&&(identical(other.validityDays, validityDays) || other.validityDays == validityDays));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_memberships),const DeepCollectionEquality().hash(_controllers),syncedAt,validityDays);
}

@override
String toString() {
    return 'SyncResponseDto(memberships: $memberships, controllers: $controllers, syncedAt: $syncedAt, validityDays: $validityDays)';
}


}

/// @nodoc
abstract mixin class _$SyncResponseDtoCopyWith<$Res> implements $SyncResponseDtoCopyWith<$Res> {
  factory _$SyncResponseDtoCopyWith(_SyncResponseDto value, $Res Function(_SyncResponseDto) _then) = __$SyncResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 List<SyncMembershipDto> memberships, List<SyncControllerDto> controllers, DateTime syncedAt, num validityDays
});




}
/// @nodoc
class __$SyncResponseDtoCopyWithImpl<$Res>
    implements _$SyncResponseDtoCopyWith<$Res> {
  __$SyncResponseDtoCopyWithImpl(this._self, this._then);

  final _SyncResponseDto _self;
  final $Res Function(_SyncResponseDto) _then;

/// Create a copy of SyncResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? memberships = null,Object? controllers = null,Object? syncedAt = null,Object? validityDays = null,}) {
  return _then(_SyncResponseDto(
memberships: null == memberships ? _self._memberships : memberships // ignore: cast_nullable_to_non_nullable
as List<SyncMembershipDto>,controllers: null == controllers ? _self._controllers : controllers // ignore: cast_nullable_to_non_nullable
as List<SyncControllerDto>,syncedAt: null == syncedAt ? _self.syncedAt : syncedAt // ignore: cast_nullable_to_non_nullable
as DateTime,validityDays: null == validityDays ? _self.validityDays : validityDays // ignore: cast_nullable_to_non_nullable
as num,
  ));
}


}

// dart format on
