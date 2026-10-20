// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Profile {

 ProfileUser get user; List<Membership> get memberships;/// How long this data lets the app open gates without internet.
 SyncValidity get validity;/// The membership chosen on this phone, if any.
 String? get activeMembershipId;/// The phone the account is bound to, once a sync brought it.
 BoundDevice? get device;
/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileCopyWith<Profile> get copyWith => _$ProfileCopyWithImpl<Profile>(this as Profile, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Profile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Profile&&(identical(other.user, _this.user) || other.user == _this.user)&&const DeepCollectionEquality().equals(other.memberships, _this.memberships)&&(identical(other.validity, _this.validity) || other.validity == _this.validity)&&(identical(other.activeMembershipId, _this.activeMembershipId) || other.activeMembershipId == _this.activeMembershipId)&&(identical(other.device, _this.device) || other.device == _this.device));
}


@override
int get hashCode {
  final _this = this as Profile;
  return Object.hash(runtimeType,_this.user,const DeepCollectionEquality().hash(_this.memberships),_this.validity,_this.activeMembershipId,_this.device);
}

@override
String toString() {
  final _this = this as Profile;
  return 'Profile(user: ${_this.user}, memberships: ${_this.memberships}, validity: ${_this.validity}, activeMembershipId: ${_this.activeMembershipId}, device: ${_this.device})';
}


}

/// @nodoc
abstract mixin class $ProfileCopyWith<$Res>  {
  factory $ProfileCopyWith(Profile value, $Res Function(Profile) _then) = _$ProfileCopyWithImpl;
@useResult
$Res call({
 ProfileUser user, List<Membership> memberships, SyncValidity validity, String? activeMembershipId, BoundDevice? device
});


$ProfileUserCopyWith<$Res> get user;$SyncValidityCopyWith<$Res> get validity;$BoundDeviceCopyWith<$Res>? get device;

}
/// @nodoc
class _$ProfileCopyWithImpl<$Res>
    implements $ProfileCopyWith<$Res> {
  _$ProfileCopyWithImpl(this._self, this._then);

  final Profile _self;
  final $Res Function(Profile) _then;

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? user = null,Object? memberships = null,Object? validity = null,Object? activeMembershipId = freezed,Object? device = freezed,}) {
  return _then(Profile(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as ProfileUser,memberships: null == memberships ? _self.memberships : memberships // ignore: cast_nullable_to_non_nullable
as List<Membership>,validity: null == validity ? _self.validity : validity // ignore: cast_nullable_to_non_nullable
as SyncValidity,activeMembershipId: freezed == activeMembershipId ? _self.activeMembershipId : activeMembershipId // ignore: cast_nullable_to_non_nullable
as String?,device: freezed == device ? _self.device : device // ignore: cast_nullable_to_non_nullable
as BoundDevice?,
  ));
}
/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileUserCopyWith<$Res> get user {
  
  return $ProfileUserCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SyncValidityCopyWith<$Res> get validity {
  
  return $SyncValidityCopyWith<$Res>(_self.validity, (value) {
    return _then(_self.copyWith(validity: value));
  });
}/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BoundDeviceCopyWith<$Res>? get device {
    if (_self.device == null) {
    return null;
  }

  return $BoundDeviceCopyWith<$Res>(_self.device!, (value) {
    return _then(_self.copyWith(device: value));
  });
}
}


/// Adds pattern-matching-related methods to [Profile].
extension ProfilePatterns on Profile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Profile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Profile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Profile value)  $default,){
final _that = this;
switch (_that) {
case _Profile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Profile value)?  $default,){
final _that = this;
switch (_that) {
case _Profile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ProfileUser user,  List<Membership> memberships,  SyncValidity validity,  String? activeMembershipId,  BoundDevice? device)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Profile() when $default != null:
return $default(_that.user,_that.memberships,_that.validity,_that.activeMembershipId,_that.device);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ProfileUser user,  List<Membership> memberships,  SyncValidity validity,  String? activeMembershipId,  BoundDevice? device)  $default,) {final _that = this;
switch (_that) {
case _Profile():
return $default(_that.user,_that.memberships,_that.validity,_that.activeMembershipId,_that.device);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ProfileUser user,  List<Membership> memberships,  SyncValidity validity,  String? activeMembershipId,  BoundDevice? device)?  $default,) {final _that = this;
switch (_that) {
case _Profile() when $default != null:
return $default(_that.user,_that.memberships,_that.validity,_that.activeMembershipId,_that.device);case _:
  return null;

}
}

}

/// @nodoc


