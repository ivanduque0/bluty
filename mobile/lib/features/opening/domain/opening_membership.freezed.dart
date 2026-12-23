// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'opening_membership.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ScheduleRule {

 int get day; int get startMinute; int get endMinute;
/// Create a copy of ScheduleRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScheduleRuleCopyWith<ScheduleRule> get copyWith => _$ScheduleRuleCopyWithImpl<ScheduleRule>(this as ScheduleRule, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ScheduleRule;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScheduleRule&&(identical(other.day, _this.day) || other.day == _this.day)&&(identical(other.startMinute, _this.startMinute) || other.startMinute == _this.startMinute)&&(identical(other.endMinute, _this.endMinute) || other.endMinute == _this.endMinute));
}


@override
int get hashCode {
  final _this = this as ScheduleRule;
  return Object.hash(runtimeType,_this.day,_this.startMinute,_this.endMinute);
}

@override
String toString() {
  final _this = this as ScheduleRule;
  return 'ScheduleRule(day: ${_this.day}, startMinute: ${_this.startMinute}, endMinute: ${_this.endMinute})';
}


}

/// @nodoc
abstract mixin class $ScheduleRuleCopyWith<$Res>  {
  factory $ScheduleRuleCopyWith(ScheduleRule value, $Res Function(ScheduleRule) _then) = _$ScheduleRuleCopyWithImpl;
@useResult
$Res call({
 int day, int startMinute, int endMinute
});




}
/// @nodoc
class _$ScheduleRuleCopyWithImpl<$Res>
    implements $ScheduleRuleCopyWith<$Res> {
  _$ScheduleRuleCopyWithImpl(this._self, this._then);

  final ScheduleRule _self;
  final $Res Function(ScheduleRule) _then;

/// Create a copy of ScheduleRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? day = null,Object? startMinute = null,Object? endMinute = null,}) {
  return _then(ScheduleRule(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as int,startMinute: null == startMinute ? _self.startMinute : startMinute // ignore: cast_nullable_to_non_nullable
as int,endMinute: null == endMinute ? _self.endMinute : endMinute // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ScheduleRule].
extension ScheduleRulePatterns on ScheduleRule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScheduleRule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScheduleRule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScheduleRule value)  $default,){
final _that = this;
switch (_that) {
case _ScheduleRule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScheduleRule value)?  $default,){
final _that = this;
switch (_that) {
case _ScheduleRule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int day,  int startMinute,  int endMinute)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScheduleRule() when $default != null:
return $default(_that.day,_that.startMinute,_that.endMinute);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int day,  int startMinute,  int endMinute)  $default,) {final _that = this;
switch (_that) {
case _ScheduleRule():
return $default(_that.day,_that.startMinute,_that.endMinute);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int day,  int startMinute,  int endMinute)?  $default,) {final _that = this;
switch (_that) {
case _ScheduleRule() when $default != null:
return $default(_that.day,_that.startMinute,_that.endMinute);case _:
  return null;

}
}

}

/// @nodoc


class _ScheduleRule implements ScheduleRule {
  const _ScheduleRule({required this.day, required this.startMinute, required this.endMinute});
  

@override final  int day;
@override final  int startMinute;
@override final  int endMinute;

/// Create a copy of ScheduleRule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScheduleRuleCopyWith<_ScheduleRule> get copyWith => __$ScheduleRuleCopyWithImpl<_ScheduleRule>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScheduleRule&&(identical(other.day, day) || other.day == day)&&(identical(other.startMinute, startMinute) || other.startMinute == startMinute)&&(identical(other.endMinute, endMinute) || other.endMinute == endMinute));
}


@override
int get hashCode {
    return Object.hash(runtimeType,day,startMinute,endMinute);
}

@override
String toString() {
    return 'ScheduleRule(day: $day, startMinute: $startMinute, endMinute: $endMinute)';
}


}

