// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'unit_member.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$UnitMember {

 String get membershipId; String get userId; String get fullName;/// E.164.
 String get phone; MemberRole get role;/// Only within [schedule]; otherwise at any time.
 bool get scheduled; List<WeeklyWindow> get schedule; bool get suspended;/// Suspended from the CMS: the app can't reactivate them.
 bool get suspendedByAdministration;
/// Create a copy of UnitMember
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnitMemberCopyWith<UnitMember> get copyWith => _$UnitMemberCopyWithImpl<UnitMember>(this as UnitMember, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as UnitMember;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UnitMember&&(identical(other.membershipId, _this.membershipId) || other.membershipId == _this.membershipId)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.scheduled, _this.scheduled) || other.scheduled == _this.scheduled)&&const DeepCollectionEquality().equals(other.schedule, _this.schedule)&&(identical(other.suspended, _this.suspended) || other.suspended == _this.suspended)&&(identical(other.suspendedByAdministration, _this.suspendedByAdministration) || other.suspendedByAdministration == _this.suspendedByAdministration));
}


@override
int get hashCode {
  final _this = this as UnitMember;
  return Object.hash(runtimeType,_this.membershipId,_this.userId,_this.fullName,_this.phone,_this.role,_this.scheduled,const DeepCollectionEquality().hash(_this.schedule),_this.suspended,_this.suspendedByAdministration);
}

@override
String toString() {
  final _this = this as UnitMember;
  return 'UnitMember(membershipId: ${_this.membershipId}, userId: ${_this.userId}, fullName: ${_this.fullName}, phone: ${_this.phone}, role: ${_this.role}, scheduled: ${_this.scheduled}, schedule: ${_this.schedule}, suspended: ${_this.suspended}, suspendedByAdministration: ${_this.suspendedByAdministration})';
}


}

/// @nodoc
abstract mixin class $UnitMemberCopyWith<$Res>  {
  factory $UnitMemberCopyWith(UnitMember value, $Res Function(UnitMember) _then) = _$UnitMemberCopyWithImpl;
@useResult
$Res call({
 String membershipId, String userId, String fullName, String phone, MemberRole role, bool scheduled, List<WeeklyWindow> schedule, bool suspended, bool suspendedByAdministration
});




}
/// @nodoc
class _$UnitMemberCopyWithImpl<$Res>
    implements $UnitMemberCopyWith<$Res> {
  _$UnitMemberCopyWithImpl(this._self, this._then);

  final UnitMember _self;
  final $Res Function(UnitMember) _then;

/// Create a copy of UnitMember
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? membershipId = null,Object? userId = null,Object? fullName = null,Object? phone = null,Object? role = null,Object? scheduled = null,Object? schedule = null,Object? suspended = null,Object? suspendedByAdministration = null,}) {
  return _then(UnitMember(
membershipId: null == membershipId ? _self.membershipId : membershipId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as MemberRole,scheduled: null == scheduled ? _self.scheduled : scheduled // ignore: cast_nullable_to_non_nullable
as bool,schedule: null == schedule ? _self.schedule : schedule // ignore: cast_nullable_to_non_nullable
as List<WeeklyWindow>,suspended: null == suspended ? _self.suspended : suspended // ignore: cast_nullable_to_non_nullable
as bool,suspendedByAdministration: null == suspendedByAdministration ? _self.suspendedByAdministration : suspendedByAdministration // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [UnitMember].
extension UnitMemberPatterns on UnitMember {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UnitMember value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UnitMember() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UnitMember value)  $default,){
final _that = this;
switch (_that) {
case _UnitMember():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UnitMember value)?  $default,){
final _that = this;
switch (_that) {
case _UnitMember() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String membershipId,  String userId,  String fullName,  String phone,  MemberRole role,  bool scheduled,  List<WeeklyWindow> schedule,  bool suspended,  bool suspendedByAdministration)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UnitMember() when $default != null:
return $default(_that.membershipId,_that.userId,_that.fullName,_that.phone,_that.role,_that.scheduled,_that.schedule,_that.suspended,_that.suspendedByAdministration);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String membershipId,  String userId,  String fullName,  String phone,  MemberRole role,  bool scheduled,  List<WeeklyWindow> schedule,  bool suspended,  bool suspendedByAdministration)  $default,) {final _that = this;
switch (_that) {
case _UnitMember():
return $default(_that.membershipId,_that.userId,_that.fullName,_that.phone,_that.role,_that.scheduled,_that.schedule,_that.suspended,_that.suspendedByAdministration);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String membershipId,  String userId,  String fullName,  String phone,  MemberRole role,  bool scheduled,  List<WeeklyWindow> schedule,  bool suspended,  bool suspendedByAdministration)?  $default,) {final _that = this;
switch (_that) {
case _UnitMember() when $default != null:
return $default(_that.membershipId,_that.userId,_that.fullName,_that.phone,_that.role,_that.scheduled,_that.schedule,_that.suspended,_that.suspendedByAdministration);case _:
  return null;

}
}

}

