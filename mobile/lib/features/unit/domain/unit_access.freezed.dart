// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'unit_access.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$UnitAccess {

 String get id;/// Who, as they were when it happened.
 String get personName;/// E.164.
 String get phone; String get gateName;/// Null for attempts recorded before the app sent it.
 AccessDirection? get direction; AccessChannel get channel; AccessResult get result;/// Null when granted, or for a reason this version doesn't know.
 AccessReason? get reason; DateTime get occurredAt;
/// Create a copy of UnitAccess
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnitAccessCopyWith<UnitAccess> get copyWith => _$UnitAccessCopyWithImpl<UnitAccess>(this as UnitAccess, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as UnitAccess;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UnitAccess&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.personName, _this.personName) || other.personName == _this.personName)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.gateName, _this.gateName) || other.gateName == _this.gateName)&&(identical(other.direction, _this.direction) || other.direction == _this.direction)&&(identical(other.channel, _this.channel) || other.channel == _this.channel)&&(identical(other.result, _this.result) || other.result == _this.result)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.occurredAt, _this.occurredAt) || other.occurredAt == _this.occurredAt));
}


@override
int get hashCode {
  final _this = this as UnitAccess;
  return Object.hash(runtimeType,_this.id,_this.personName,_this.phone,_this.gateName,_this.direction,_this.channel,_this.result,_this.reason,_this.occurredAt);
}

@override
String toString() {
  final _this = this as UnitAccess;
  return 'UnitAccess(id: ${_this.id}, personName: ${_this.personName}, phone: ${_this.phone}, gateName: ${_this.gateName}, direction: ${_this.direction}, channel: ${_this.channel}, result: ${_this.result}, reason: ${_this.reason}, occurredAt: ${_this.occurredAt})';
}


}

/// @nodoc
abstract mixin class $UnitAccessCopyWith<$Res>  {
  factory $UnitAccessCopyWith(UnitAccess value, $Res Function(UnitAccess) _then) = _$UnitAccessCopyWithImpl;
@useResult
$Res call({
 String id, String personName, String phone, String gateName, AccessDirection? direction, AccessChannel channel, AccessResult result, AccessReason? reason, DateTime occurredAt
});




}
/// @nodoc
class _$UnitAccessCopyWithImpl<$Res>
    implements $UnitAccessCopyWith<$Res> {
  _$UnitAccessCopyWithImpl(this._self, this._then);

  final UnitAccess _self;
  final $Res Function(UnitAccess) _then;

/// Create a copy of UnitAccess
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? personName = null,Object? phone = null,Object? gateName = null,Object? direction = freezed,Object? channel = null,Object? result = null,Object? reason = freezed,Object? occurredAt = null,}) {
  return _then(UnitAccess(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,personName: null == personName ? _self.personName : personName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,gateName: null == gateName ? _self.gateName : gateName // ignore: cast_nullable_to_non_nullable
as String,direction: freezed == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as AccessDirection?,channel: null == channel ? _self.channel : channel // ignore: cast_nullable_to_non_nullable
as AccessChannel,result: null == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as AccessResult,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as AccessReason?,occurredAt: null == occurredAt ? _self.occurredAt : occurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [UnitAccess].
extension UnitAccessPatterns on UnitAccess {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UnitAccess value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UnitAccess() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UnitAccess value)  $default,){
final _that = this;
switch (_that) {
case _UnitAccess():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UnitAccess value)?  $default,){
final _that = this;
switch (_that) {
case _UnitAccess() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String personName,  String phone,  String gateName,  AccessDirection? direction,  AccessChannel channel,  AccessResult result,  AccessReason? reason,  DateTime occurredAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UnitAccess() when $default != null:
return $default(_that.id,_that.personName,_that.phone,_that.gateName,_that.direction,_that.channel,_that.result,_that.reason,_that.occurredAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String personName,  String phone,  String gateName,  AccessDirection? direction,  AccessChannel channel,  AccessResult result,  AccessReason? reason,  DateTime occurredAt)  $default,) {final _that = this;
switch (_that) {
case _UnitAccess():
return $default(_that.id,_that.personName,_that.phone,_that.gateName,_that.direction,_that.channel,_that.result,_that.reason,_that.occurredAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String personName,  String phone,  String gateName,  AccessDirection? direction,  AccessChannel channel,  AccessResult result,  AccessReason? reason,  DateTime occurredAt)?  $default,) {final _that = this;
switch (_that) {
case _UnitAccess() when $default != null:
return $default(_that.id,_that.personName,_that.phone,_that.gateName,_that.direction,_that.channel,_that.result,_that.reason,_that.occurredAt);case _:
  return null;

}
}

}

/// @nodoc


class _UnitAccess implements UnitAccess {
  const _UnitAccess({required this.id, required this.personName, required this.phone, required this.gateName, required this.direction, required this.channel, required this.result, required this.reason, required this.occurredAt});
  

@override final  String id;
/// Who, as they were when it happened.
@override final  String personName;
/// E.164.
@override final  String phone;
@override final  String gateName;
/// Null for attempts recorded before the app sent it.
@override final  AccessDirection? direction;
@override final  AccessChannel channel;
@override final  AccessResult result;
/// Null when granted, or for a reason this version doesn't know.
@override final  AccessReason? reason;
@override final  DateTime occurredAt;

/// Create a copy of UnitAccess
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UnitAccessCopyWith<_UnitAccess> get copyWith => __$UnitAccessCopyWithImpl<_UnitAccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UnitAccess&&(identical(other.id, id) || other.id == id)&&(identical(other.personName, personName) || other.personName == personName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.gateName, gateName) || other.gateName == gateName)&&(identical(other.direction, direction) || other.direction == direction)&&(identical(other.channel, channel) || other.channel == channel)&&(identical(other.result, result) || other.result == result)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.occurredAt, occurredAt) || other.occurredAt == occurredAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,personName,phone,gateName,direction,channel,result,reason,occurredAt);
}