class _Profile extends Profile {
  const _Profile({required this.user, required  List<Membership> memberships, required this.validity, this.activeMembershipId, this.device}): _memberships = memberships,super._();
  

@override final  ProfileUser user;
 final  List<Membership> _memberships;
@override List<Membership> get memberships {
  if (_memberships is EqualUnmodifiableListView) return _memberships;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_memberships);
}

/// How long this data lets the app open gates without internet.
@override final  SyncValidity validity;
/// The membership chosen on this phone, if any.
@override final  String? activeMembershipId;
/// The phone the account is bound to, once a sync brought it.
@override final  BoundDevice? device;

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfileCopyWith<_Profile> get copyWith => __$ProfileCopyWithImpl<_Profile>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Profile&&(identical(other.user, user) || other.user == user)&&const DeepCollectionEquality().equals(other.memberships, _memberships)&&(identical(other.validity, validity) || other.validity == validity)&&(identical(other.activeMembershipId, activeMembershipId) || other.activeMembershipId == activeMembershipId)&&(identical(other.device, device) || other.device == device));
}


@override
int get hashCode {
    return Object.hash(runtimeType,user,const DeepCollectionEquality().hash(_memberships),validity,activeMembershipId,device);
}

@override
String toString() {
    return 'Profile(user: $user, memberships: $memberships, validity: $validity, activeMembershipId: $activeMembershipId, device: $device)';
}


}

/// @nodoc
abstract mixin class _$ProfileCopyWith<$Res> implements $ProfileCopyWith<$Res> {
  factory _$ProfileCopyWith(_Profile value, $Res Function(_Profile) _then) = __$ProfileCopyWithImpl;
@override @useResult
$Res call({
 ProfileUser user, List<Membership> memberships, SyncValidity validity, String? activeMembershipId, BoundDevice? device
});


@override $ProfileUserCopyWith<$Res> get user;@override $SyncValidityCopyWith<$Res> get validity;@override $BoundDeviceCopyWith<$Res>? get device;

}
/// @nodoc
class __$ProfileCopyWithImpl<$Res>
    implements _$ProfileCopyWith<$Res> {
  __$ProfileCopyWithImpl(this._self, this._then);

  final _Profile _self;
  final $Res Function(_Profile) _then;

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? user = null,Object? memberships = null,Object? validity = null,Object? activeMembershipId = freezed,Object? device = freezed,}) {
  return _then(_Profile(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as ProfileUser,memberships: null == memberships ? _self._memberships : memberships // ignore: cast_nullable_to_non_nullable
as List<Membership>,validity: null == validity ? _self.validity : validity // ignore: cast_nullable_to_non_nullable
as SyncValidity,activeMembershipId: freezed == activeMembershipId ? _self.activeMembershipId : activeMembershipId // ignore: cast_nullable_to_non_nullable
as String?,device: freezed == device ? _self.device : device // ignore: cast_nullable_to_non_nullable
as BoundDevice?,
  ));
}

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileUserCopyWith<$Res> get user {
  
  return $ProfileUserCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SyncValidityCopyWith<$Res> get validity {
  
  return $SyncValidityCopyWith<$Res>(_self.validity, (value) {
    return _then(_self.copyWith(validity: value));
  });
}/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BoundDeviceCopyWith<$Res>? get device {
    if (_self.device == null) {
    return null;
  }

  return $BoundDeviceCopyWith<$Res>(_self.device!, (value) {
    return _then(_self.copyWith(device: value));
  });
}
}

/// @nodoc
mixin _$ProfileUser {

 String get id; String get fullName; String get phone;
/// Create a copy of ProfileUser
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileUserCopyWith<ProfileUser> get copyWith => _$ProfileUserCopyWithImpl<ProfileUser>(this as ProfileUser, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ProfileUser;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfileUser&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.phone, _this.phone) || other.phone == _this.phone));
}


@override
int get hashCode {
  final _this = this as ProfileUser;
  return Object.hash(runtimeType,_this.id,_this.fullName,_this.phone);
}

@override
String toString() {
  final _this = this as ProfileUser;
  return 'ProfileUser(id: ${_this.id}, fullName: ${_this.fullName}, phone: ${_this.phone})';
}


}