/// @nodoc


class _UnitMember extends UnitMember {
  const _UnitMember({required this.membershipId, required this.userId, required this.fullName, required this.phone, required this.role, required this.scheduled, required  List<WeeklyWindow> schedule, required this.suspended, required this.suspendedByAdministration}): _schedule = schedule,super._();
  

@override final  String membershipId;
@override final  String userId;
@override final  String fullName;
/// E.164.
@override final  String phone;
@override final  MemberRole role;
/// Only within [schedule]; otherwise at any time.
@override final  bool scheduled;
 final  List<WeeklyWindow> _schedule;
@override List<WeeklyWindow> get schedule {
  if (_schedule is EqualUnmodifiableListView) return _schedule;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_schedule);
}

@override final  bool suspended;
/// Suspended from the CMS: the app can't reactivate them.
@override final  bool suspendedByAdministration;

/// Create a copy of UnitMember
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UnitMemberCopyWith<_UnitMember> get copyWith => __$UnitMemberCopyWithImpl<_UnitMember>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UnitMember&&(identical(other.membershipId, membershipId) || other.membershipId == membershipId)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.role, role) || other.role == role)&&(identical(other.scheduled, scheduled) || other.scheduled == scheduled)&&const DeepCollectionEquality().equals(other.schedule, _schedule)&&(identical(other.suspended, suspended) || other.suspended == suspended)&&(identical(other.suspendedByAdministration, suspendedByAdministration) || other.suspendedByAdministration == suspendedByAdministration));
}


@override
int get hashCode {
    return Object.hash(runtimeType,membershipId,userId,fullName,phone,role,scheduled,const DeepCollectionEquality().hash(_schedule),suspended,suspendedByAdministration);
}

@override
String toString() {
    return 'UnitMember(membershipId: $membershipId, userId: $userId, fullName: $fullName, phone: $phone, role: $role, scheduled: $scheduled, schedule: $schedule, suspended: $suspended, suspendedByAdministration: $suspendedByAdministration)';
}


}

/// @nodoc
abstract mixin class _$UnitMemberCopyWith<$Res> implements $UnitMemberCopyWith<$Res> {
  factory _$UnitMemberCopyWith(_UnitMember value, $Res Function(_UnitMember) _then) = __$UnitMemberCopyWithImpl;
@override @useResult
$Res call({
 String membershipId, String userId, String fullName, String phone, MemberRole role, bool scheduled, List<WeeklyWindow> schedule, bool suspended, bool suspendedByAdministration
});




}
/// @nodoc
class __$UnitMemberCopyWithImpl<$Res>
    implements _$UnitMemberCopyWith<$Res> {
  __$UnitMemberCopyWithImpl(this._self, this._then);

  final _UnitMember _self;
  final $Res Function(_UnitMember) _then;

/// Create a copy of UnitMember
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? membershipId = null,Object? userId = null,Object? fullName = null,Object? phone = null,Object? role = null,Object? scheduled = null,Object? schedule = null,Object? suspended = null,Object? suspendedByAdministration = null,}) {
  return _then(_UnitMember(
membershipId: null == membershipId ? _self.membershipId : membershipId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as MemberRole,scheduled: null == scheduled ? _self.scheduled : scheduled // ignore: cast_nullable_to_non_nullable
as bool,schedule: null == schedule ? _self._schedule : schedule // ignore: cast_nullable_to_non_nullable
as List<WeeklyWindow>,suspended: null == suspended ? _self.suspended : suspended // ignore: cast_nullable_to_non_nullable
as bool,suspendedByAdministration: null == suspendedByAdministration ? _self.suspendedByAdministration : suspendedByAdministration // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
