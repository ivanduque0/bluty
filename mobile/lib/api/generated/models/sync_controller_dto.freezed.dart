// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sync_controller_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SyncControllerDto {

 String get id; String get contractId;/// As the CMS shows it: the app titles the gates found nearby with it.
 String get name;/// Name to look for when scanning BLE.
 String get bleName;/// Key for the BLE challenge–response (ADR-0004). Store it in secure storage (Keychain /.
/// Keystore) and wipe it on logout or DEVICE_MISMATCH.
 String get secret;/// Gates this controller can open.
 List<String> get gateIds;
/// Create a copy of SyncControllerDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncControllerDtoCopyWith<SyncControllerDto> get copyWith => _$SyncControllerDtoCopyWithImpl<SyncControllerDto>(this as SyncControllerDto, _$identity);

  /// Serializes this SyncControllerDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SyncControllerDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncControllerDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.contractId, _this.contractId) || other.contractId == _this.contractId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.bleName, _this.bleName) || other.bleName == _this.bleName)&&(identical(other.secret, _this.secret) || other.secret == _this.secret)&&const DeepCollectionEquality().equals(other.gateIds, _this.gateIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SyncControllerDto;
  return Object.hash(runtimeType,_this.id,_this.contractId,_this.name,_this.bleName,_this.secret,const DeepCollectionEquality().hash(_this.gateIds));
}

@override
String toString() {
  final _this = this as SyncControllerDto;
  return 'SyncControllerDto(id: ${_this.id}, contractId: ${_this.contractId}, name: ${_this.name}, bleName: ${_this.bleName}, secret: ${_this.secret}, gateIds: ${_this.gateIds})';
}


}

/// @nodoc
abstract mixin class $SyncControllerDtoCopyWith<$Res>  {
  factory $SyncControllerDtoCopyWith(SyncControllerDto value, $Res Function(SyncControllerDto) _then) = _$SyncControllerDtoCopyWithImpl;
@useResult
$Res call({
 String id, String contractId, String name, String bleName, String secret, List<String> gateIds
});




}
/// @nodoc
class _$SyncControllerDtoCopyWithImpl<$Res>
    implements $SyncControllerDtoCopyWith<$Res> {
  _$SyncControllerDtoCopyWithImpl(this._self, this._then);

  final SyncControllerDto _self;
  final $Res Function(SyncControllerDto) _then;

/// Create a copy of SyncControllerDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? contractId = null,Object? name = null,Object? bleName = null,Object? secret = null,Object? gateIds = null,}) {
  return _then(SyncControllerDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,contractId: null == contractId ? _self.contractId : contractId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,bleName: null == bleName ? _self.bleName : bleName // ignore: cast_nullable_to_non_nullable
as String,secret: null == secret ? _self.secret : secret // ignore: cast_nullable_to_non_nullable
as String,gateIds: null == gateIds ? _self.gateIds : gateIds // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [SyncControllerDto].
extension SyncControllerDtoPatterns on SyncControllerDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SyncControllerDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SyncControllerDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SyncControllerDto value)  $default,){
final _that = this;
switch (_that) {
case _SyncControllerDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SyncControllerDto value)?  $default,){
final _that = this;
switch (_that) {
case _SyncControllerDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String contractId,  String name,  String bleName,  String secret,  List<String> gateIds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SyncControllerDto() when $default != null:
return $default(_that.id,_that.contractId,_that.name,_that.bleName,_that.secret,_that.gateIds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String contractId,  String name,  String bleName,  String secret,  List<String> gateIds)  $default,) {final _that = this;
switch (_that) {
case _SyncControllerDto():
return $default(_that.id,_that.contractId,_that.name,_that.bleName,_that.secret,_that.gateIds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String contractId,  String name,  String bleName,  String secret,  List<String> gateIds)?  $default,) {final _that = this;
switch (_that) {
case _SyncControllerDto() when $default != null:
return $default(_that.id,_that.contractId,_that.name,_that.bleName,_that.secret,_that.gateIds);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SyncControllerDto implements SyncControllerDto {
  const _SyncControllerDto({required this.id, required this.contractId, required this.name, required this.bleName, required this.secret, required  List<String> gateIds}): _gateIds = gateIds;
  factory _SyncControllerDto.fromJson(Map<String, dynamic> json) => _$SyncControllerDtoFromJson(json);

@override final  String id;
@override final  String contractId;
/// As the CMS shows it: the app titles the gates found nearby with it.
@override final  String name;
/// Name to look for when scanning BLE.
@override final  String bleName;
/// Key for the BLE challenge–response (ADR-0004). Store it in secure storage (Keychain /.
/// Keystore) and wipe it on logout or DEVICE_MISMATCH.
@override final  String secret;
/// Gates this controller can open.
 final  List<String> _gateIds;
/// Gates this controller can open.
@override List<String> get gateIds {
  if (_gateIds is EqualUnmodifiableListView) return _gateIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_gateIds);
}


/// Create a copy of SyncControllerDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SyncControllerDtoCopyWith<_SyncControllerDto> get copyWith => __$SyncControllerDtoCopyWithImpl<_SyncControllerDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SyncControllerDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SyncControllerDto&&(identical(other.id, id) || other.id == id)&&(identical(other.contractId, contractId) || other.contractId == contractId)&&(identical(other.name, name) || other.name == name)&&(identical(other.bleName, bleName) || other.bleName == bleName)&&(identical(other.secret, secret) || other.secret == secret)&&const DeepCollectionEquality().equals(other.gateIds, _gateIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,contractId,name,bleName,secret,const DeepCollectionEquality().hash(_gateIds));
}

@override
String toString() {
    return 'SyncControllerDto(id: $id, contractId: $contractId, name: $name, bleName: $bleName, secret: $secret, gateIds: $gateIds)';
}


}

/// @nodoc
abstract mixin class _$SyncControllerDtoCopyWith<$Res> implements $SyncControllerDtoCopyWith<$Res> {
  factory _$SyncControllerDtoCopyWith(_SyncControllerDto value, $Res Function(_SyncControllerDto) _then) = __$SyncControllerDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String contractId, String name, String bleName, String secret, List<String> gateIds
});




}
/// @nodoc
class __$SyncControllerDtoCopyWithImpl<$Res>
    implements _$SyncControllerDtoCopyWith<$Res> {
  __$SyncControllerDtoCopyWithImpl(this._self, this._then);

  final _SyncControllerDto _self;
  final $Res Function(_SyncControllerDto) _then;

/// Create a copy of SyncControllerDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? contractId = null,Object? name = null,Object? bleName = null,Object? secret = null,Object? gateIds = null,}) {
  return _then(_SyncControllerDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,contractId: null == contractId ? _self.contractId : contractId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,bleName: null == bleName ? _self.bleName : bleName // ignore: cast_nullable_to_non_nullable
as String,secret: null == secret ? _self.secret : secret // ignore: cast_nullable_to_non_nullable
as String,gateIds: null == gateIds ? _self._gateIds : gateIds // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