/// @nodoc
abstract mixin class $ProfileUserCopyWith<$Res>  {
  factory $ProfileUserCopyWith(ProfileUser value, $Res Function(ProfileUser) _then) = _$ProfileUserCopyWithImpl;
@useResult
$Res call({
 String id, String fullName, String phone
});




}
/// @nodoc
class _$ProfileUserCopyWithImpl<$Res>
    implements $ProfileUserCopyWith<$Res> {
  _$ProfileUserCopyWithImpl(this._self, this._then);

  final ProfileUser _self;
  final $Res Function(ProfileUser) _then;

/// Create a copy of ProfileUser
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? fullName = null,Object? phone = null,}) {
  return _then(ProfileUser(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ProfileUser].
extension ProfileUserPatterns on ProfileUser {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProfileUser value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProfileUser() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProfileUser value)  $default,){
final _that = this;
switch (_that) {
case _ProfileUser():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProfileUser value)?  $default,){
final _that = this;
switch (_that) {
case _ProfileUser() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String fullName,  String phone)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProfileUser() when $default != null:
return $default(_that.id,_that.fullName,_that.phone);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String fullName,  String phone)  $default,) {final _that = this;
switch (_that) {
case _ProfileUser():
return $default(_that.id,_that.fullName,_that.phone);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String fullName,  String phone)?  $default,) {final _that = this;
switch (_that) {
case _ProfileUser() when $default != null:
return $default(_that.id,_that.fullName,_that.phone);case _:
  return null;

}
}

}

/// @nodoc


class _ProfileUser extends ProfileUser {
  const _ProfileUser({required this.id, required this.fullName, required this.phone}): super._();
  

@override final  String id;
@override final  String fullName;
@override final  String phone;

/// Create a copy of ProfileUser
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfileUserCopyWith<_ProfileUser> get copyWith => __$ProfileUserCopyWithImpl<_ProfileUser>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProfileUser&&(identical(other.id, id) || other.id == id)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.phone, phone) || other.phone == phone));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,fullName,phone);
}

@override
String toString() {
    return 'ProfileUser(id: $id, fullName: $fullName, phone: $phone)';
}


}

