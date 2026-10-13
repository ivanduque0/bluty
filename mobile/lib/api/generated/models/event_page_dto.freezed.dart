// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event_page_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EventPageDto {

/// Newest first.
 List<AccessEventDto> get items;/// Pass as `cursor` for the next page; null on the last one.
 String? get nextCursor;
/// Create a copy of EventPageDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventPageDtoCopyWith<EventPageDto> get copyWith => _$EventPageDtoCopyWithImpl<EventPageDto>(this as EventPageDto, _$identity);

  /// Serializes this EventPageDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as EventPageDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventPageDto&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.nextCursor, _this.nextCursor) || other.nextCursor == _this.nextCursor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as EventPageDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.nextCursor);
}

@override
String toString() {
  final _this = this as EventPageDto;
  return 'EventPageDto(items: ${_this.items}, nextCursor: ${_this.nextCursor})';
}


}

/// @nodoc
abstract mixin class $EventPageDtoCopyWith<$Res>  {
  factory $EventPageDtoCopyWith(EventPageDto value, $Res Function(EventPageDto) _then) = _$EventPageDtoCopyWithImpl;
@useResult
$Res call({
 List<AccessEventDto> items, String? nextCursor
});




}
/// @nodoc
class _$EventPageDtoCopyWithImpl<$Res>
    implements $EventPageDtoCopyWith<$Res> {
  _$EventPageDtoCopyWithImpl(this._self, this._then);

  final EventPageDto _self;
  final $Res Function(EventPageDto) _then;

/// Create a copy of EventPageDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? nextCursor = freezed,}) {
  return _then(EventPageDto(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<AccessEventDto>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [EventPageDto].
extension EventPageDtoPatterns on EventPageDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EventPageDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EventPageDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EventPageDto value)  $default,){
final _that = this;
switch (_that) {
case _EventPageDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EventPageDto value)?  $default,){
final _that = this;
switch (_that) {
case _EventPageDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<AccessEventDto> items,  String? nextCursor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EventPageDto() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<AccessEventDto> items,  String? nextCursor)  $default,) {final _that = this;
switch (_that) {
case _EventPageDto():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<AccessEventDto> items,  String? nextCursor)?  $default,) {final _that = this;
switch (_that) {
case _EventPageDto() when $default != null:
return $default(_that.items,_that.nextCursor);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EventPageDto implements EventPageDto {
  const _EventPageDto({required  List<AccessEventDto> items, required this.nextCursor}): _items = items;
  factory _EventPageDto.fromJson(Map<String, dynamic> json) => _$EventPageDtoFromJson(json);

/// Newest first.
 final  List<AccessEventDto> _items;
/// Newest first.
@override List<AccessEventDto> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

/// Pass as `cursor` for the next page; null on the last one.
@override final  String? nextCursor;

/// Create a copy of EventPageDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventPageDtoCopyWith<_EventPageDto> get copyWith => __$EventPageDtoCopyWithImpl<_EventPageDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EventPageDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventPageDto&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),nextCursor);
}

@override
String toString() {
    return 'EventPageDto(items: $items, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class _$EventPageDtoCopyWith<$Res> implements $EventPageDtoCopyWith<$Res> {
  factory _$EventPageDtoCopyWith(_EventPageDto value, $Res Function(_EventPageDto) _then) = __$EventPageDtoCopyWithImpl;
@override @useResult
$Res call({
 List<AccessEventDto> items, String? nextCursor
});




}
/// @nodoc
class __$EventPageDtoCopyWithImpl<$Res>
    implements _$EventPageDtoCopyWith<$Res> {
  __$EventPageDtoCopyWithImpl(this._self, this._then);

  final _EventPageDto _self;
  final $Res Function(_EventPageDto) _then;

/// Create a copy of EventPageDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? nextCursor = freezed,}) {
  return _then(_EventPageDto(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<AccessEventDto>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
