// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'edit_member_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EditMemberState {

/// As the backend last answered.
 UnitMember get member;/// "Por horario" chosen; with no windows yet it isn't saved.
 bool get scheduled;/// The windows shown; empty and unsaved while "Por horario" has none.
 List<WeeklyWindow> get schedule; RestrictionsStatus get restrictionsStatus; MemberRestrictions get restrictions;/// A change is being saved: nothing else is sent meanwhile.
 bool get busy; EditMemberFailure? get failure;/// Something was saved: "Mi unidad" reloads on leaving.
 bool get changed; bool get removed;
/// Create a copy of EditMemberState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EditMemberStateCopyWith<EditMemberState> get copyWith => _$EditMemberStateCopyWithImpl<EditMemberState>(this as EditMemberState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EditMemberState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EditMemberState&&(identical(other.member, _this.member) || other.member == _this.member)&&(identical(other.scheduled, _this.scheduled) || other.scheduled == _this.scheduled)&&const DeepCollectionEquality().equals(other.schedule, _this.schedule)&&(identical(other.restrictionsStatus, _this.restrictionsStatus) || other.restrictionsStatus == _this.restrictionsStatus)&&(identical(other.restrictions, _this.restrictions) || other.restrictions == _this.restrictions)&&(identical(other.busy, _this.busy) || other.busy == _this.busy)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.changed, _this.changed) || other.changed == _this.changed)&&(identical(other.removed, _this.removed) || other.removed == _this.removed));
}


@override
int get hashCode {
  final _this = this as EditMemberState;
  return Object.hash(runtimeType,_this.member,_this.scheduled,const DeepCollectionEquality().hash(_this.schedule),_this.restrictionsStatus,_this.restrictions,_this.busy,_this.failure,_this.changed,_this.removed);
}

@override
String toString() {
  final _this = this as EditMemberState;
  return 'EditMemberState(member: ${_this.member}, scheduled: ${_this.scheduled}, schedule: ${_this.schedule}, restrictionsStatus: ${_this.restrictionsStatus}, restrictions: ${_this.restrictions}, busy: ${_this.busy}, failure: ${_this.failure}, changed: ${_this.changed}, removed: ${_this.removed})';
}


}