@override
String toString() {
    return 'UnitAccess(id: $id, personName: $personName, phone: $phone, gateName: $gateName, direction: $direction, channel: $channel, result: $result, reason: $reason, occurredAt: $occurredAt)';
}


}

/// @nodoc
abstract mixin class _$UnitAccessCopyWith<$Res> implements $UnitAccessCopyWith<$Res> {
  factory _$UnitAccessCopyWith(_UnitAccess value, $Res Function(_UnitAccess) _then) = __$UnitAccessCopyWithImpl;
@override @useResult
$Res call({
 String id, String personName, String phone, String gateName, AccessDirection? direction, AccessChannel channel, AccessResult result, AccessReason? reason, DateTime occurredAt
});




}
/// @nodoc
class __$UnitAccessCopyWithImpl<$Res>
    implements _$UnitAccessCopyWith<$Res> {
  __$UnitAccessCopyWithImpl(this._self, this._then);

  final _UnitAccess _self;
  final $Res Function(_UnitAccess) _then;

/// Create a copy of UnitAccess
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? personName = null,Object? phone = null,Object? gateName = null,Object? direction = freezed,Object? channel = null,Object? result = null,Object? reason = freezed,Object? occurredAt = null,}) {
  return _then(_UnitAccess(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,personName: null == personName ? _self.personName : personName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,gateName: null == gateName ? _self.gateName : gateName // ignore: cast_nullable_to_non_nullable
as String,direction: freezed == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as AccessDirection?,channel: null == channel ? _self.channel : channel // ignore: cast_nullable_to_non_nullable
as AccessChannel,result: null == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as AccessResult,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as AccessReason?,occurredAt: null == occurredAt ? _self.occurredAt : occurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc
mixin _$AccessPage {

 List<UnitAccess> get items;/// For the next page; null on the last one.
 String? get nextCursor;
/// Create a copy of AccessPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AccessPageCopyWith<AccessPage> get copyWith => _$AccessPageCopyWithImpl<AccessPage>(this as AccessPage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AccessPage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AccessPage&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.nextCursor, _this.nextCursor) || other.nextCursor == _this.nextCursor));
}


@override
int get hashCode {
  final _this = this as AccessPage;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.nextCursor);
}

@override
String toString() {
  final _this = this as AccessPage;
  return 'AccessPage(items: ${_this.items}, nextCursor: ${_this.nextCursor})';
}


}

/// @nodoc
abstract mixin class $AccessPageCopyWith<$Res>  {
  factory $AccessPageCopyWith(AccessPage value, $Res Function(AccessPage) _then) = _$AccessPageCopyWithImpl;
@useResult
$Res call({
 List<UnitAccess> items, String? nextCursor
});




}
/// @nodoc
class _$AccessPageCopyWithImpl<$Res>
    implements $AccessPageCopyWith<$Res> {
  _$AccessPageCopyWithImpl(this._self, this._then);

  final AccessPage _self;
  final $Res Function(AccessPage) _then;

/// Create a copy of AccessPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? nextCursor = freezed,}) {
  return _then(AccessPage(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<UnitAccess>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AccessPage].
extension AccessPagePatterns on AccessPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AccessPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AccessPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AccessPage value)  $default,){
final _that = this;
switch (_that) {
case _AccessPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AccessPage value)?  $default,){
final _that = this;
switch (_that) {
case _AccessPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<UnitAccess> items,  String? nextCursor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AccessPage() when $default != null:
return $default(_that.items,_that.nextCursor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<UnitAccess> items,  String? nextCursor)  $default,) {final _that = this;
switch (_that) {
case _AccessPage():
return $default(_that.items,_that.nextCursor);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<UnitAccess> items,  String? nextCursor)?  $default,) {final _that = this;
switch (_that) {
case _AccessPage() when $default != null:
return $default(_that.items,_that.nextCursor);case _:
  return null;

}
}

}

/// @nodoc


class _AccessPage implements AccessPage {
  const _AccessPage({required  List<UnitAccess> items, required this.nextCursor}): _items = items;
  

 final  List<UnitAccess> _items;
@override List<UnitAccess> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

/// For the next page; null on the last one.
@override final  String? nextCursor;

/// Create a copy of AccessPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AccessPageCopyWith<_AccessPage> get copyWith => __$AccessPageCopyWithImpl<_AccessPage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AccessPage&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),nextCursor);
}

@override
String toString() {
    return 'AccessPage(items: $items, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class _$AccessPageCopyWith<$Res> implements $AccessPageCopyWith<$Res> {
  factory _$AccessPageCopyWith(_AccessPage value, $Res Function(_AccessPage) _then) = __$AccessPageCopyWithImpl;
@override @useResult
$Res call({
 List<UnitAccess> items, String? nextCursor
});




}
/// @nodoc
class __$AccessPageCopyWithImpl<$Res>
    implements _$AccessPageCopyWith<$Res> {
  __$AccessPageCopyWithImpl(this._self, this._then);

  final _AccessPage _self;
  final $Res Function(_AccessPage) _then;

/// Create a copy of AccessPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? nextCursor = freezed,}) {
  return _then(_AccessPage(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<UnitAccess>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$AccessFilters {

 DateTime? get fromDay; DateTime? get toDay; AccessDirection? get direction; AccessResult? get result; String? get gateId;/// Name or phone; only sent from 2 characters.
 String get search;
/// Create a copy of AccessFilters
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AccessFiltersCopyWith<AccessFilters> get copyWith => _$AccessFiltersCopyWithImpl<AccessFilters>(this as AccessFilters, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AccessFilters;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AccessFilters&&(identical(other.fromDay, _this.fromDay) || other.fromDay == _this.fromDay)&&(identical(other.toDay, _this.toDay) || other.toDay == _this.toDay)&&(identical(other.direction, _this.direction) || other.direction == _this.direction)&&(identical(other.result, _this.result) || other.result == _this.result)&&(identical(other.gateId, _this.gateId) || other.gateId == _this.gateId)&&(identical(other.search, _this.search) || other.search == _this.search));
}


@override
int get hashCode {
  final _this = this as AccessFilters;
  return Object.hash(runtimeType,_this.fromDay,_this.toDay,_this.direction,_this.result,_this.gateId,_this.search);
}

@override
String toString() {
  final _this = this as AccessFilters;
  return 'AccessFilters(fromDay: ${_this.fromDay}, toDay: ${_this.toDay}, direction: ${_this.direction}, result: ${_this.result}, gateId: ${_this.gateId}, search: ${_this.search})';
}


}

/// @nodoc
abstract mixin class $AccessFiltersCopyWith<$Res>  {
  factory $AccessFiltersCopyWith(AccessFilters value, $Res Function(AccessFilters) _then) = _$AccessFiltersCopyWithImpl;
@useResult
$Res call({
 DateTime? fromDay, DateTime? toDay, AccessDirection? direction, AccessResult? result, String? gateId, String search
});




}
/// @nodoc
class _$AccessFiltersCopyWithImpl<$Res>
    implements $AccessFiltersCopyWith<$Res> {
  _$AccessFiltersCopyWithImpl(this._self, this._then);

  final AccessFilters _self;
  final $Res Function(AccessFilters) _then;

/// Create a copy of AccessFilters
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fromDay = freezed,Object? toDay = freezed,Object? direction = freezed,Object? result = freezed,Object? gateId = freezed,Object? search = null,}) {
  return _then(AccessFilters(
fromDay: freezed == fromDay ? _self.fromDay : fromDay // ignore: cast_nullable_to_non_nullable
as DateTime?,toDay: freezed == toDay ? _self.toDay : toDay // ignore: cast_nullable_to_non_nullable
as DateTime?,direction: freezed == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as AccessDirection?,result: freezed == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as AccessResult?,gateId: freezed == gateId ? _self.gateId : gateId // ignore: cast_nullable_to_non_nullable
as String?,search: null == search ? _self.search : search // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AccessFilters].
extension AccessFiltersPatterns on AccessFilters {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AccessFilters value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AccessFilters() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AccessFilters value)  $default,){
final _that = this;
switch (_that) {
case _AccessFilters():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AccessFilters value)?  $default,){
final _that = this;
switch (_that) {
case _AccessFilters() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime? fromDay,  DateTime? toDay,  AccessDirection? direction,  AccessResult? result,  String? gateId,  String search)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AccessFilters() when $default != null:
return $default(_that.fromDay,_that.toDay,_that.direction,_that.result,_that.gateId,_that.search);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime? fromDay,  DateTime? toDay,  AccessDirection? direction,  AccessResult? result,  String? gateId,  String search)  $default,) {final _that = this;
switch (_that) {
case _AccessFilters():
return $default(_that.fromDay,_that.toDay,_that.direction,_that.result,_that.gateId,_that.search);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime? fromDay,  DateTime? toDay,  AccessDirection? direction,  AccessResult? result,  String? gateId,  String search)?  $default,) {final _that = this;
switch (_that) {
case _AccessFilters() when $default != null:
return $default(_that.fromDay,_that.toDay,_that.direction,_that.result,_that.gateId,_that.search);case _:
  return null;

}
}

}

/// @nodoc


class _AccessFilters extends AccessFilters {
  const _AccessFilters({this.fromDay, this.toDay, this.direction, this.result, this.gateId, this.search = ''}): super._();
  

@override final  DateTime? fromDay;
@override final  DateTime? toDay;
@override final  AccessDirection? direction;
@override final  AccessResult? result;
@override final  String? gateId;
/// Name or phone; only sent from 2 characters.
@override@JsonKey() final  String search;

/// Create a copy of AccessFilters
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AccessFiltersCopyWith<_AccessFilters> get copyWith => __$AccessFiltersCopyWithImpl<_AccessFilters>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AccessFilters&&(identical(other.fromDay, fromDay) || other.fromDay == fromDay)&&(identical(other.toDay, toDay) || other.toDay == toDay)&&(identical(other.direction, direction) || other.direction == direction)&&(identical(other.result, result) || other.result == result)&&(identical(other.gateId, gateId) || other.gateId == gateId)&&(identical(other.search, search) || other.search == search));
}


@override
int get hashCode {
    return Object.hash(runtimeType,fromDay,toDay,direction,result,gateId,search);
}

@override
String toString() {
    return 'AccessFilters(fromDay: $fromDay, toDay: $toDay, direction: $direction, result: $result, gateId: $gateId, search: $search)';
}


}

