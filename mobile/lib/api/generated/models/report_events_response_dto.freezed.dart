// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'report_events_response_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ReportEventsResponseDto {

/// One per event, in the order they were sent.
 List<EventReportResultDto> get results;
/// Create a copy of ReportEventsResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportEventsResponseDtoCopyWith<ReportEventsResponseDto> get copyWith => _$ReportEventsResponseDtoCopyWithImpl<ReportEventsResponseDto>(this as ReportEventsResponseDto, _$identity);

  /// Serializes this ReportEventsResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ReportEventsResponseDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportEventsResponseDto&&const DeepCollectionEquality().equals(other.results, _this.results));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ReportEventsResponseDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.results));
}

@override
String toString() {
  final _this = this as ReportEventsResponseDto;
  return 'ReportEventsResponseDto(results: ${_this.results})';
}


}

/// @nodoc
abstract mixin class $ReportEventsResponseDtoCopyWith<$Res>  {
  factory $ReportEventsResponseDtoCopyWith(ReportEventsResponseDto value, $Res Function(ReportEventsResponseDto) _then) = _$ReportEventsResponseDtoCopyWithImpl;
@useResult
$Res call({
 List<EventReportResultDto> results
});




}
/// @nodoc
class _$ReportEventsResponseDtoCopyWithImpl<$Res>
    implements $ReportEventsResponseDtoCopyWith<$Res> {
  _$ReportEventsResponseDtoCopyWithImpl(this._self, this._then);

  final ReportEventsResponseDto _self;
  final $Res Function(ReportEventsResponseDto) _then;

/// Create a copy of ReportEventsResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? results = null,}) {
  return _then(ReportEventsResponseDto(
results: null == results ? _self.results : results // ignore: cast_nullable_to_non_nullable
as List<EventReportResultDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [ReportEventsResponseDto].
extension ReportEventsResponseDtoPatterns on ReportEventsResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReportEventsResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReportEventsResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReportEventsResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _ReportEventsResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReportEventsResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _ReportEventsResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<EventReportResultDto> results)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReportEventsResponseDto() when $default != null:
return $default(_that.results);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<EventReportResultDto> results)  $default,) {final _that = this;
switch (_that) {
case _ReportEventsResponseDto():
return $default(_that.results);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<EventReportResultDto> results)?  $default,) {final _that = this;
switch (_that) {
case _ReportEventsResponseDto() when $default != null:
return $default(_that.results);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReportEventsResponseDto implements ReportEventsResponseDto {
  const _ReportEventsResponseDto({required  List<EventReportResultDto> results}): _results = results;
  factory _ReportEventsResponseDto.fromJson(Map<String, dynamic> json) => _$ReportEventsResponseDtoFromJson(json);

/// One per event, in the order they were sent.
 final  List<EventReportResultDto> _results;
/// One per event, in the order they were sent.
@override List<EventReportResultDto> get results {
  if (_results is EqualUnmodifiableListView) return _results;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_results);
}


/// Create a copy of ReportEventsResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReportEventsResponseDtoCopyWith<_ReportEventsResponseDto> get copyWith => __$ReportEventsResponseDtoCopyWithImpl<_ReportEventsResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReportEventsResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReportEventsResponseDto&&const DeepCollectionEquality().equals(other.results, _results));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_results));
}

@override
String toString() {
    return 'ReportEventsResponseDto(results: $results)';
}


}

/// @nodoc
abstract mixin class _$ReportEventsResponseDtoCopyWith<$Res> implements $ReportEventsResponseDtoCopyWith<$Res> {
  factory _$ReportEventsResponseDtoCopyWith(_ReportEventsResponseDto value, $Res Function(_ReportEventsResponseDto) _then) = __$ReportEventsResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 List<EventReportResultDto> results
});




}
/// @nodoc
class __$ReportEventsResponseDtoCopyWithImpl<$Res>
    implements _$ReportEventsResponseDtoCopyWith<$Res> {
  __$ReportEventsResponseDtoCopyWithImpl(this._self, this._then);

  final _ReportEventsResponseDto _self;
  final $Res Function(_ReportEventsResponseDto) _then;

/// Create a copy of ReportEventsResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? results = null,}) {
  return _then(_ReportEventsResponseDto(
results: null == results ? _self._results : results // ignore: cast_nullable_to_non_nullable
as List<EventReportResultDto>,
  ));
}


}

// dart format on