/// @nodoc
abstract mixin class _$ScheduleRuleCopyWith<$Res> implements $ScheduleRuleCopyWith<$Res> {
  factory _$ScheduleRuleCopyWith(_ScheduleRule value, $Res Function(_ScheduleRule) _then) = __$ScheduleRuleCopyWithImpl;
@override @useResult
$Res call({
 int day, int startMinute, int endMinute
});




}
/// @nodoc
class __$ScheduleRuleCopyWithImpl<$Res>
    implements _$ScheduleRuleCopyWith<$Res> {
  __$ScheduleRuleCopyWithImpl(this._self, this._then);

  final _ScheduleRule _self;
  final $Res Function(_ScheduleRule) _then;

/// Create a copy of ScheduleRule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? day = null,Object? startMinute = null,Object? endMinute = null,}) {
  return _then(_ScheduleRule(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as int,startMinute: null == startMinute ? _self.startMinute : startMinute // ignore: cast_nullable_to_non_nullable
as int,endMinute: null == endMinute ? _self.endMinute : endMinute // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$GateAccess {

 String get name; bool get allowed; GateType get type;/// Set when not `allowed`.
 RestrictionLevel? get restrictedAt;
/// Create a copy of GateAccess
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GateAccessCopyWith<GateAccess> get copyWith => _$GateAccessCopyWithImpl<GateAccess>(this as GateAccess, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GateAccess;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GateAccess&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.allowed, _this.allowed) || other.allowed == _this.allowed)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.restrictedAt, _this.restrictedAt) || other.restrictedAt == _this.restrictedAt));
}


@override
int get hashCode {
  final _this = this as GateAccess;
  return Object.hash(runtimeType,_this.name,_this.allowed,_this.type,_this.restrictedAt);
}

@override
String toString() {
  final _this = this as GateAccess;
  return 'GateAccess(name: ${_this.name}, allowed: ${_this.allowed}, type: ${_this.type}, restrictedAt: ${_this.restrictedAt})';
}


}

/// @nodoc
abstract mixin class $GateAccessCopyWith<$Res>  {
  factory $GateAccessCopyWith(GateAccess value, $Res Function(GateAccess) _then) = _$GateAccessCopyWithImpl;
@useResult
$Res call({
 String name, bool allowed, GateType type, RestrictionLevel? restrictedAt
});




}
/// @nodoc
class _$GateAccessCopyWithImpl<$Res>
    implements $GateAccessCopyWith<$Res> {
  _$GateAccessCopyWithImpl(this._self, this._then);

  final GateAccess _self;
  final $Res Function(GateAccess) _then;

/// Create a copy of GateAccess
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? allowed = null,Object? type = null,Object? restrictedAt = freezed,}) {
  return _then(GateAccess(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,allowed: null == allowed ? _self.allowed : allowed // ignore: cast_nullable_to_non_nullable
as bool,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as GateType,restrictedAt: freezed == restrictedAt ? _self.restrictedAt : restrictedAt // ignore: cast_nullable_to_non_nullable
as RestrictionLevel?,
  ));
}

}