/// @nodoc
abstract mixin class $EditMemberStateCopyWith<$Res>  {
  factory $EditMemberStateCopyWith(EditMemberState value, $Res Function(EditMemberState) _then) = _$EditMemberStateCopyWithImpl;
@useResult
$Res call({
 UnitMember member, bool scheduled, List<WeeklyWindow> schedule, RestrictionsStatus restrictionsStatus, MemberRestrictions restrictions, bool busy, EditMemberFailure? failure, bool changed, bool removed
});


$UnitMemberCopyWith<$Res> get member;$MemberRestrictionsCopyWith<$Res> get restrictions;

}
/// @nodoc
class _$EditMemberStateCopyWithImpl<$Res>
    implements $EditMemberStateCopyWith<$Res> {
  _$EditMemberStateCopyWithImpl(this._self, this._then);

  final EditMemberState _self;
  final $Res Function(EditMemberState) _then;

/// Create a copy of EditMemberState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? member = null,Object? scheduled = null,Object? schedule = null,Object? restrictionsStatus = null,Object? restrictions = null,Object? busy = null,Object? failure = freezed,Object? changed = null,Object? removed = null,}) {
  return _then(EditMemberState(
member: null == member ? _self.member : member // ignore: cast_nullable_to_non_nullable
as UnitMember,scheduled: null == scheduled ? _self.scheduled : scheduled // ignore: cast_nullable_to_non_nullable
as bool,schedule: null == schedule ? _self.schedule : schedule // ignore: cast_nullable_to_non_nullable
as List<WeeklyWindow>,restrictionsStatus: null == restrictionsStatus ? _self.restrictionsStatus : restrictionsStatus // ignore: cast_nullable_to_non_nullable
as RestrictionsStatus,restrictions: null == restrictions ? _self.restrictions : restrictions // ignore: cast_nullable_to_non_nullable
as MemberRestrictions,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as EditMemberFailure?,changed: null == changed ? _self.changed : changed // ignore: cast_nullable_to_non_nullable
as bool,removed: null == removed ? _self.removed : removed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of EditMemberState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UnitMemberCopyWith<$Res> get member {
  
  return $UnitMemberCopyWith<$Res>(_self.member, (value) {
    return _then(_self.copyWith(member: value));
  });
}/// Create a copy of EditMemberState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MemberRestrictionsCopyWith<$Res> get restrictions {
  
  return $MemberRestrictionsCopyWith<$Res>(_self.restrictions, (value) {
    return _then(_self.copyWith(restrictions: value));
  });
}
}


/// Adds pattern-matching-related methods to [EditMemberState].
extension EditMemberStatePatterns on EditMemberState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EditMemberState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EditMemberState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EditMemberState value)  $default,){
final _that = this;
switch (_that) {
case _EditMemberState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EditMemberState value)?  $default,){
final _that = this;
switch (_that) {
case _EditMemberState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( UnitMember member,  bool scheduled,  List<WeeklyWindow> schedule,  RestrictionsStatus restrictionsStatus,  MemberRestrictions restrictions,  bool busy,  EditMemberFailure? failure,  bool changed,  bool removed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EditMemberState() when $default != null:
return $default(_that.member,_that.scheduled,_that.schedule,_that.restrictionsStatus,_that.restrictions,_that.busy,_that.failure,_that.changed,_that.removed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( UnitMember member,  bool scheduled,  List<WeeklyWindow> schedule,  RestrictionsStatus restrictionsStatus,  MemberRestrictions restrictions,  bool busy,  EditMemberFailure? failure,  bool changed,  bool removed)  $default,) {final _that = this;
switch (_that) {
case _EditMemberState():
return $default(_that.member,_that.scheduled,_that.schedule,_that.restrictionsStatus,_that.restrictions,_that.busy,_that.failure,_that.changed,_that.removed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( UnitMember member,  bool scheduled,  List<WeeklyWindow> schedule,  RestrictionsStatus restrictionsStatus,  MemberRestrictions restrictions,  bool busy,  EditMemberFailure? failure,  bool changed,  bool removed)?  $default,) {final _that = this;
switch (_that) {
case _EditMemberState() when $default != null:
return $default(_that.member,_that.scheduled,_that.schedule,_that.restrictionsStatus,_that.restrictions,_that.busy,_that.failure,_that.changed,_that.removed);case _:
  return null;

}
}

}

/// @nodoc


class _EditMemberState implements EditMemberState {
  const _EditMemberState({required this.member, required this.scheduled, required  List<WeeklyWindow> schedule, this.restrictionsStatus = RestrictionsStatus.loading, this.restrictions = const MemberRestrictions(), this.busy = false, this.failure, this.changed = false, this.removed = false}): _schedule = schedule;
  

/// As the backend last answered.
@override final  UnitMember member;
/// "Por horario" chosen; with no windows yet it isn't saved.
@override final  bool scheduled;
/// The windows shown; empty and unsaved while "Por horario" has none.
 final  List<WeeklyWindow> _schedule;
/// The windows shown; empty and unsaved while "Por horario" has none.
@override List<WeeklyWindow> get schedule {
  if (_schedule is EqualUnmodifiableListView) return _schedule;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_schedule);
}

@override@JsonKey() final  RestrictionsStatus restrictionsStatus;
@override@JsonKey() final  MemberRestrictions restrictions;
/// A change is being saved: nothing else is sent meanwhile.
@override@JsonKey() final  bool busy;
@override final  EditMemberFailure? failure;
/// Something was saved: "Mi unidad" reloads on leaving.
@override@JsonKey() final  bool changed;
@override@JsonKey() final  bool removed;

/// Create a copy of EditMemberState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EditMemberStateCopyWith<_EditMemberState> get copyWith => __$EditMemberStateCopyWithImpl<_EditMemberState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EditMemberState&&(identical(other.member, member) || other.member == member)&&(identical(other.scheduled, scheduled) || other.scheduled == scheduled)&&const DeepCollectionEquality().equals(other.schedule, _schedule)&&(identical(other.restrictionsStatus, restrictionsStatus) || other.restrictionsStatus == restrictionsStatus)&&(identical(other.restrictions, restrictions) || other.restrictions == restrictions)&&(identical(other.busy, busy) || other.busy == busy)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.changed, changed) || other.changed == changed)&&(identical(other.removed, removed) || other.removed == removed));
}


@override
int get hashCode {
    return Object.hash(runtimeType,member,scheduled,const DeepCollectionEquality().hash(_schedule),restrictionsStatus,restrictions,busy,failure,changed,removed);
}

@override
String toString() {
    return 'EditMemberState(member: $member, scheduled: $scheduled, schedule: $schedule, restrictionsStatus: $restrictionsStatus, restrictions: $restrictions, busy: $busy, failure: $failure, changed: $changed, removed: $removed)';
}


}

/// @nodoc
abstract mixin class _$EditMemberStateCopyWith<$Res> implements $EditMemberStateCopyWith<$Res> {
  factory _$EditMemberStateCopyWith(_EditMemberState value, $Res Function(_EditMemberState) _then) = __$EditMemberStateCopyWithImpl;
@override @useResult
$Res call({
 UnitMember member, bool scheduled, List<WeeklyWindow> schedule, RestrictionsStatus restrictionsStatus, MemberRestrictions restrictions, bool busy, EditMemberFailure? failure, bool changed, bool removed
});


@override $UnitMemberCopyWith<$Res> get member;@override $MemberRestrictionsCopyWith<$Res> get restrictions;

}
/// @nodoc
class __$EditMemberStateCopyWithImpl<$Res>
    implements _$EditMemberStateCopyWith<$Res> {
  __$EditMemberStateCopyWithImpl(this._self, this._then);

  final _EditMemberState _self;
  final $Res Function(_EditMemberState) _then;

/// Create a copy of EditMemberState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? member = null,Object? scheduled = null,Object? schedule = null,Object? restrictionsStatus = null,Object? restrictions = null,Object? busy = null,Object? failure = freezed,Object? changed = null,Object? removed = null,}) {
  return _then(_EditMemberState(
member: null == member ? _self.member : member // ignore: cast_nullable_to_non_nullable
as UnitMember,scheduled: null == scheduled ? _self.scheduled : scheduled // ignore: cast_nullable_to_non_nullable
as bool,schedule: null == schedule ? _self._schedule : schedule // ignore: cast_nullable_to_non_nullable
as List<WeeklyWindow>,restrictionsStatus: null == restrictionsStatus ? _self.restrictionsStatus : restrictionsStatus // ignore: cast_nullable_to_non_nullable
as RestrictionsStatus,restrictions: null == restrictions ? _self.restrictions : restrictions // ignore: cast_nullable_to_non_nullable
as MemberRestrictions,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as EditMemberFailure?,changed: null == changed ? _self.changed : changed // ignore: cast_nullable_to_non_nullable
as bool,removed: null == removed ? _self.removed : removed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of EditMemberState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UnitMemberCopyWith<$Res> get member {
  
  return $UnitMemberCopyWith<$Res>(_self.member, (value) {
    return _then(_self.copyWith(member: value));
  });
}/// Create a copy of EditMemberState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MemberRestrictionsCopyWith<$Res> get restrictions {
  
  return $MemberRestrictionsCopyWith<$Res>(_self.restrictions, (value) {
    return _then(_self.copyWith(restrictions: value));
  });
}
}

// dart format on
