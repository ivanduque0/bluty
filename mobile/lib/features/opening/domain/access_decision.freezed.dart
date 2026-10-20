// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'access_decision.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NextOpening {

 int get daysAhead; int get minute;
/// Create a copy of NextOpening
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NextOpeningCopyWith<NextOpening> get copyWith => _$NextOpeningCopyWithImpl<NextOpening>(this as NextOpening, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NextOpening;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NextOpening&&(identical(other.daysAhead, _this.daysAhead) || other.daysAhead == _this.daysAhead)&&(identical(other.minute, _this.minute) || other.minute == _this.minute));
}


@override
int get hashCode {
  final _this = this as NextOpening;
  return Object.hash(runtimeType,_this.daysAhead,_this.minute);
}

@override
String toString() {
  final _this = this as NextOpening;
  return 'NextOpening(daysAhead: ${_this.daysAhead}, minute: ${_this.minute})';
}


}

/// @nodoc
abstract mixin class $NextOpeningCopyWith<$Res>  {
  factory $NextOpeningCopyWith(NextOpening value, $Res Function(NextOpening) _then) = _$NextOpeningCopyWithImpl;
@useResult
$Res call({
 int daysAhead, int minute
});




}
/// @nodoc
class _$NextOpeningCopyWithImpl<$Res>
    implements $NextOpeningCopyWith<$Res> {
  _$NextOpeningCopyWithImpl(this._self, this._then);

  final NextOpening _self;
  final $Res Function(NextOpening) _then;

/// Create a copy of NextOpening
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? daysAhead = null,Object? minute = null,}) {
  return _then(NextOpening(
daysAhead: null == daysAhead ? _self.daysAhead : daysAhead // ignore: cast_nullable_to_non_nullable
as int,minute: null == minute ? _self.minute : minute // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [NextOpening].
extension NextOpeningPatterns on NextOpening {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NextOpening value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NextOpening() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NextOpening value)  $default,){
final _that = this;
switch (_that) {
case _NextOpening():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NextOpening value)?  $default,){
final _that = this;
switch (_that) {
case _NextOpening() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int daysAhead,  int minute)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NextOpening() when $default != null:
return $default(_that.daysAhead,_that.minute);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int daysAhead,  int minute)  $default,) {final _that = this;
switch (_that) {
case _NextOpening():
return $default(_that.daysAhead,_that.minute);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int daysAhead,  int minute)?  $default,) {final _that = this;
switch (_that) {
case _NextOpening() when $default != null:
return $default(_that.daysAhead,_that.minute);case _:
  return null;

}
}

}

/// @nodoc


class _NextOpening implements NextOpening {
  const _NextOpening({required this.daysAhead, required this.minute});
  

@override final  int daysAhead;
@override final  int minute;

/// Create a copy of NextOpening
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NextOpeningCopyWith<_NextOpening> get copyWith => __$NextOpeningCopyWithImpl<_NextOpening>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NextOpening&&(identical(other.daysAhead, daysAhead) || other.daysAhead == daysAhead)&&(identical(other.minute, minute) || other.minute == minute));
}


@override
int get hashCode {
    return Object.hash(runtimeType,daysAhead,minute);
}

@override
String toString() {
    return 'NextOpening(daysAhead: $daysAhead, minute: $minute)';
}


}

