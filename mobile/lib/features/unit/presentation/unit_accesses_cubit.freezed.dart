// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'unit_accesses_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$UnitAccessesState {

 AccessesStatus get status;/// Newest first, every page loaded so far.
 List<UnitAccess> get items;/// For the next page; null when there are no more.
 String? get nextCursor; bool get loadingMore;/// The next page failed: what's shown stays, and it can be retried.
 bool get moreFailed;/// Why the first page failed.
 UnitFailure? get failure;/// The last pull to refresh failed: the log shown is the one before.
 bool get refreshFailed; AccessFilters get filters;
/// Create a copy of UnitAccessesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnitAccessesStateCopyWith<UnitAccessesState> get copyWith => _$UnitAccessesStateCopyWithImpl<UnitAccessesState>(this as UnitAccessesState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as UnitAccessesState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UnitAccessesState&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.nextCursor, _this.nextCursor) || other.nextCursor == _this.nextCursor)&&(identical(other.loadingMore, _this.loadingMore) || other.loadingMore == _this.loadingMore)&&(identical(other.moreFailed, _this.moreFailed) || other.moreFailed == _this.moreFailed)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.refreshFailed, _this.refreshFailed) || other.refreshFailed == _this.refreshFailed)&&(identical(other.filters, _this.filters) || other.filters == _this.filters));
}


@override
int get hashCode {
  final _this = this as UnitAccessesState;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.items),_this.nextCursor,_this.loadingMore,_this.moreFailed,_this.failure,_this.refreshFailed,_this.filters);
}

@override
String toString() {
  final _this = this as UnitAccessesState;
  return 'UnitAccessesState(status: ${_this.status}, items: ${_this.items}, nextCursor: ${_this.nextCursor}, loadingMore: ${_this.loadingMore}, moreFailed: ${_this.moreFailed}, failure: ${_this.failure}, refreshFailed: ${_this.refreshFailed}, filters: ${_this.filters})';
}


}

/// @nodoc
abstract mixin class $UnitAccessesStateCopyWith<$Res>  {
  factory $UnitAccessesStateCopyWith(UnitAccessesState value, $Res Function(UnitAccessesState) _then) = _$UnitAccessesStateCopyWithImpl;
@useResult
$Res call({
 AccessesStatus status, List<UnitAccess> items, String? nextCursor, bool loadingMore, bool moreFailed, UnitFailure? failure, bool refreshFailed, AccessFilters filters
});


$AccessFiltersCopyWith<$Res> get filters;

}
/// @nodoc
class _$UnitAccessesStateCopyWithImpl<$Res>
    implements $UnitAccessesStateCopyWith<$Res> {
  _$UnitAccessesStateCopyWithImpl(this._self, this._then);

  final UnitAccessesState _self;
  final $Res Function(UnitAccessesState) _then;

/// Create a copy of UnitAccessesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? items = null,Object? nextCursor = freezed,Object? loadingMore = null,Object? moreFailed = null,Object? failure = freezed,Object? refreshFailed = null,Object? filters = null,}) {
  return _then(UnitAccessesState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AccessesStatus,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<UnitAccess>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,moreFailed: null == moreFailed ? _self.moreFailed : moreFailed // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as UnitFailure?,refreshFailed: null == refreshFailed ? _self.refreshFailed : refreshFailed // ignore: cast_nullable_to_non_nullable
as bool,filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as AccessFilters,
  ));
}
/// Create a copy of UnitAccessesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AccessFiltersCopyWith<$Res> get filters {
  
  return $AccessFiltersCopyWith<$Res>(_self.filters, (value) {
    return _then(_self.copyWith(filters: value));
  });
}
}


/// Adds pattern-matching-related methods to [UnitAccessesState].
extension UnitAccessesStatePatterns on UnitAccessesState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UnitAccessesState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UnitAccessesState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UnitAccessesState value)  $default,){
final _that = this;
switch (_that) {
case _UnitAccessesState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UnitAccessesState value)?  $default,){
final _that = this;
switch (_that) {
case _UnitAccessesState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AccessesStatus status,  List<UnitAccess> items,  String? nextCursor,  bool loadingMore,  bool moreFailed,  UnitFailure? failure,  bool refreshFailed,  AccessFilters filters)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UnitAccessesState() when $default != null:
return $default(_that.status,_that.items,_that.nextCursor,_that.loadingMore,_that.moreFailed,_that.failure,_that.refreshFailed,_that.filters);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AccessesStatus status,  List<UnitAccess> items,  String? nextCursor,  bool loadingMore,  bool moreFailed,  UnitFailure? failure,  bool refreshFailed,  AccessFilters filters)  $default,) {final _that = this;
switch (_that) {
case _UnitAccessesState():
return $default(_that.status,_that.items,_that.nextCursor,_that.loadingMore,_that.moreFailed,_that.failure,_that.refreshFailed,_that.filters);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AccessesStatus status,  List<UnitAccess> items,  String? nextCursor,  bool loadingMore,  bool moreFailed,  UnitFailure? failure,  bool refreshFailed,  AccessFilters filters)?  $default,) {final _that = this;
switch (_that) {
case _UnitAccessesState() when $default != null:
return $default(_that.status,_that.items,_that.nextCursor,_that.loadingMore,_that.moreFailed,_that.failure,_that.refreshFailed,_that.filters);case _:
  return null;

}
}

}