/// @nodoc
abstract mixin class _$ProfileUserCopyWith<$Res> implements $ProfileUserCopyWith<$Res> {
  factory _$ProfileUserCopyWith(_ProfileUser value, $Res Function(_ProfileUser) _then) = __$ProfileUserCopyWithImpl;
@override @useResult
$Res call({
 String id, String fullName, String phone
});




}
/// @nodoc
class __$ProfileUserCopyWithImpl<$Res>
    implements _$ProfileUserCopyWith<$Res> {
  __$ProfileUserCopyWithImpl(this._self, this._then);

  final _ProfileUser _self;
  final $Res Function(_ProfileUser) _then;

/// Create a copy of ProfileUser
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fullName = null,Object? phone = null,}) {
  return _then(_ProfileUser(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$BoundDevice {

/// E.g. "Pixel 8"; null when the phone didn't say.
 String? get name; DateTime get boundAt;
/// Create a copy of BoundDevice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BoundDeviceCopyWith<BoundDevice> get copyWith => _$BoundDeviceCopyWithImpl<BoundDevice>(this as BoundDevice, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BoundDevice;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BoundDevice&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.boundAt, _this.boundAt) || other.boundAt == _this.boundAt));
}


@override
int get hashCode {
  final _this = this as BoundDevice;
  return Object.hash(runtimeType,_this.name,_this.boundAt);
}

@override
String toString() {
  final _this = this as BoundDevice;
  return 'BoundDevice(name: ${_this.name}, boundAt: ${_this.boundAt})';
}


}

/// @nodoc
abstract mixin class $BoundDeviceCopyWith<$Res>  {
  factory $BoundDeviceCopyWith(BoundDevice value, $Res Function(BoundDevice) _then) = _$BoundDeviceCopyWithImpl;
@useResult
$Res call({
 String? name, DateTime boundAt
});




}
/// @nodoc
class _$BoundDeviceCopyWithImpl<$Res>
    implements $BoundDeviceCopyWith<$Res> {
  _$BoundDeviceCopyWithImpl(this._self, this._then);

  final BoundDevice _self;
  final $Res Function(BoundDevice) _then;

/// Create a copy of BoundDevice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = freezed,Object? boundAt = null,}) {
  return _then(BoundDevice(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,boundAt: null == boundAt ? _self.boundAt : boundAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [BoundDevice].
extension BoundDevicePatterns on BoundDevice {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BoundDevice value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BoundDevice() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BoundDevice value)  $default,){
final _that = this;
switch (_that) {
case _BoundDevice():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BoundDevice value)?  $default,){
final _that = this;
switch (_that) {
case _BoundDevice() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? name,  DateTime boundAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BoundDevice() when $default != null:
return $default(_that.name,_that.boundAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? name,  DateTime boundAt)  $default,) {final _that = this;
switch (_that) {
case _BoundDevice():
return $default(_that.name,_that.boundAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? name,  DateTime boundAt)?  $default,) {final _that = this;
switch (_that) {
case _BoundDevice() when $default != null:
return $default(_that.name,_that.boundAt);case _:
  return null;

}
}

}

/// @nodoc


class _BoundDevice implements BoundDevice {
  const _BoundDevice({required this.name, required this.boundAt});
  

/// E.g. "Pixel 8"; null when the phone didn't say.
@override final  String? name;
@override final  DateTime boundAt;

/// Create a copy of BoundDevice
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BoundDeviceCopyWith<_BoundDevice> get copyWith => __$BoundDeviceCopyWithImpl<_BoundDevice>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BoundDevice&&(identical(other.name, name) || other.name == name)&&(identical(other.boundAt, boundAt) || other.boundAt == boundAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,boundAt);
}

@override
String toString() {
    return 'BoundDevice(name: $name, boundAt: $boundAt)';
}


}

/// @nodoc
abstract mixin class _$BoundDeviceCopyWith<$Res> implements $BoundDeviceCopyWith<$Res> {
  factory _$BoundDeviceCopyWith(_BoundDevice value, $Res Function(_BoundDevice) _then) = __$BoundDeviceCopyWithImpl;
@override @useResult
$Res call({
 String? name, DateTime boundAt
});




}
/// @nodoc
class __$BoundDeviceCopyWithImpl<$Res>
    implements _$BoundDeviceCopyWith<$Res> {
  __$BoundDeviceCopyWithImpl(this._self, this._then);

  final _BoundDevice _self;
  final $Res Function(_BoundDevice) _then;

/// Create a copy of BoundDevice
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = freezed,Object? boundAt = null,}) {
  return _then(_BoundDevice(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,boundAt: null == boundAt ? _self.boundAt : boundAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc
mixin _$Membership {

 String get id; MemberRole get role; bool get suspended; String get unitId; String get unitLabel; String get contractId; String get contractName;/// IANA zone the contract's schedules are written in.
 String get contractTimezone;/// How many members of each role the unit may have; null until a sync
/// brings them.
 MemberLimits? get limits;/// Every gate of the contract, by name, whether this member may open it
/// or not.
 List<ContractGate> get gates;/// Ways of opening restricted for the whole unit or contract, so for
/// everyone in the unit.
 Set<OpeningService> get servicesRestrictedForUnit;
/// Create a copy of Membership
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MembershipCopyWith<Membership> get copyWith => _$MembershipCopyWithImpl<Membership>(this as Membership, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Membership;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Membership&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.suspended, _this.suspended) || other.suspended == _this.suspended)&&(identical(other.unitId, _this.unitId) || other.unitId == _this.unitId)&&(identical(other.unitLabel, _this.unitLabel) || other.unitLabel == _this.unitLabel)&&(identical(other.contractId, _this.contractId) || other.contractId == _this.contractId)&&(identical(other.contractName, _this.contractName) || other.contractName == _this.contractName)&&(identical(other.contractTimezone, _this.contractTimezone) || other.contractTimezone == _this.contractTimezone)&&(identical(other.limits, _this.limits) || other.limits == _this.limits)&&const DeepCollectionEquality().equals(other.gates, _this.gates)&&const DeepCollectionEquality().equals(other.servicesRestrictedForUnit, _this.servicesRestrictedForUnit));
}


@override
int get hashCode {
  final _this = this as Membership;
  return Object.hash(runtimeType,_this.id,_this.role,_this.suspended,_this.unitId,_this.unitLabel,_this.contractId,_this.contractName,_this.contractTimezone,_this.limits,const DeepCollectionEquality().hash(_this.gates),const DeepCollectionEquality().hash(_this.servicesRestrictedForUnit));
}

@override
String toString() {
  final _this = this as Membership;
  return 'Membership(id: ${_this.id}, role: ${_this.role}, suspended: ${_this.suspended}, unitId: ${_this.unitId}, unitLabel: ${_this.unitLabel}, contractId: ${_this.contractId}, contractName: ${_this.contractName}, contractTimezone: ${_this.contractTimezone}, limits: ${_this.limits}, gates: ${_this.gates}, servicesRestrictedForUnit: ${_this.servicesRestrictedForUnit})';
}


}

/// @nodoc
abstract mixin class $MembershipCopyWith<$Res>  {
  factory $MembershipCopyWith(Membership value, $Res Function(Membership) _then) = _$MembershipCopyWithImpl;
@useResult
$Res call({
 String id, MemberRole role, bool suspended, String unitId, String unitLabel, String contractId, String contractName, String contractTimezone, MemberLimits? limits, List<ContractGate> gates, Set<OpeningService> servicesRestrictedForUnit
});


$MemberLimitsCopyWith<$Res>? get limits;

}
/// @nodoc
class _$MembershipCopyWithImpl<$Res>
    implements $MembershipCopyWith<$Res> {
  _$MembershipCopyWithImpl(this._self, this._then);

  final Membership _self;
  final $Res Function(Membership) _then;

/// Create a copy of Membership
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? role = null,Object? suspended = null,Object? unitId = null,Object? unitLabel = null,Object? contractId = null,Object? contractName = null,Object? contractTimezone = null,Object? limits = freezed,Object? gates = null,Object? servicesRestrictedForUnit = null,}) {
  return _then(Membership(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as MemberRole,suspended: null == suspended ? _self.suspended : suspended // ignore: cast_nullable_to_non_nullable
as bool,unitId: null == unitId ? _self.unitId : unitId // ignore: cast_nullable_to_non_nullable
as String,unitLabel: null == unitLabel ? _self.unitLabel : unitLabel // ignore: cast_nullable_to_non_nullable
as String,contractId: null == contractId ? _self.contractId : contractId // ignore: cast_nullable_to_non_nullable
as String,contractName: null == contractName ? _self.contractName : contractName // ignore: cast_nullable_to_non_nullable
as String,contractTimezone: null == contractTimezone ? _self.contractTimezone : contractTimezone // ignore: cast_nullable_to_non_nullable
as String,limits: freezed == limits ? _self.limits : limits // ignore: cast_nullable_to_non_nullable
as MemberLimits?,gates: null == gates ? _self.gates : gates // ignore: cast_nullable_to_non_nullable
as List<ContractGate>,servicesRestrictedForUnit: null == servicesRestrictedForUnit ? _self.servicesRestrictedForUnit : servicesRestrictedForUnit // ignore: cast_nullable_to_non_nullable
as Set<OpeningService>,
  ));
}
/// Create a copy of Membership
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MemberLimitsCopyWith<$Res>? get limits {
    if (_self.limits == null) {
    return null;
  }

  return $MemberLimitsCopyWith<$Res>(_self.limits!, (value) {
    return _then(_self.copyWith(limits: value));
  });
}
}


/// Adds pattern-matching-related methods to [Membership].
extension MembershipPatterns on Membership {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Membership value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Membership() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Membership value)  $default,){
final _that = this;
switch (_that) {
case _Membership():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Membership value)?  $default,){
final _that = this;
switch (_that) {
case _Membership() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  MemberRole role,  bool suspended,  String unitId,  String unitLabel,  String contractId,  String contractName,  String contractTimezone,  MemberLimits? limits,  List<ContractGate> gates,  Set<OpeningService> servicesRestrictedForUnit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Membership() when $default != null:
return $default(_that.id,_that.role,_that.suspended,_that.unitId,_that.unitLabel,_that.contractId,_that.contractName,_that.contractTimezone,_that.limits,_that.gates,_that.servicesRestrictedForUnit);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  MemberRole role,  bool suspended,  String unitId,  String unitLabel,  String contractId,  String contractName,  String contractTimezone,  MemberLimits? limits,  List<ContractGate> gates,  Set<OpeningService> servicesRestrictedForUnit)  $default,) {final _that = this;
switch (_that) {
case _Membership():
return $default(_that.id,_that.role,_that.suspended,_that.unitId,_that.unitLabel,_that.contractId,_that.contractName,_that.contractTimezone,_that.limits,_that.gates,_that.servicesRestrictedForUnit);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  MemberRole role,  bool suspended,  String unitId,  String unitLabel,  String contractId,  String contractName,  String contractTimezone,  MemberLimits? limits,  List<ContractGate> gates,  Set<OpeningService> servicesRestrictedForUnit)?  $default,) {final _that = this;
switch (_that) {
case _Membership() when $default != null:
return $default(_that.id,_that.role,_that.suspended,_that.unitId,_that.unitLabel,_that.contractId,_that.contractName,_that.contractTimezone,_that.limits,_that.gates,_that.servicesRestrictedForUnit);case _:
  return null;

}
}

}

