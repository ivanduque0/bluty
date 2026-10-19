// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'add_member_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AddMemberState {

/// The phone looked up (E.164).
 String? get phone; LookupStatus get lookupStatus; PhoneLookup? get lookup; MemberRole get role;/// "Por horario"; otherwise "Siempre".
 bool get scheduled; List<WeeklyWindow> get schedule;/// Only for a phone without an account.
 String get fullName; bool get submitting;/// Why the look-up failed; kept apart from [failure] (adding), so
/// choosing the rest doesn't hide it.
 AddMemberFailure? get lookupFailure;/// Why adding failed.
 AddMemberFailure? get failure; bool get added;
/// Create a copy of AddMemberState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddMemberStateCopyWith<AddMemberState> get copyWith => _$AddMemberStateCopyWithImpl<AddMemberState>(this as AddMemberState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AddMemberState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddMemberState&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.lookupStatus, _this.lookupStatus) || other.lookupStatus == _this.lookupStatus)&&(identical(other.lookup, _this.lookup) || other.lookup == _this.lookup)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.scheduled, _this.scheduled) || other.scheduled == _this.scheduled)&&const DeepCollectionEquality().equals(other.schedule, _this.schedule)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.submitting, _this.submitting) || other.submitting == _this.submitting)&&(identical(other.lookupFailure, _this.lookupFailure) || other.lookupFailure == _this.lookupFailure)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.added, _this.added) || other.added == _this.added));
}


@override
int get hashCode {
  final _this = this as AddMemberState;
  return Object.hash(runtimeType,_this.phone,_this.lookupStatus,_this.lookup,_this.role,_this.scheduled,const DeepCollectionEquality().hash(_this.schedule),_this.fullName,_this.submitting,_this.lookupFailure,_this.failure,_this.added);
}

@override
String toString() {
  final _this = this as AddMemberState;
  return 'AddMemberState(phone: ${_this.phone}, lookupStatus: ${_this.lookupStatus}, lookup: ${_this.lookup}, role: ${_this.role}, scheduled: ${_this.scheduled}, schedule: ${_this.schedule}, fullName: ${_this.fullName}, submitting: ${_this.submitting}, lookupFailure: ${_this.lookupFailure}, failure: ${_this.failure}, added: ${_this.added})';
}


}