/// @nodoc


class _UnitAccessesState implements UnitAccessesState {
  const _UnitAccessesState({this.status = AccessesStatus.loading,  List<UnitAccess> items = const <UnitAccess>[], this.nextCursor, this.loadingMore = false, this.moreFailed = false, this.failure, this.refreshFailed = false, this.filters = const AccessFilters()}): _items = items;
  

@override@JsonKey() final  AccessesStatus status;
/// Newest first, every page loaded so far.
 final  List<UnitAccess> _items;
/// Newest first, every page loaded so far.
@override@JsonKey() List<UnitAccess> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

/// For the next page; null when there are no more.
@override final  String? nextCursor;
@override@JsonKey() final  bool loadingMore;
/// The next page failed: what's shown stays, and it can be retried.
@override@JsonKey() final  bool moreFailed;
/// Why the first page failed.
@override final  UnitFailure? failure;
/// The last pull to refresh failed: the log shown is the one before.
@override@JsonKey() final  bool refreshFailed;
@override@JsonKey() final  AccessFilters filters;

/// Create a copy of UnitAccessesState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UnitAccessesStateCopyWith<_UnitAccessesState> get copyWith => __$UnitAccessesStateCopyWithImpl<_UnitAccessesState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UnitAccessesState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor)&&(identical(other.loadingMore, loadingMore) || other.loadingMore == loadingMore)&&(identical(other.moreFailed, moreFailed) || other.moreFailed == moreFailed)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.refreshFailed, refreshFailed) || other.refreshFailed == refreshFailed)&&(identical(other.filters, filters) || other.filters == filters));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_items),nextCursor,loadingMore,moreFailed,failure,refreshFailed,filters);
}

@override
String toString() {
    return 'UnitAccessesState(status: $status, items: $items, nextCursor: $nextCursor, loadingMore: $loadingMore, moreFailed: $moreFailed, failure: $failure, refreshFailed: $refreshFailed, filters: $filters)';
}


}

/// @nodoc
abstract mixin class _$UnitAccessesStateCopyWith<$Res> implements $UnitAccessesStateCopyWith<$Res> {
  factory _$UnitAccessesStateCopyWith(_UnitAccessesState value, $Res Function(_UnitAccessesState) _then) = __$UnitAccessesStateCopyWithImpl;
@override @useResult
$Res call({
 AccessesStatus status, List<UnitAccess> items, String? nextCursor, bool loadingMore, bool moreFailed, UnitFailure? failure, bool refreshFailed, AccessFilters filters
});


@override $AccessFiltersCopyWith<$Res> get filters;

}
/// @nodoc
class __$UnitAccessesStateCopyWithImpl<$Res>
    implements _$UnitAccessesStateCopyWith<$Res> {
  __$UnitAccessesStateCopyWithImpl(this._self, this._then);

  final _UnitAccessesState _self;
  final $Res Function(_UnitAccessesState) _then;

/// Create a copy of UnitAccessesState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? items = null,Object? nextCursor = freezed,Object? loadingMore = null,Object? moreFailed = null,Object? failure = freezed,Object? refreshFailed = null,Object? filters = null,}) {
  return _then(_UnitAccessesState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AccessesStatus,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<UnitAccess>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,moreFailed: null == moreFailed ? _self.moreFailed : moreFailed // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as UnitFailure?,refreshFailed: null == refreshFailed ? _self.refreshFailed : refreshFailed // ignore: cast_nullable_to_non_nullable
as bool,filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as AccessFilters,
  ));
}

/// Create a copy of UnitAccessesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AccessFiltersCopyWith<$Res> get filters {
  
  return $AccessFiltersCopyWith<$Res>(_self.filters, (value) {
    return _then(_self.copyWith(filters: value));
  });
}
}

// dart format on