/// Adds pattern-matching-related methods to [GateAccess].
extension GateAccessPatterns on GateAccess {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GateAccess value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GateAccess() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GateAccess value)  $default,){
final _that = this;
switch (_that) {
case _GateAccess():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GateAccess value)?  $default,){
final _that = this;
switch (_that) {
case _GateAccess() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  bool allowed,  GateType type,  RestrictionLevel? restrictedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GateAccess() when $default != null:
return $default(_that.name,_that.allowed,_that.type,_that.restrictedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  bool allowed,  GateType type,  RestrictionLevel? restrictedAt)  $default,) {final _that = this;
switch (_that) {
case _GateAccess():
return $default(_that.name,_that.allowed,_that.type,_that.restrictedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  bool allowed,  GateType type,  RestrictionLevel? restrictedAt)?  $default,) {final _that = this;
switch (_that) {
case _GateAccess() when $default != null:
return $default(_that.name,_that.allowed,_that.type,_that.restrictedAt);case _:
  return null;

}
}

}

/// @nodoc


class _GateAccess implements GateAccess {
  const _GateAccess({required this.name, required this.allowed, this.type = GateType.unknown, this.restrictedAt});
  

@override final  String name;
@override final  bool allowed;
@override@JsonKey() final  GateType type;
/// Set when not `allowed`.
@override final  RestrictionLevel? restrictedAt;

/// Create a copy of GateAccess
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GateAccessCopyWith<_GateAccess> get copyWith => __$GateAccessCopyWithImpl<_GateAccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GateAccess&&(identical(other.name, name) || other.name == name)&&(identical(other.allowed, allowed) || other.allowed == allowed)&&(identical(other.type, type) || other.type == type)&&(identical(other.restrictedAt, restrictedAt) || other.restrictedAt == restrictedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,allowed,type,restrictedAt);
}

@override
String toString() {
    return 'GateAccess(name: $name, allowed: $allowed, type: $type, restrictedAt: $restrictedAt)';
}


}

/// @nodoc
abstract mixin class _$GateAccessCopyWith<$Res> implements $GateAccessCopyWith<$Res> {
  factory _$GateAccessCopyWith(_GateAccess value, $Res Function(_GateAccess) _then) = __$GateAccessCopyWithImpl;
@override @useResult
$Res call({
 String name, bool allowed, GateType type, RestrictionLevel? restrictedAt
});




}
/// @nodoc
class __$GateAccessCopyWithImpl<$Res>
    implements _$GateAccessCopyWith<$Res> {
  __$GateAccessCopyWithImpl(this._self, this._then);

  final _GateAccess _self;
  final $Res Function(_GateAccess) _then;

/// Create a copy of GateAccess
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? allowed = null,Object? type = null,Object? restrictedAt = freezed,}) {
  return _then(_GateAccess(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,allowed: null == allowed ? _self.allowed : allowed // ignore: cast_nullable_to_non_nullable
as bool,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as GateType,restrictedAt: freezed == restrictedAt ? _self.restrictedAt : restrictedAt // ignore: cast_nullable_to_non_nullable
as RestrictionLevel?,
  ));
}


}

/// @nodoc
mixin _$ServiceAccess {

 bool get allowed; RestrictionLevel? get restrictedAt;
/// Create a copy of ServiceAccess
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServiceAccessCopyWith<ServiceAccess> get copyWith => _$ServiceAccessCopyWithImpl<ServiceAccess>(this as ServiceAccess, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ServiceAccess;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServiceAccess&&(identical(other.allowed, _this.allowed) || other.allowed == _this.allowed)&&(identical(other.restrictedAt, _this.restrictedAt) || other.restrictedAt == _this.restrictedAt));
}


@override
int get hashCode {
  final _this = this as ServiceAccess;
  return Object.hash(runtimeType,_this.allowed,_this.restrictedAt);
}

@override
String toString() {
  final _this = this as ServiceAccess;
  return 'ServiceAccess(allowed: ${_this.allowed}, restrictedAt: ${_this.restrictedAt})';
}


}

/// @nodoc
abstract mixin class $ServiceAccessCopyWith<$Res>  {
  factory $ServiceAccessCopyWith(ServiceAccess value, $Res Function(ServiceAccess) _then) = _$ServiceAccessCopyWithImpl;
@useResult
$Res call({
 bool allowed, RestrictionLevel? restrictedAt
});




}
/// @nodoc
class _$ServiceAccessCopyWithImpl<$Res>
    implements $ServiceAccessCopyWith<$Res> {
  _$ServiceAccessCopyWithImpl(this._self, this._then);

  final ServiceAccess _self;
  final $Res Function(ServiceAccess) _then;

/// Create a copy of ServiceAccess
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? allowed = null,Object? restrictedAt = freezed,}) {
  return _then(ServiceAccess(
allowed: null == allowed ? _self.allowed : allowed // ignore: cast_nullable_to_non_nullable
as bool,restrictedAt: freezed == restrictedAt ? _self.restrictedAt : restrictedAt // ignore: cast_nullable_to_non_nullable
as RestrictionLevel?,
  ));
}

}


