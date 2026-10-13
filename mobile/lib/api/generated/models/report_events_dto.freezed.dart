// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'report_events_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ReportEventsDto {

 List<ReportedEventDto> get events;
/// Create a copy of ReportEventsDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportEventsDtoCopyWith<ReportEventsDto> get copyWith => _$ReportEventsDtoCopyWithImpl<ReportEventsDto>(this as ReportEventsDto, _$identity);

  /// Serializes this ReportEventsDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ReportEventsDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportEventsDto&&const DeepCollectionEquality().equals(other.events, _this.events));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ReportEventsDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.events));
}

@override
String toString() {
  final _this = this as ReportEventsDto;
  return 'ReportEventsDto(events: ${_this.events})';
}


}

/// @nodoc
abstract mixin class $ReportEventsDtoCopyWith<$Res>  {
  factory $ReportEventsDtoCopyWith(ReportEventsDto value, $Res Function(ReportEventsDto) _then) = _$ReportEventsDtoCopyWithImpl;
@useResult
$Res call({
 List<ReportedEventDto> events
});




}
/// @nodoc
class _$ReportEventsDtoCopyWithImpl<$Res>
    implements $ReportEventsDtoCopyWith<$Res> {
  _$ReportEventsDtoCopyWithImpl(this._self, this._then);

  final ReportEventsDto _self;
  final $Res Function(ReportEventsDto) _then;

/// Create a copy of ReportEventsDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? events = null,}) {
  return _then(ReportEventsDto(
events: null == events ? _self.events : events // ignore: cast_nullable_to_non_nullable
as List<ReportedEventDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [ReportEventsDto].
extension ReportEventsDtoPatterns on ReportEventsDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReportEventsDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReportEventsDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReportEventsDto value)  $default,){
final _that = this;
switch (_that) {
case _ReportEventsDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReportEventsDto value)?  $default,){
final _that = this;
switch (_that) {
case _ReportEventsDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ReportedEventDto> events)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReportEventsDto() when $default != null:
return $default(_that.events);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ReportedEventDto> events)  $default,) {final _that = this;
switch (_that) {
case _ReportEventsDto():
return $default(_that.events);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ReportedEventDto> events)?  $default,) {final _that = this;
switch (_that) {
case _ReportEventsDto() when $default != null:
return $default(_that.events);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReportEventsDto implements ReportEventsDto {
  const _ReportEventsDto({required  List<ReportedEventDto> events}): _events = events;
  factory _ReportEventsDto.fromJson(Map<String, dynamic> json) => _$ReportEventsDtoFromJson(json);

 final  List<ReportedEventDto> _events;
@override List<ReportedEventDto> get events {
  if (_events is EqualUnmodifiableListView) return _events;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_events);
}


/// Create a copy of ReportEventsDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReportEventsDtoCopyWith<_ReportEventsDto> get copyWith => __$ReportEventsDtoCopyWithImpl<_ReportEventsDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReportEventsDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReportEventsDto&&const DeepCollectionEquality().equals(other.events, _events));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_events));
}

@override
String toString() {
    return 'ReportEventsDto(events: $events)';
}


}

/// @nodoc
abstract mixin class _$ReportEventsDtoCopyWith<$Res> implements $ReportEventsDtoCopyWith<$Res> {
  factory _$ReportEventsDtoCopyWith(_ReportEventsDto value, $Res Function(_ReportEventsDto) _then) = __$ReportEventsDtoCopyWithImpl;
@override @useResult
$Res call({
 List<ReportedEventDto> events
});




}
/// @nodoc
class __$ReportEventsDtoCopyWithImpl<$Res>
    implements _$ReportEventsDtoCopyWith<$Res> {
  __$ReportEventsDtoCopyWithImpl(this._self, this._then);

  final _ReportEventsDto _self;
  final $Res Function(_ReportEventsDto) _then;

/// Create a copy of ReportEventsDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? events = null,}) {
  return _then(_ReportEventsDto(
events: null == events ? _self._events : events // ignore: cast_nullable_to_non_nullable
as List<ReportedEventDto>,
  ));
}


}

// dart format on
