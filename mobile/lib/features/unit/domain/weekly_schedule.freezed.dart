// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'weekly_schedule.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WeeklyWindow {

 Weekday get day; String get start; String get end;
/// Create a copy of WeeklyWindow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WeeklyWindowCopyWith<WeeklyWindow> get copyWith => _$WeeklyWindowCopyWithImpl<WeeklyWindow>(this as WeeklyWindow, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WeeklyWindow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WeeklyWindow&&(identical(other.day, _this.day) || other.day == _this.day)&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.end, _this.end) || other.end == _this.end));
}


@override
int get hashCode {
  final _this = this as WeeklyWindow;
  return Object.hash(runtimeType,_this.day,_this.start,_this.end);
}

@override
String toString() {
  final _this = this as WeeklyWindow;
  return 'WeeklyWindow(day: ${_this.day}, start: ${_this.start}, end: ${_this.end})';
}


}

/// @nodoc
abstract mixin class $WeeklyWindowCopyWith<$Res>  {
  factory $WeeklyWindowCopyWith(WeeklyWindow value, $Res Function(WeeklyWindow) _then) = _$WeeklyWindowCopyWithImpl;
@useResult
$Res call({
 Weekday day, String start, String end
});




}
/// @nodoc
class _$WeeklyWindowCopyWithImpl<$Res>
    implements $WeeklyWindowCopyWith<$Res> {
  _$WeeklyWindowCopyWithImpl(this._self, this._then);

  final WeeklyWindow _self;
  final $Res Function(WeeklyWindow) _then;

/// Create a copy of WeeklyWindow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? day = null,Object? start = null,Object? end = null,}) {
  return _then(WeeklyWindow(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as Weekday,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as String,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [WeeklyWindow].
extension WeeklyWindowPatterns on WeeklyWindow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WeeklyWindow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WeeklyWindow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WeeklyWindow value)  $default,){
final _that = this;
switch (_that) {
case _WeeklyWindow():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WeeklyWindow value)?  $default,){
final _that = this;
switch (_that) {
case _WeeklyWindow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Weekday day,  String start,  String end)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WeeklyWindow() when $default != null:
return $default(_that.day,_that.start,_that.end);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Weekday day,  String start,  String end)  $default,) {final _that = this;
switch (_that) {
case _WeeklyWindow():
return $default(_that.day,_that.start,_that.end);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Weekday day,  String start,  String end)?  $default,) {final _that = this;
switch (_that) {
case _WeeklyWindow() when $default != null:
return $default(_that.day,_that.start,_that.end);case _:
  return null;

}
}

}

/// @nodoc


class _WeeklyWindow implements WeeklyWindow {
  const _WeeklyWindow({required this.day, required this.start, required this.end});
  

@override final  Weekday day;
@override final  String start;
@override final  String end;

/// Create a copy of WeeklyWindow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WeeklyWindowCopyWith<_WeeklyWindow> get copyWith => __$WeeklyWindowCopyWithImpl<_WeeklyWindow>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WeeklyWindow&&(identical(other.day, day) || other.day == day)&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end));
}


@override
int get hashCode {
    return Object.hash(runtimeType,day,start,end);
}

@override
String toString() {
    return 'WeeklyWindow(day: $day, start: $start, end: $end)';
}


}