/// Adds pattern-matching-related methods to [ServiceAccess].
extension ServiceAccessPatterns on ServiceAccess {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ServiceAccess value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ServiceAccess() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ServiceAccess value)  $default,){
final _that = this;
switch (_that) {
case _ServiceAccess():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ServiceAccess value)?  $default,){
final _that = this;
switch (_that) {
case _ServiceAccess() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool allowed,  RestrictionLevel? restrictedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ServiceAccess() when $default != null:
return $default(_that.allowed,_that.restrictedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool allowed,  RestrictionLevel? restrictedAt)  $default,) {final _that = this;
switch (_that) {
case _ServiceAccess():
return $default(_that.allowed,_that.restrictedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool allowed,  RestrictionLevel? restrictedAt)?  $default,) {final _that = this;
switch (_that) {
case _ServiceAccess() when $default != null:
return $default(_that.allowed,_that.restrictedAt);case _:
  return null;

}
}

}

/// @nodoc


class _ServiceAccess implements ServiceAccess {
  const _ServiceAccess({required this.allowed, this.restrictedAt});
  

@override final  bool allowed;
@override final  RestrictionLevel? restrictedAt;

/// Create a copy of ServiceAccess
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServiceAccessCopyWith<_ServiceAccess> get copyWith => __$ServiceAccessCopyWithImpl<_ServiceAccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServiceAccess&&(identical(other.allowed, allowed) || other.allowed == allowed)&&(identical(other.restrictedAt, restrictedAt) || other.restrictedAt == restrictedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,allowed,restrictedAt);
}

@override
String toString() {
    return 'ServiceAccess(allowed: $allowed, restrictedAt: $restrictedAt)';
}


}

/// @nodoc
abstract mixin class _$ServiceAccessCopyWith<$Res> implements $ServiceAccessCopyWith<$Res> {
  factory _$ServiceAccessCopyWith(_ServiceAccess value, $Res Function(_ServiceAccess) _then) = __$ServiceAccessCopyWithImpl;
@override @useResult
$Res call({
 bool allowed, RestrictionLevel? restrictedAt
});




}
/// @nodoc
class __$ServiceAccessCopyWithImpl<$Res>
    implements _$ServiceAccessCopyWith<$Res> {
  __$ServiceAccessCopyWithImpl(this._self, this._then);

  final _ServiceAccess _self;
  final $Res Function(_ServiceAccess) _then;

/// Create a copy of ServiceAccess
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? allowed = null,Object? restrictedAt = freezed,}) {
  return _then(_ServiceAccess(
allowed: null == allowed ? _self.allowed : allowed // ignore: cast_nullable_to_non_nullable
as bool,restrictedAt: freezed == restrictedAt ? _self.restrictedAt : restrictedAt // ignore: cast_nullable_to_non_nullable
as RestrictionLevel?,
  ));
}


}

/// @nodoc
mixin _$OpeningMembership {

 String get id; String get contractId; String get contractName; String get unitId; String get unitLabel; MemberRole get role; bool get suspended; ScheduleMode get scheduleMode; List<ScheduleRule> get schedule;/// IANA, e.g. "America/Caracas".
 String get timeZone;/// Every gate of the contract, by id.
 Map<String, GateAccess> get gates; Map<OpeningService, ServiceAccess> get services;
/// Create a copy of OpeningMembership
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OpeningMembershipCopyWith<OpeningMembership> get copyWith => _$OpeningMembershipCopyWithImpl<OpeningMembership>(this as OpeningMembership, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OpeningMembership;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OpeningMembership&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.contractId, _this.contractId) || other.contractId == _this.contractId)&&(identical(other.contractName, _this.contractName) || other.contractName == _this.contractName)&&(identical(other.unitId, _this.unitId) || other.unitId == _this.unitId)&&(identical(other.unitLabel, _this.unitLabel) || other.unitLabel == _this.unitLabel)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.suspended, _this.suspended) || other.suspended == _this.suspended)&&(identical(other.scheduleMode, _this.scheduleMode) || other.scheduleMode == _this.scheduleMode)&&const DeepCollectionEquality().equals(other.schedule, _this.schedule)&&(identical(other.timeZone, _this.timeZone) || other.timeZone == _this.timeZone)&&const DeepCollectionEquality().equals(other.gates, _this.gates)&&const DeepCollectionEquality().equals(other.services, _this.services));
}


