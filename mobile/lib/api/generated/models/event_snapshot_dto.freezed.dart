// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event_snapshot_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EventSnapshotDto {

 String get userFullName; String get userPhone; String get unitLabel; String get contractName; String get gateName;
/// Create a copy of EventSnapshotDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventSnapshotDtoCopyWith<EventSnapshotDto> get copyWith => _$EventSnapshotDtoCopyWithImpl<EventSnapshotDto>(this as EventSnapshotDto, _$identity);

  /// Serializes this EventSnapshotDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as EventSnapshotDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventSnapshotDto&&(identical(other.userFullName, _this.userFullName) || other.userFullName == _this.userFullName)&&(identical(other.userPhone, _this.userPhone) || other.userPhone == _this.userPhone)&&(identical(other.unitLabel, _this.unitLabel) || other.unitLabel == _this.unitLabel)&&(identical(other.contractName, _this.contractName) || other.contractName == _this.contractName)&&(identical(other.gateName, _this.gateName) || other.gateName == _this.gateName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as EventSnapshotDto;
  return Object.hash(runtimeType,_this.userFullName,_this.userPhone,_this.unitLabel,_this.contractName,_this.gateName);
}

@override
String toString() {
  final _this = this as EventSnapshotDto;
  return 'EventSnapshotDto(userFullName: ${_this.userFullName}, userPhone: ${_this.userPhone}, unitLabel: ${_this.unitLabel}, contractName: ${_this.contractName}, gateName: ${_this.gateName})';
}


}

/// @nodoc
abstract mixin class $EventSnapshotDtoCopyWith<$Res>  {
  factory $EventSnapshotDtoCopyWith(EventSnapshotDto value, $Res Function(EventSnapshotDto) _then) = _$EventSnapshotDtoCopyWithImpl;
@useResult
$Res call({
 String userFullName, String userPhone, String unitLabel, String contractName, String gateName
});




}
/// @nodoc
class _$EventSnapshotDtoCopyWithImpl<$Res>
    implements $EventSnapshotDtoCopyWith<$Res> {
  _$EventSnapshotDtoCopyWithImpl(this._self, this._then);

  final EventSnapshotDto _self;
  final $Res Function(EventSnapshotDto) _then;

/// Create a copy of EventSnapshotDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userFullName = null,Object? userPhone = null,Object? unitLabel = null,Object? contractName = null,Object? gateName = null,}) {
  return _then(EventSnapshotDto(
userFullName: null == userFullName ? _self.userFullName : userFullName // ignore: cast_nullable_to_non_nullable
as String,userPhone: null == userPhone ? _self.userPhone : userPhone // ignore: cast_nullable_to_non_nullable
as String,unitLabel: null == unitLabel ? _self.unitLabel : unitLabel // ignore: cast_nullable_to_non_nullable
as String,contractName: null == contractName ? _self.contractName : contractName // ignore: cast_nullable_to_non_nullable
as String,gateName: null == gateName ? _self.gateName : gateName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [EventSnapshotDto].
extension EventSnapshotDtoPatterns on EventSnapshotDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EventSnapshotDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EventSnapshotDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EventSnapshotDto value)  $default,){
final _that = this;
switch (_that) {
case _EventSnapshotDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EventSnapshotDto value)?  $default,){
final _that = this;
switch (_that) {
case _EventSnapshotDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userFullName,  String userPhone,  String unitLabel,  String contractName,  String gateName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EventSnapshotDto() when $default != null:
return $default(_that.userFullName,_that.userPhone,_that.unitLabel,_that.contractName,_that.gateName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userFullName,  String userPhone,  String unitLabel,  String contractName,  String gateName)  $default,) {final _that = this;
switch (_that) {
case _EventSnapshotDto():
return $default(_that.userFullName,_that.userPhone,_that.unitLabel,_that.contractName,_that.gateName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userFullName,  String userPhone,  String unitLabel,  String contractName,  String gateName)?  $default,) {final _that = this;
switch (_that) {
case _EventSnapshotDto() when $default != null:
return $default(_that.userFullName,_that.userPhone,_that.unitLabel,_that.contractName,_that.gateName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EventSnapshotDto implements EventSnapshotDto {
  const _EventSnapshotDto({required this.userFullName, required this.userPhone, required this.unitLabel, required this.contractName, required this.gateName});
  factory _EventSnapshotDto.fromJson(Map<String, dynamic> json) => _$EventSnapshotDtoFromJson(json);

@override final  String userFullName;
@override final  String userPhone;
@override final  String unitLabel;
@override final  String contractName;
@override final  String gateName;

/// Create a copy of EventSnapshotDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventSnapshotDtoCopyWith<_EventSnapshotDto> get copyWith => __$EventSnapshotDtoCopyWithImpl<_EventSnapshotDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EventSnapshotDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventSnapshotDto&&(identical(other.userFullName, userFullName) || other.userFullName == userFullName)&&(identical(other.userPhone, userPhone) || other.userPhone == userPhone)&&(identical(other.unitLabel, unitLabel) || other.unitLabel == unitLabel)&&(identical(other.contractName, contractName) || other.contractName == contractName)&&(identical(other.gateName, gateName) || other.gateName == gateName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,userFullName,userPhone,unitLabel,contractName,gateName);
}

@override
String toString() {
    return 'EventSnapshotDto(userFullName: $userFullName, userPhone: $userPhone, unitLabel: $unitLabel, contractName: $contractName, gateName: $gateName)';
}


}

/// @nodoc
abstract mixin class _$EventSnapshotDtoCopyWith<$Res> implements $EventSnapshotDtoCopyWith<$Res> {
  factory _$EventSnapshotDtoCopyWith(_EventSnapshotDto value, $Res Function(_EventSnapshotDto) _then) = __$EventSnapshotDtoCopyWithImpl;
@override @useResult
$Res call({
 String userFullName, String userPhone, String unitLabel, String contractName, String gateName
});




}
/// @nodoc
class __$EventSnapshotDtoCopyWithImpl<$Res>
    implements _$EventSnapshotDtoCopyWith<$Res> {
  __$EventSnapshotDtoCopyWithImpl(this._self, this._then);

  final _EventSnapshotDto _self;
  final $Res Function(_EventSnapshotDto) _then;

/// Create a copy of EventSnapshotDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userFullName = null,Object? userPhone = null,Object? unitLabel = null,Object? contractName = null,Object? gateName = null,}) {
  return _then(_EventSnapshotDto(
userFullName: null == userFullName ? _self.userFullName : userFullName // ignore: cast_nullable_to_non_nullable
as String,userPhone: null == userPhone ? _self.userPhone : userPhone // ignore: cast_nullable_to_non_nullable
as String,unitLabel: null == unitLabel ? _self.unitLabel : unitLabel // ignore: cast_nullable_to_non_nullable
as String,contractName: null == contractName ? _self.contractName : contractName // ignore: cast_nullable_to_non_nullable
as String,gateName: null == gateName ? _self.gateName : gateName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