/// @nodoc
abstract mixin class _$WeeklyWindowCopyWith<$Res> implements $WeeklyWindowCopyWith<$Res> {
  factory _$WeeklyWindowCopyWith(_WeeklyWindow value, $Res Function(_WeeklyWindow) _then) = __$WeeklyWindowCopyWithImpl;
@override @useResult
$Res call({
 Weekday day, String start, String end
});




}
/// @nodoc
class __$WeeklyWindowCopyWithImpl<$Res>
    implements _$WeeklyWindowCopyWith<$Res> {
  __$WeeklyWindowCopyWithImpl(this._self, this._then);

  final _WeeklyWindow _self;
  final $Res Function(_WeeklyWindow) _then;

/// Create a copy of WeeklyWindow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? day = null,Object? start = null,Object? end = null,}) {
  return _then(_WeeklyWindow(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as Weekday,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as String,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$ScheduleGroup {

 Weekday get from; Weekday get to; String get start; String get end;
/// Create a copy of ScheduleGroup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScheduleGroupCopyWith<ScheduleGroup> get copyWith => _$ScheduleGroupCopyWithImpl<ScheduleGroup>(this as ScheduleGroup, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ScheduleGroup;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScheduleGroup&&(identical(other.from, _this.from) || other.from == _this.from)&&(identical(other.to, _this.to) || other.to == _this.to)&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.end, _this.end) || other.end == _this.end));
}


@override
int get hashCode {
  final _this = this as ScheduleGroup;
  return Object.hash(runtimeType,_this.from,_this.to,_this.start,_this.end);
}

@override
String toString() {
  final _this = this as ScheduleGroup;
  return 'ScheduleGroup(from: ${_this.from}, to: ${_this.to}, start: ${_this.start}, end: ${_this.end})';
}


}

/// @nodoc
abstract mixin class $ScheduleGroupCopyWith<$Res>  {
  factory $ScheduleGroupCopyWith(ScheduleGroup value, $Res Function(ScheduleGroup) _then) = _$ScheduleGroupCopyWithImpl;
@useResult
$Res call({
 Weekday from, Weekday to, String start, String end
});




}
/// @nodoc
class _$ScheduleGroupCopyWithImpl<$Res>
    implements $ScheduleGroupCopyWith<$Res> {
  _$ScheduleGroupCopyWithImpl(this._self, this._then);

  final ScheduleGroup _self;
  final $Res Function(ScheduleGroup) _then;

/// Create a copy of ScheduleGroup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? from = null,Object? to = null,Object? start = null,Object? end = null,}) {
  return _then(ScheduleGroup(
from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as Weekday,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as Weekday,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as String,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ScheduleGroup].
extension ScheduleGroupPatterns on ScheduleGroup {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScheduleGroup value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScheduleGroup() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScheduleGroup value)  $default,){
final _that = this;
switch (_that) {
case _ScheduleGroup():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScheduleGroup value)?  $default,){
final _that = this;
switch (_that) {
case _ScheduleGroup() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Weekday from,  Weekday to,  String start,  String end)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScheduleGroup() when $default != null:
return $default(_that.from,_that.to,_that.start,_that.end);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Weekday from,  Weekday to,  String start,  String end)  $default,) {final _that = this;
switch (_that) {
case _ScheduleGroup():
return $default(_that.from,_that.to,_that.start,_that.end);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Weekday from,  Weekday to,  String start,  String end)?  $default,) {final _that = this;
switch (_that) {
case _ScheduleGroup() when $default != null:
return $default(_that.from,_that.to,_that.start,_that.end);case _:
  return null;

}
}

}

/// @nodoc


class _ScheduleGroup implements ScheduleGroup {
  const _ScheduleGroup({required this.from, required this.to, required this.start, required this.end});
  

@override final  Weekday from;
@override final  Weekday to;
@override final  String start;
@override final  String end;

/// Create a copy of ScheduleGroup
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScheduleGroupCopyWith<_ScheduleGroup> get copyWith => __$ScheduleGroupCopyWithImpl<_ScheduleGroup>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScheduleGroup&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to)&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end));
}


@override
int get hashCode {
    return Object.hash(runtimeType,from,to,start,end);
}

@override
String toString() {
    return 'ScheduleGroup(from: $from, to: $to, start: $start, end: $end)';
}


}

/// @nodoc
abstract mixin class _$ScheduleGroupCopyWith<$Res> implements $ScheduleGroupCopyWith<$Res> {
  factory _$ScheduleGroupCopyWith(_ScheduleGroup value, $Res Function(_ScheduleGroup) _then) = __$ScheduleGroupCopyWithImpl;
@override @useResult
$Res call({
 Weekday from, Weekday to, String start, String end
});




}
/// @nodoc
class __$ScheduleGroupCopyWithImpl<$Res>
    implements _$ScheduleGroupCopyWith<$Res> {
  __$ScheduleGroupCopyWithImpl(this._self, this._then);

  final _ScheduleGroup _self;
  final $Res Function(_ScheduleGroup) _then;

/// Create a copy of ScheduleGroup
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? from = null,Object? to = null,Object? start = null,Object? end = null,}) {
  return _then(_ScheduleGroup(
from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as Weekday,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as Weekday,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as String,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