@override
int get hashCode {
  final _this = this as OpeningMembership;
  return Object.hash(runtimeType,_this.id,_this.contractId,_this.contractName,_this.unitId,_this.unitLabel,_this.role,_this.suspended,_this.scheduleMode,const DeepCollectionEquality().hash(_this.schedule),_this.timeZone,const DeepCollectionEquality().hash(_this.gates),const DeepCollectionEquality().hash(_this.services));
}

@override
String toString() {
  final _this = this as OpeningMembership;
  return 'OpeningMembership(id: ${_this.id}, contractId: ${_this.contractId}, contractName: ${_this.contractName}, unitId: ${_this.unitId}, unitLabel: ${_this.unitLabel}, role: ${_this.role}, suspended: ${_this.suspended}, scheduleMode: ${_this.scheduleMode}, schedule: ${_this.schedule}, timeZone: ${_this.timeZone}, gates: ${_this.gates}, services: ${_this.services})';
}


}

/// @nodoc
abstract mixin class $OpeningMembershipCopyWith<$Res>  {
  factory $OpeningMembershipCopyWith(OpeningMembership value, $Res Function(OpeningMembership) _then) = _$OpeningMembershipCopyWithImpl;
@useResult
$Res call({
 String id, String contractId, String contractName, String unitId, String unitLabel, MemberRole role, bool suspended, ScheduleMode scheduleMode, List<ScheduleRule> schedule, String timeZone, Map<String, GateAccess> gates, Map<OpeningService, ServiceAccess> services
});




}
/// @nodoc
class _$OpeningMembershipCopyWithImpl<$Res>
    implements $OpeningMembershipCopyWith<$Res> {
  _$OpeningMembershipCopyWithImpl(this._self, this._then);

  final OpeningMembership _self;
  final $Res Function(OpeningMembership) _then;

/// Create a copy of OpeningMembership
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? contractId = null,Object? contractName = null,Object? unitId = null,Object? unitLabel = null,Object? role = null,Object? suspended = null,Object? scheduleMode = null,Object? schedule = null,Object? timeZone = null,Object? gates = null,Object? services = null,}) {
  return _then(OpeningMembership(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,contractId: null == contractId ? _self.contractId : contractId // ignore: cast_nullable_to_non_nullable
as String,contractName: null == contractName ? _self.contractName : contractName // ignore: cast_nullable_to_non_nullable
as String,unitId: null == unitId ? _self.unitId : unitId // ignore: cast_nullable_to_non_nullable
as String,unitLabel: null == unitLabel ? _self.unitLabel : unitLabel // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as MemberRole,suspended: null == suspended ? _self.suspended : suspended // ignore: cast_nullable_to_non_nullable
as bool,scheduleMode: null == scheduleMode ? _self.scheduleMode : scheduleMode // ignore: cast_nullable_to_non_nullable
as ScheduleMode,schedule: null == schedule ? _self.schedule : schedule // ignore: cast_nullable_to_non_nullable
as List<ScheduleRule>,timeZone: null == timeZone ? _self.timeZone : timeZone // ignore: cast_nullable_to_non_nullable
as String,gates: null == gates ? _self.gates : gates // ignore: cast_nullable_to_non_nullable
as Map<String, GateAccess>,services: null == services ? _self.services : services // ignore: cast_nullable_to_non_nullable
as Map<OpeningService, ServiceAccess>,
  ));
}

}