/// @nodoc


class _Membership implements Membership {
  const _Membership({required this.id, required this.role, required this.suspended, required this.unitId, required this.unitLabel, required this.contractId, required this.contractName, required this.contractTimezone, this.limits,  List<ContractGate> gates = const <ContractGate>[],  Set<OpeningService> servicesRestrictedForUnit = const <OpeningService>{}}): _gates = gates,_servicesRestrictedForUnit = servicesRestrictedForUnit;
  

@override final  String id;
@override final  MemberRole role;
@override final  bool suspended;
@override final  String unitId;
@override final  String unitLabel;
@override final  String contractId;
@override final  String contractName;
/// IANA zone the contract's schedules are written in.
@override final  String contractTimezone;
/// How many members of each role the unit may have; null until a sync
/// brings them.
@override final  MemberLimits? limits;
/// Every gate of the contract, by name, whether this member may open it
/// or not.
 final  List<ContractGate> _gates;
/// Every gate of the contract, by name, whether this member may open it
/// or not.
@override@JsonKey() List<ContractGate> get gates {
  if (_gates is EqualUnmodifiableListView) return _gates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_gates);
}

/// Ways of opening restricted for the whole unit or contract, so for
/// everyone in the unit.
 final  Set<OpeningService> _servicesRestrictedForUnit;