/// @nodoc
abstract mixin class _$NextOpeningCopyWith<$Res> implements $NextOpeningCopyWith<$Res> {
  factory _$NextOpeningCopyWith(_NextOpening value, $Res Function(_NextOpening) _then) = __$NextOpeningCopyWithImpl;
@override @useResult
$Res call({
 int daysAhead, int minute
});




}
/// @nodoc
class __$NextOpeningCopyWithImpl<$Res>
    implements _$NextOpeningCopyWith<$Res> {
  __$NextOpeningCopyWithImpl(this._self, this._then);

  final _NextOpening _self;
  final $Res Function(_NextOpening) _then;

/// Create a copy of NextOpening
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? daysAhead = null,Object? minute = null,}) {
  return _then(_NextOpening(
daysAhead: null == daysAhead ? _self.daysAhead : daysAhead // ignore: cast_nullable_to_non_nullable
as int,minute: null == minute ? _self.minute : minute // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$AccessDecision {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AccessDecision);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AccessDecision()';
}


}

/// @nodoc
class $AccessDecisionCopyWith<$Res>  {
$AccessDecisionCopyWith(AccessDecision _, $Res Function(AccessDecision) __);
}


/// Adds pattern-matching-related methods to [AccessDecision].
extension AccessDecisionPatterns on AccessDecision {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AccessGranted value)?  granted,TResult Function( AccessDenied value)?  denied,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AccessGranted() when granted != null:
return granted(_that);case AccessDenied() when denied != null:
return denied(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AccessGranted value)  granted,required TResult Function( AccessDenied value)  denied,}){
final _that = this;
switch (_that) {
case AccessGranted():
return granted(_that);case AccessDenied():
return denied(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AccessGranted value)?  granted,TResult? Function( AccessDenied value)?  denied,}){
final _that = this;
switch (_that) {
case AccessGranted() when granted != null:
return granted(_that);case AccessDenied() when denied != null:
return denied(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  granted,TResult Function( DenialReason reason,  RestrictionLevel? level,  NextOpening? nextOpening)?  denied,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AccessGranted() when granted != null:
return granted();case AccessDenied() when denied != null:
return denied(_that.reason,_that.level,_that.nextOpening);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  granted,required TResult Function( DenialReason reason,  RestrictionLevel? level,  NextOpening? nextOpening)  denied,}) {final _that = this;
switch (_that) {
case AccessGranted():
return granted();case AccessDenied():
return denied(_that.reason,_that.level,_that.nextOpening);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  granted,TResult? Function( DenialReason reason,  RestrictionLevel? level,  NextOpening? nextOpening)?  denied,}) {final _that = this;
switch (_that) {
case AccessGranted() when granted != null:
return granted();case AccessDenied() when denied != null:
return denied(_that.reason,_that.level,_that.nextOpening);case _:
  return null;

}
}

}

/// @nodoc


class AccessGranted implements AccessDecision {
  const AccessGranted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AccessGranted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AccessDecision.granted()';
}


}




/// @nodoc


class AccessDenied implements AccessDecision {
  const AccessDenied(this.reason, {this.level, this.nextOpening});
  

 final  DenialReason reason;
/// Where the restriction was set, for `serviceRestricted` and
/// `gateRestricted`.
 final  RestrictionLevel? level;
/// For `outsideSchedule`; null without any window.
 final  NextOpening? nextOpening;

/// Create a copy of AccessDecision
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AccessDeniedCopyWith<AccessDenied> get copyWith => _$AccessDeniedCopyWithImpl<AccessDenied>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AccessDenied&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.level, level) || other.level == level)&&(identical(other.nextOpening, nextOpening) || other.nextOpening == nextOpening));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reason,level,nextOpening);
}

@override
String toString() {
    return 'AccessDecision.denied(reason: $reason, level: $level, nextOpening: $nextOpening)';
}


}

/// @nodoc
abstract mixin class $AccessDeniedCopyWith<$Res> implements $AccessDecisionCopyWith<$Res> {
  factory $AccessDeniedCopyWith(AccessDenied value, $Res Function(AccessDenied) _then) = _$AccessDeniedCopyWithImpl;
@useResult
$Res call({
 DenialReason reason, RestrictionLevel? level, NextOpening? nextOpening
});


$NextOpeningCopyWith<$Res>? get nextOpening;

}
/// @nodoc
class _$AccessDeniedCopyWithImpl<$Res>
    implements $AccessDeniedCopyWith<$Res> {
  _$AccessDeniedCopyWithImpl(this._self, this._then);

  final AccessDenied _self;
  final $Res Function(AccessDenied) _then;

/// Create a copy of AccessDecision
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reason = null,Object? level = freezed,Object? nextOpening = freezed,}) {
  return _then(AccessDenied(
null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as DenialReason,level: freezed == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as RestrictionLevel?,nextOpening: freezed == nextOpening ? _self.nextOpening : nextOpening // ignore: cast_nullable_to_non_nullable
as NextOpening?,
  ));
}

/// Create a copy of AccessDecision
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NextOpeningCopyWith<$Res>? get nextOpening {
    if (_self.nextOpening == null) {
    return null;
  }

  return $NextOpeningCopyWith<$Res>(_self.nextOpening!, (value) {
    return _then(_self.copyWith(nextOpening: value));
  });
}
}

// dart format on