/// Adds pattern-matching-related methods to [OpeningMembership].
extension OpeningMembershipPatterns on OpeningMembership {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OpeningMembership value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OpeningMembership() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OpeningMembership value)  $default,){
final _that = this;
switch (_that) {
case _OpeningMembership():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OpeningMembership value)?  $default,){
final _that = this;
switch (_that) {
case _OpeningMembership() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String contractId,  String contractName,  String unitId,  String unitLabel,  MemberRole role,  bool suspended,  ScheduleMode scheduleMode,  List<ScheduleRule> schedule,  String timeZone,  Map<String, GateAccess> gates,  Map<OpeningService, ServiceAccess> services)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OpeningMembership() when $default != null:
return $default(_that.id,_that.contractId,_that.contractName,_that.unitId,_that.unitLabel,_that.role,_that.suspended,_that.scheduleMode,_that.schedule,_that.timeZone,_that.gates,_that.services);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String contractId,  String contractName,  String unitId,  String unitLabel,  MemberRole role,  bool suspended,  ScheduleMode scheduleMode,  List<ScheduleRule> schedule,  String timeZone,  Map<String, GateAccess> gates,  Map<OpeningService, ServiceAccess> services)  $default,) {final _that = this;
switch (_that) {
case _OpeningMembership():
return $default(_that.id,_that.contractId,_that.contractName,_that.unitId,_that.unitLabel,_that.role,_that.suspended,_that.scheduleMode,_that.schedule,_that.timeZone,_that.gates,_that.services);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String contractId,  String contractName,  String unitId,  String unitLabel,  MemberRole role,  bool suspended,  ScheduleMode scheduleMode,  List<ScheduleRule> schedule,  String timeZone,  Map<String, GateAccess> gates,  Map<OpeningService, ServiceAccess> services)?  $default,) {final _that = this;
switch (_that) {
case _OpeningMembership() when $default != null:
return $default(_that.id,_that.contractId,_that.contractName,_that.unitId,_that.unitLabel,_that.role,_that.suspended,_that.scheduleMode,_that.schedule,_that.timeZone,_that.gates,_that.services);case _:
  return null;

}
}

}

/// @nodoc


class _OpeningMembership implements OpeningMembership {
  const _OpeningMembership({required this.id, required this.contractId, required this.contractName, required this.unitId, required this.unitLabel, required this.role, required this.suspended, required this.scheduleMode, required  List<ScheduleRule> schedule, required this.timeZone, required  Map<String, GateAccess> gates, required  Map<OpeningService, ServiceAccess> services}): _schedule = schedule,_gates = gates,_services = services;
  

@override final  String id;
@override final  String contractId;
@override final  String contractName;
@override final  String unitId;
@override final  String unitLabel;
@override final  MemberRole role;
@override final  bool suspended;
@override final  ScheduleMode scheduleMode;
 final  List<ScheduleRule> _schedule;
@override List<ScheduleRule> get schedule {
  if (_schedule is EqualUnmodifiableListView) return _schedule;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_schedule);
}

/// IANA, e.g. "America/Caracas".
@override final  String timeZone;
/// Every gate of the contract, by id.
 final  Map<String, GateAccess> _gates;
/// Every gate of the contract, by id.
@override Map<String, GateAccess> get gates {
  if (_gates is EqualUnmodifiableMapView) return _gates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_gates);
}

 final  Map<OpeningService, ServiceAccess> _services;
@override Map<OpeningService, ServiceAccess> get services {
  if (_services is EqualUnmodifiableMapView) return _services;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_services);
}