/// Ways of opening restricted for the whole unit or contract, so for
/// everyone in the unit.
@override@JsonKey() Set<OpeningService> get servicesRestrictedForUnit {
  if (_servicesRestrictedForUnit is EqualUnmodifiableSetView) return _servicesRestrictedForUnit;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_servicesRestrictedForUnit);
}


/// Create a copy of Membership
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MembershipCopyWith<_Membership> get copyWith => __$MembershipCopyWithImpl<_Membership>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Membership&&(identical(other.id, id) || other.id == id)&&(identical(other.role, role) || other.role == role)&&(identical(other.suspended, suspended) || other.suspended == suspended)&&(identical(other.unitId, unitId) || other.unitId == unitId)&&(identical(other.unitLabel, unitLabel) || other.unitLabel == unitLabel)&&(identical(other.contractId, contractId) || other.contractId == contractId)&&(identical(other.contractName, contractName) || other.contractName == contractName)&&(identical(other.contractTimezone, contractTimezone) || other.contractTimezone == contractTimezone)&&(identical(other.limits, limits) || other.limits == limits)&&const DeepCollectionEquality().equals(other.gates, _gates)&&const DeepCollectionEquality().equals(other.servicesRestrictedForUnit, _servicesRestrictedForUnit));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,role,suspended,unitId,unitLabel,contractId,contractName,contractTimezone,limits,const DeepCollectionEquality().hash(_gates),const DeepCollectionEquality().hash(_servicesRestrictedForUnit));
}

@override
String toString() {
    return 'Membership(id: $id, role: $role, suspended: $suspended, unitId: $unitId, unitLabel: $unitLabel, contractId: $contractId, contractName: $contractName, contractTimezone: $contractTimezone, limits: $limits, gates: $gates, servicesRestrictedForUnit: $servicesRestrictedForUnit)';
}


}

/// @nodoc
abstract mixin class _$MembershipCopyWith<$Res> implements $MembershipCopyWith<$Res> {
  factory _$MembershipCopyWith(_Membership value, $Res Function(_Membership) _then) = __$MembershipCopyWithImpl;
@override @useResult
$Res call({
 String id, MemberRole role, bool suspended, String unitId, String unitLabel, String contractId, String contractName, String contractTimezone, MemberLimits? limits, List<ContractGate> gates, Set<OpeningService> servicesRestrictedForUnit
});


@override $MemberLimitsCopyWith<$Res>? get limits;

}
/// @nodoc
class __$MembershipCopyWithImpl<$Res>
    implements _$MembershipCopyWith<$Res> {
  __$MembershipCopyWithImpl(this._self, this._then);

  final _Membership _self;
  final $Res Function(_Membership) _then;

/// Create a copy of Membership
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? role = null,Object? suspended = null,Object? unitId = null,Object? unitLabel = null,Object? contractId = null,Object? contractName = null,Object? contractTimezone = null,Object? limits = freezed,Object? gates = null,Object? servicesRestrictedForUnit = null,}) {
  return _then(_Membership(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as MemberRole,suspended: null == suspended ? _self.suspended : suspended // ignore: cast_nullable_to_non_nullable
as bool,unitId: null == unitId ? _self.unitId : unitId // ignore: cast_nullable_to_non_nullable
as String,unitLabel: null == unitLabel ? _self.unitLabel : unitLabel // ignore: cast_nullable_to_non_nullable
as String,contractId: null == contractId ? _self.contractId : contractId // ignore: cast_nullable_to_non_nullable
as String,contractName: null == contractName ? _self.contractName : contractName // ignore: cast_nullable_to_non_nullable
as String,contractTimezone: null == contractTimezone ? _self.contractTimezone : contractTimezone // ignore: cast_nullable_to_non_nullable
as String,limits: freezed == limits ? _self.limits : limits // ignore: cast_nullable_to_non_nullable
as MemberLimits?,gates: null == gates ? _self._gates : gates // ignore: cast_nullable_to_non_nullable
as List<ContractGate>,servicesRestrictedForUnit: null == servicesRestrictedForUnit ? _self._servicesRestrictedForUnit : servicesRestrictedForUnit // ignore: cast_nullable_to_non_nullable
as Set<OpeningService>,
  ));
}

