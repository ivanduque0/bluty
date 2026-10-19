// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'unit_members_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$UnitMembersState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is UnitMembersState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'UnitMembersState()';
}


}

/// @nodoc
class $UnitMembersStateCopyWith<$Res>  {
$UnitMembersStateCopyWith(UnitMembersState _, $Res Function(UnitMembersState) __);
}


/// Adds pattern-matching-related methods to [UnitMembersState].
extension UnitMembersStatePatterns on UnitMembersState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( UnitMembersLoading value)?  loading,TResult Function( UnitMembersLoaded value)?  loaded,TResult Function( UnitMembersFailed value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case UnitMembersLoading() when loading != null:
return loading(_that);case UnitMembersLoaded() when loaded != null:
return loaded(_that);case UnitMembersFailed() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( UnitMembersLoading value)  loading,required TResult Function( UnitMembersLoaded value)  loaded,required TResult Function( UnitMembersFailed value)  failed,}){
final _that = this;
switch (_that) {
case UnitMembersLoading():
return loading(_that);case UnitMembersLoaded():
return loaded(_that);case UnitMembersFailed():
return failed(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( UnitMembersLoading value)?  loading,TResult? Function( UnitMembersLoaded value)?  loaded,TResult? Function( UnitMembersFailed value)?  failed,}){
final _that = this;
switch (_that) {
case UnitMembersLoading() when loading != null:
return loading(_that);case UnitMembersLoaded() when loaded != null:
return loaded(_that);case UnitMembersFailed() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( List<UnitMember> members)?  loaded,TResult Function( UnitFailure failure)?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case UnitMembersLoading() when loading != null:
return loading();case UnitMembersLoaded() when loaded != null:
return loaded(_that.members);case UnitMembersFailed() when failed != null:
return failed(_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( List<UnitMember> members)  loaded,required TResult Function( UnitFailure failure)  failed,}) {final _that = this;
switch (_that) {
case UnitMembersLoading():
return loading();case UnitMembersLoaded():
return loaded(_that.members);case UnitMembersFailed():
return failed(_that.failure);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( List<UnitMember> members)?  loaded,TResult? Function( UnitFailure failure)?  failed,}) {final _that = this;
switch (_that) {
case UnitMembersLoading() when loading != null:
return loading();case UnitMembersLoaded() when loaded != null:
return loaded(_that.members);case UnitMembersFailed() when failed != null:
return failed(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class UnitMembersLoading implements UnitMembersState {
  const UnitMembersLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is UnitMembersLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'UnitMembersState.loading()';
}


}




/// @nodoc


class UnitMembersLoaded implements UnitMembersState {
  const UnitMembersLoaded( List<UnitMember> members): _members = members;
  

 final  List<UnitMember> _members;
 List<UnitMember> get members {
  if (_members is EqualUnmodifiableListView) return _members;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_members);
}


/// Create a copy of UnitMembersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnitMembersLoadedCopyWith<UnitMembersLoaded> get copyWith => _$UnitMembersLoadedCopyWithImpl<UnitMembersLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is UnitMembersLoaded&&const DeepCollectionEquality().equals(other.members, _members));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_members));
}

@override
String toString() {
    return 'UnitMembersState.loaded(members: $members)';
}


}

/// @nodoc
abstract mixin class $UnitMembersLoadedCopyWith<$Res> implements $UnitMembersStateCopyWith<$Res> {
  factory $UnitMembersLoadedCopyWith(UnitMembersLoaded value, $Res Function(UnitMembersLoaded) _then) = _$UnitMembersLoadedCopyWithImpl;
@useResult
$Res call({
 List<UnitMember> members
});




}
/// @nodoc
class _$UnitMembersLoadedCopyWithImpl<$Res>
    implements $UnitMembersLoadedCopyWith<$Res> {
  _$UnitMembersLoadedCopyWithImpl(this._self, this._then);

  final UnitMembersLoaded _self;
  final $Res Function(UnitMembersLoaded) _then;

/// Create a copy of UnitMembersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? members = null,}) {
  return _then(UnitMembersLoaded(
null == members ? _self._members : members // ignore: cast_nullable_to_non_nullable
as List<UnitMember>,
  ));
}


}

/// @nodoc


class UnitMembersFailed implements UnitMembersState {
  const UnitMembersFailed(this.failure);
  

 final  UnitFailure failure;

/// Create a copy of UnitMembersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnitMembersFailedCopyWith<UnitMembersFailed> get copyWith => _$UnitMembersFailedCopyWithImpl<UnitMembersFailed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is UnitMembersFailed&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'UnitMembersState.failed(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $UnitMembersFailedCopyWith<$Res> implements $UnitMembersStateCopyWith<$Res> {
  factory $UnitMembersFailedCopyWith(UnitMembersFailed value, $Res Function(UnitMembersFailed) _then) = _$UnitMembersFailedCopyWithImpl;
@useResult
$Res call({
 UnitFailure failure
});




}
/// @nodoc
class _$UnitMembersFailedCopyWithImpl<$Res>
    implements $UnitMembersFailedCopyWith<$Res> {
  _$UnitMembersFailedCopyWithImpl(this._self, this._then);

  final UnitMembersFailed _self;
  final $Res Function(UnitMembersFailed) _then;

/// Create a copy of UnitMembersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(UnitMembersFailed(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as UnitFailure,
  ));
}


}

// dart format on