/// Create a copy of OpeningMembership
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OpeningMembershipCopyWith<_OpeningMembership> get copyWith => __$OpeningMembershipCopyWithImpl<_OpeningMembership>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OpeningMembership&&(identical(other.id, id) || other.id == id)&&(identical(other.contractId, contractId) || other.contractId == contractId)&&(identical(other.contractName, contractName) || other.contractName == contractName)&&(identical(other.unitId, unitId) || other.unitId == unitId)&&(identical(other.unitLabel, unitLabel) || other.unitLabel == unitLabel)&&(identical(other.role, role) || other.role == role)&&(identical(other.suspended, suspended) || other.suspended == suspended)&&(identical(other.scheduleMode, scheduleMode) || other.scheduleMode == scheduleMode)&&const DeepCollectionEquality().equals(other.schedule, _schedule)&&(identical(other.timeZone, timeZone) || other.timeZone == timeZone)&&const DeepCollectionEquality().equals(other.gates, _gates)&&const DeepCollectionEquality().equals(other.services, _services));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,contractId,contractName,unitId,unitLabel,role,suspended,scheduleMode,const DeepCollectionEquality().hash(_schedule),timeZone,const DeepCollectionEquality().hash(_gates),const DeepCollectionEquality().hash(_services));
}

@override
String toString() {
    return 'OpeningMembership(id: $id, contractId: $contractId, contractName: $contractName, unitId: $unitId, unitLabel: $unitLabel, role: $role, suspended: $suspended, scheduleMode: $scheduleMode, schedule: $schedule, timeZone: $timeZone, gates: $gates, services: $services)';
}


}

/// @nodoc
abstract mixin class _$OpeningMembershipCopyWith<$Res> implements $OpeningMembershipCopyWith<$Res> {
  factory _$OpeningMembershipCopyWith(_OpeningMembership value, $Res Function(_OpeningMembership) _then) = __$OpeningMembershipCopyWithImpl;
@override @useResult
$Res call({
 String id, String contractId, String contractName, String unitId, String unitLabel, MemberRole role, bool suspended, ScheduleMode scheduleMode, List<ScheduleRule> schedule, String timeZone, Map<String, GateAccess> gates, Map<OpeningService, ServiceAccess> services
});




}
/// @nodoc
class __$OpeningMembershipCopyWithImpl<$Res>
    implements _$OpeningMembershipCopyWith<$Res> {
  __$OpeningMembershipCopyWithImpl(this._self, this._then);

  final _OpeningMembership _self;
  final $Res Function(_OpeningMembership) _then;

/// Create a copy of OpeningMembership
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? contractId = null,Object? contractName = null,Object? unitId = null,Object? unitLabel = null,Object? role = null,Object? suspended = null,Object? scheduleMode = null,Object? schedule = null,Object? timeZone = null,Object? gates = null,Object? services = null,}) {
  return _then(_OpeningMembership(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,contractId: null == contractId ? _self.contractId : contractId // ignore: cast_nullable_to_non_nullable
as String,contractName: null == contractName ? _self.contractName : contractName // ignore: cast_nullable_to_non_nullable
as String,unitId: null == unitId ? _self.unitId : unitId // ignore: cast_nullable_to_non_nullable
as String,unitLabel: null == unitLabel ? _self.unitLabel : unitLabel // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as MemberRole,suspended: null == suspended ? _self.suspended : suspended // ignore: cast_nullable_to_non_nullable
as bool,scheduleMode: null == scheduleMode ? _self.scheduleMode : scheduleMode // ignore: cast_nullable_to_non_nullable
as ScheduleMode,schedule: null == schedule ? _self._schedule : schedule // ignore: cast_nullable_to_non_nullable
as List<ScheduleRule>,timeZone: null == timeZone ? _self.timeZone : timeZone // ignore: cast_nullable_to_non_nullable
as String,gates: null == gates ? _self._gates : gates // ignore: cast_nullable_to_non_nullable
as Map<String, GateAccess>,services: null == services ? _self._services : services // ignore: cast_nullable_to_non_nullable
as Map<OpeningService, ServiceAccess>,
  ));
}


}

// dart format on