/// Create a copy of Membership
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MemberLimitsCopyWith<$Res>? get limits {
    if (_self.limits == null) {
    return null;
  }

  return $MemberLimitsCopyWith<$Res>(_self.limits!, (value) {
    return _then(_self.copyWith(limits: value));
  });
}
}

/// @nodoc
mixin _$ContractGate {

 String get id; String get name;/// Restricted for the whole unit or contract (only the administration
/// sets those), so for everyone in the unit.
 bool get restrictedForUnit;
/// Create a copy of ContractGate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContractGateCopyWith<ContractGate> get copyWith => _$ContractGateCopyWithImpl<ContractGate>(this as ContractGate, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ContractGate;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContractGate&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.restrictedForUnit, _this.restrictedForUnit) || other.restrictedForUnit == _this.restrictedForUnit));
}


@override
int get hashCode {
  final _this = this as ContractGate;
  return Object.hash(runtimeType,_this.id,_this.name,_this.restrictedForUnit);
}

@override
String toString() {
  final _this = this as ContractGate;
  return 'ContractGate(id: ${_this.id}, name: ${_this.name}, restrictedForUnit: ${_this.restrictedForUnit})';
}


}

/// @nodoc
abstract mixin class $ContractGateCopyWith<$Res>  {
  factory $ContractGateCopyWith(ContractGate value, $Res Function(ContractGate) _then) = _$ContractGateCopyWithImpl;
@useResult
$Res call({
 String id, String name, bool restrictedForUnit
});




}
/// @nodoc
class _$ContractGateCopyWithImpl<$Res>
    implements $ContractGateCopyWith<$Res> {
  _$ContractGateCopyWithImpl(this._self, this._then);

  final ContractGate _self;
  final $Res Function(ContractGate) _then;

/// Create a copy of ContractGate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? restrictedForUnit = null,}) {
  return _then(ContractGate(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,restrictedForUnit: null == restrictedForUnit ? _self.restrictedForUnit : restrictedForUnit // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ContractGate].
extension ContractGatePatterns on ContractGate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ContractGate value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ContractGate() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ContractGate value)  $default,){
final _that = this;
switch (_that) {
case _ContractGate():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ContractGate value)?  $default,){
final _that = this;
switch (_that) {
case _ContractGate() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  bool restrictedForUnit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ContractGate() when $default != null:
return $default(_that.id,_that.name,_that.restrictedForUnit);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  bool restrictedForUnit)  $default,) {final _that = this;
switch (_that) {
case _ContractGate():
return $default(_that.id,_that.name,_that.restrictedForUnit);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  bool restrictedForUnit)?  $default,) {final _that = this;
switch (_that) {
case _ContractGate() when $default != null:
return $default(_that.id,_that.name,_that.restrictedForUnit);case _:
  return null;

}
}

}

/// @nodoc


class _ContractGate implements ContractGate {
  const _ContractGate({required this.id, required this.name, this.restrictedForUnit = false});
  

@override final  String id;
@override final  String name;
/// Restricted for the whole unit or contract (only the administration
/// sets those), so for everyone in the unit.
@override@JsonKey() final  bool restrictedForUnit;

/// Create a copy of ContractGate
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContractGateCopyWith<_ContractGate> get copyWith => __$ContractGateCopyWithImpl<_ContractGate>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContractGate&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.restrictedForUnit, restrictedForUnit) || other.restrictedForUnit == restrictedForUnit));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,restrictedForUnit);
}

@override
String toString() {
    return 'ContractGate(id: $id, name: $name, restrictedForUnit: $restrictedForUnit)';
}


}