/// @nodoc
abstract mixin class $AddMemberStateCopyWith<$Res>  {
  factory $AddMemberStateCopyWith(AddMemberState value, $Res Function(AddMemberState) _then) = _$AddMemberStateCopyWithImpl;
@useResult
$Res call({
 String? phone, LookupStatus lookupStatus, PhoneLookup? lookup, MemberRole role, bool scheduled, List<WeeklyWindow> schedule, String fullName, bool submitting, AddMemberFailure? lookupFailure, AddMemberFailure? failure, bool added
});


$PhoneLookupCopyWith<$Res>? get lookup;

}
/// @nodoc
class _$AddMemberStateCopyWithImpl<$Res>
    implements $AddMemberStateCopyWith<$Res> {
  _$AddMemberStateCopyWithImpl(this._self, this._then);

  final AddMemberState _self;
  final $Res Function(AddMemberState) _then;

/// Create a copy of AddMemberState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phone = freezed,Object? lookupStatus = null,Object? lookup = freezed,Object? role = null,Object? scheduled = null,Object? schedule = null,Object? fullName = null,Object? submitting = null,Object? lookupFailure = freezed,Object? failure = freezed,Object? added = null,}) {
  return _then(AddMemberState(
phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,lookupStatus: null == lookupStatus ? _self.lookupStatus : lookupStatus // ignore: cast_nullable_to_non_nullable
as LookupStatus,lookup: freezed == lookup ? _self.lookup : lookup // ignore: cast_nullable_to_non_nullable
as PhoneLookup?,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as MemberRole,scheduled: null == scheduled ? _self.scheduled : scheduled // ignore: cast_nullable_to_non_nullable
as bool,schedule: null == schedule ? _self.schedule : schedule // ignore: cast_nullable_to_non_nullable
as List<WeeklyWindow>,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,submitting: null == submitting ? _self.submitting : submitting // ignore: cast_nullable_to_non_nullable
as bool,lookupFailure: freezed == lookupFailure ? _self.lookupFailure : lookupFailure // ignore: cast_nullable_to_non_nullable
as AddMemberFailure?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AddMemberFailure?,added: null == added ? _self.added : added // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of AddMemberState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PhoneLookupCopyWith<$Res>? get lookup {
    if (_self.lookup == null) {
    return null;
  }

  return $PhoneLookupCopyWith<$Res>(_self.lookup!, (value) {
    return _then(_self.copyWith(lookup: value));
  });
}
}


/// Adds pattern-matching-related methods to [AddMemberState].
extension AddMemberStatePatterns on AddMemberState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AddMemberState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AddMemberState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AddMemberState value)  $default,){
final _that = this;
switch (_that) {
case _AddMemberState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AddMemberState value)?  $default,){
final _that = this;
switch (_that) {
case _AddMemberState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? phone,  LookupStatus lookupStatus,  PhoneLookup? lookup,  MemberRole role,  bool scheduled,  List<WeeklyWindow> schedule,  String fullName,  bool submitting,  AddMemberFailure? lookupFailure,  AddMemberFailure? failure,  bool added)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AddMemberState() when $default != null:
return $default(_that.phone,_that.lookupStatus,_that.lookup,_that.role,_that.scheduled,_that.schedule,_that.fullName,_that.submitting,_that.lookupFailure,_that.failure,_that.added);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? phone,  LookupStatus lookupStatus,  PhoneLookup? lookup,  MemberRole role,  bool scheduled,  List<WeeklyWindow> schedule,  String fullName,  bool submitting,  AddMemberFailure? lookupFailure,  AddMemberFailure? failure,  bool added)  $default,) {final _that = this;
switch (_that) {
case _AddMemberState():
return $default(_that.phone,_that.lookupStatus,_that.lookup,_that.role,_that.scheduled,_that.schedule,_that.fullName,_that.submitting,_that.lookupFailure,_that.failure,_that.added);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? phone,  LookupStatus lookupStatus,  PhoneLookup? lookup,  MemberRole role,  bool scheduled,  List<WeeklyWindow> schedule,  String fullName,  bool submitting,  AddMemberFailure? lookupFailure,  AddMemberFailure? failure,  bool added)?  $default,) {final _that = this;
switch (_that) {
case _AddMemberState() when $default != null:
return $default(_that.phone,_that.lookupStatus,_that.lookup,_that.role,_that.scheduled,_that.schedule,_that.fullName,_that.submitting,_that.lookupFailure,_that.failure,_that.added);case _:
  return null;

}
}

}

/// @nodoc


class _AddMemberState extends AddMemberState {
  const _AddMemberState({this.phone, this.lookupStatus = LookupStatus.idle, this.lookup, this.role = MemberRole.secondary, this.scheduled = false,  List<WeeklyWindow> schedule = const <WeeklyWindow>[], this.fullName = '', this.submitting = false, this.lookupFailure, this.failure, this.added = false}): _schedule = schedule,super._();
  

/// The phone looked up (E.164).
@override final  String? phone;
@override@JsonKey() final  LookupStatus lookupStatus;
@override final  PhoneLookup? lookup;
@override@JsonKey() final  MemberRole role;
/// "Por horario"; otherwise "Siempre".
@override@JsonKey() final  bool scheduled;
 final  List<WeeklyWindow> _schedule;
@override@JsonKey() List<WeeklyWindow> get schedule {
  if (_schedule is EqualUnmodifiableListView) return _schedule;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_schedule);
}

/// Only for a phone without an account.
@override@JsonKey() final  String fullName;
@override@JsonKey() final  bool submitting;
/// Why the look-up failed; kept apart from [failure] (adding), so
/// choosing the rest doesn't hide it.
@override final  AddMemberFailure? lookupFailure;
/// Why adding failed.
@override final  AddMemberFailure? failure;
@override@JsonKey() final  bool added;