/// @nodoc
abstract mixin class _$AccessFiltersCopyWith<$Res> implements $AccessFiltersCopyWith<$Res> {
  factory _$AccessFiltersCopyWith(_AccessFilters value, $Res Function(_AccessFilters) _then) = __$AccessFiltersCopyWithImpl;
@override @useResult
$Res call({
 DateTime? fromDay, DateTime? toDay, AccessDirection? direction, AccessResult? result, String? gateId, String search
});




}
/// @nodoc
class __$AccessFiltersCopyWithImpl<$Res>
    implements _$AccessFiltersCopyWith<$Res> {
  __$AccessFiltersCopyWithImpl(this._self, this._then);

  final _AccessFilters _self;
  final $Res Function(_AccessFilters) _then;

/// Create a copy of AccessFilters
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fromDay = freezed,Object? toDay = freezed,Object? direction = freezed,Object? result = freezed,Object? gateId = freezed,Object? search = null,}) {
  return _then(_AccessFilters(
fromDay: freezed == fromDay ? _self.fromDay : fromDay // ignore: cast_nullable_to_non_nullable
as DateTime?,toDay: freezed == toDay ? _self.toDay : toDay // ignore: cast_nullable_to_non_nullable
as DateTime?,direction: freezed == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as AccessDirection?,result: freezed == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as AccessResult?,gateId: freezed == gateId ? _self.gateId : gateId // ignore: cast_nullable_to_non_nullable
as String?,search: null == search ? _self.search : search // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