/// @nodoc
abstract mixin class _$ContractGateCopyWith<$Res> implements $ContractGateCopyWith<$Res> {
  factory _$ContractGateCopyWith(_ContractGate value, $Res Function(_ContractGate) _then) = __$ContractGateCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, bool restrictedForUnit
});




}
/// @nodoc
class __$ContractGateCopyWithImpl<$Res>
    implements _$ContractGateCopyWith<$Res> {
  __$ContractGateCopyWithImpl(this._self, this._then);

  final _ContractGate _self;
  final $Res Function(_ContractGate) _then;

/// Create a copy of ContractGate
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? restrictedForUnit = null,}) {
  return _then(_ContractGate(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,restrictedForUnit: null == restrictedForUnit ? _self.restrictedForUnit : restrictedForUnit // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$MemberLimits {

 int get primary; int get secondary; int get employee;
/// Create a copy of MemberLimits
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MemberLimitsCopyWith<MemberLimits> get copyWith => _$MemberLimitsCopyWithImpl<MemberLimits>(this as MemberLimits, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MemberLimits;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MemberLimits&&(identical(other.primary, _this.primary) || other.primary == _this.primary)&&(identical(other.secondary, _this.secondary) || other.secondary == _this.secondary)&&(identical(other.employee, _this.employee) || other.employee == _this.employee));
}


@override
int get hashCode {
  final _this = this as MemberLimits;
  return Object.hash(runtimeType,_this.primary,_this.secondary,_this.employee);
}

@override
String toString() {
  final _this = this as MemberLimits;
  return 'MemberLimits(primary: ${_this.primary}, secondary: ${_this.secondary}, employee: ${_this.employee})';
}


}

/// @nodoc
abstract mixin class $MemberLimitsCopyWith<$Res>  {
  factory $MemberLimitsCopyWith(MemberLimits value, $Res Function(MemberLimits) _then) = _$MemberLimitsCopyWithImpl;
@useResult
$Res call({
 int primary, int secondary, int employee
});




}
/// @nodoc
class _$MemberLimitsCopyWithImpl<$Res>
    implements $MemberLimitsCopyWith<$Res> {
  _$MemberLimitsCopyWithImpl(this._self, this._then);

  final MemberLimits _self;
  final $Res Function(MemberLimits) _then;

/// Create a copy of MemberLimits
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? primary = null,Object? secondary = null,Object? employee = null,}) {
  return _then(MemberLimits(
primary: null == primary ? _self.primary : primary // ignore: cast_nullable_to_non_nullable
as int,secondary: null == secondary ? _self.secondary : secondary // ignore: cast_nullable_to_non_nullable
as int,employee: null == employee ? _self.employee : employee // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [MemberLimits].
extension MemberLimitsPatterns on MemberLimits {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MemberLimits value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MemberLimits() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MemberLimits value)  $default,){
final _that = this;
switch (_that) {
case _MemberLimits():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MemberLimits value)?  $default,){
final _that = this;
switch (_that) {
case _MemberLimits() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int primary,  int secondary,  int employee)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MemberLimits() when $default != null:
return $default(_that.primary,_that.secondary,_that.employee);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int primary,  int secondary,  int employee)  $default,) {final _that = this;
switch (_that) {
case _MemberLimits():
return $default(_that.primary,_that.secondary,_that.employee);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int primary,  int secondary,  int employee)?  $default,) {final _that = this;
switch (_that) {
case _MemberLimits() when $default != null:
return $default(_that.primary,_that.secondary,_that.employee);case _:
  return null;

}
}

}

/// @nodoc


class _MemberLimits implements MemberLimits {
  const _MemberLimits({required this.primary, required this.secondary, required this.employee});
  

@override final  int primary;
@override final  int secondary;
@override final  int employee;

/// Create a copy of MemberLimits
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MemberLimitsCopyWith<_MemberLimits> get copyWith => __$MemberLimitsCopyWithImpl<_MemberLimits>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MemberLimits&&(identical(other.primary, primary) || other.primary == primary)&&(identical(other.secondary, secondary) || other.secondary == secondary)&&(identical(other.employee, employee) || other.employee == employee));
}


@override
int get hashCode {
    return Object.hash(runtimeType,primary,secondary,employee);
}

@override
String toString() {
    return 'MemberLimits(primary: $primary, secondary: $secondary, employee: $employee)';
}


}

/// @nodoc
abstract mixin class _$MemberLimitsCopyWith<$Res> implements $MemberLimitsCopyWith<$Res> {
  factory _$MemberLimitsCopyWith(_MemberLimits value, $Res Function(_MemberLimits) _then) = __$MemberLimitsCopyWithImpl;
@override @useResult
$Res call({
 int primary, int secondary, int employee
});




}
/// @nodoc
class __$MemberLimitsCopyWithImpl<$Res>
    implements _$MemberLimitsCopyWith<$Res> {
  __$MemberLimitsCopyWithImpl(this._self, this._then);

  final _MemberLimits _self;
  final $Res Function(_MemberLimits) _then;

/// Create a copy of MemberLimits
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? primary = null,Object? secondary = null,Object? employee = null,}) {
  return _then(_MemberLimits(
primary: null == primary ? _self.primary : primary // ignore: cast_nullable_to_non_nullable
as int,secondary: null == secondary ? _self.secondary : secondary // ignore: cast_nullable_to_non_nullable
as int,employee: null == employee ? _self.employee : employee // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