/// Create a copy of AddMemberState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AddMemberStateCopyWith<_AddMemberState> get copyWith => __$AddMemberStateCopyWithImpl<_AddMemberState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AddMemberState&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.lookupStatus, lookupStatus) || other.lookupStatus == lookupStatus)&&(identical(other.lookup, lookup) || other.lookup == lookup)&&(identical(other.role, role) || other.role == role)&&(identical(other.scheduled, scheduled) || other.scheduled == scheduled)&&const DeepCollectionEquality().equals(other.schedule, _schedule)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.submitting, submitting) || other.submitting == submitting)&&(identical(other.lookupFailure, lookupFailure) || other.lookupFailure == lookupFailure)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.added, added) || other.added == added));
}


@override
int get hashCode {
    return Object.hash(runtimeType,phone,lookupStatus,lookup,role,scheduled,const DeepCollectionEquality().hash(_schedule),fullName,submitting,lookupFailure,failure,added);
}

@override
String toString() {
    return 'AddMemberState(phone: $phone, lookupStatus: $lookupStatus, lookup: $lookup, role: $role, scheduled: $scheduled, schedule: $schedule, fullName: $fullName, submitting: $submitting, lookupFailure: $lookupFailure, failure: $failure, added: $added)';
}


}

/// @nodoc
abstract mixin class _$AddMemberStateCopyWith<$Res> implements $AddMemberStateCopyWith<$Res> {
  factory _$AddMemberStateCopyWith(_AddMemberState value, $Res Function(_AddMemberState) _then) = __$AddMemberStateCopyWithImpl;
@override @useResult
$Res call({
 String? phone, LookupStatus lookupStatus, PhoneLookup? lookup, MemberRole role, bool scheduled, List<WeeklyWindow> schedule, String fullName, bool submitting, AddMemberFailure? lookupFailure, AddMemberFailure? failure, bool added
});


@override $PhoneLookupCopyWith<$Res>? get lookup;

}
/// @nodoc
class __$AddMemberStateCopyWithImpl<$Res>
    implements _$AddMemberStateCopyWith<$Res> {
  __$AddMemberStateCopyWithImpl(this._self, this._then);

  final _AddMemberState _self;
  final $Res Function(_AddMemberState) _then;

/// Create a copy of AddMemberState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phone = freezed,Object? lookupStatus = null,Object? lookup = freezed,Object? role = null,Object? scheduled = null,Object? schedule = null,Object? fullName = null,Object? submitting = null,Object? lookupFailure = freezed,Object? failure = freezed,Object? added = null,}) {
  return _then(_AddMemberState(
phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,lookupStatus: null == lookupStatus ? _self.lookupStatus : lookupStatus // ignore: cast_nullable_to_non_nullable
as LookupStatus,lookup: freezed == lookup ? _self.lookup : lookup // ignore: cast_nullable_to_non_nullable
as PhoneLookup?,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as MemberRole,scheduled: null == scheduled ? _self.scheduled : scheduled // ignore: cast_nullable_to_non_nullable
as bool,schedule: null == schedule ? _self._schedule : schedule // ignore: cast_nullable_to_non_nullable
as List<WeeklyWindow>,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,submitting: null == submitting ? _self.submitting : submitting // ignore: cast_nullable_to_non_nullable
as bool,lookupFailure: freezed == lookupFailure ? _self.lookupFailure : lookupFailure // ignore: cast_nullable_to_non_nullable
as AddMemberFailure?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AddMemberFailure?,added: null == added ? _self.added : added // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of AddMemberState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PhoneLookupCopyWith<$Res>? get lookup {
    if (_self.lookup == null) {
    return null;
  }

  return $PhoneLookupCopyWith<$Res>(_self.lookup!, (value) {
    return _then(_self.copyWith(lookup: value));
  });
}
}

// dart format on
