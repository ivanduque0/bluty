// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'open_gate.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OpeningOutcome {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OpeningOutcome);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OpeningOutcome()';
}


}

/// @nodoc
class $OpeningOutcomeCopyWith<$Res>  {
$OpeningOutcomeCopyWith(OpeningOutcome _, $Res Function(OpeningOutcome) __);
}


/// Adds pattern-matching-related methods to [OpeningOutcome].
extension OpeningOutcomePatterns on OpeningOutcome {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( GateOpened value)?  opened,TResult Function( GateNotOpened value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case GateOpened() when opened != null:
return opened(_that);case GateNotOpened() when failed != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( GateOpened value)  opened,required TResult Function( GateNotOpened value)  failed,}){
final _that = this;
switch (_that) {
case GateOpened():
return opened(_that);case GateNotOpened():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( GateOpened value)?  opened,TResult? Function( GateNotOpened value)?  failed,}){
final _that = this;
switch (_that) {
case GateOpened() when opened != null:
return opened(_that);case GateNotOpened() when failed != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  opened,TResult Function( OpeningFailure failure,  ControllerStatus? status)?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case GateOpened() when opened != null:
return opened();case GateNotOpened() when failed != null:
return failed(_that.failure,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  opened,required TResult Function( OpeningFailure failure,  ControllerStatus? status)  failed,}) {final _that = this;
switch (_that) {
case GateOpened():
return opened();case GateNotOpened():
return failed(_that.failure,_that.status);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  opened,TResult? Function( OpeningFailure failure,  ControllerStatus? status)?  failed,}) {final _that = this;
switch (_that) {
case GateOpened() when opened != null:
return opened();case GateNotOpened() when failed != null:
return failed(_that.failure,_that.status);case _:
  return null;

}
}

}

/// @nodoc


class GateOpened implements OpeningOutcome {
  const GateOpened();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GateOpened);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OpeningOutcome.opened()';
}


}




/// @nodoc


class GateNotOpened implements OpeningOutcome {
  const GateNotOpened(this.failure, {this.status});
  

 final  OpeningFailure failure;
/// The controller's verdict, for [OpeningFailure.rejected].
 final  ControllerStatus? status;

/// Create a copy of OpeningOutcome
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GateNotOpenedCopyWith<GateNotOpened> get copyWith => _$GateNotOpenedCopyWithImpl<GateNotOpened>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GateNotOpened&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure,status);
}

@override
String toString() {
    return 'OpeningOutcome.failed(failure: $failure, status: $status)';
}


}

/// @nodoc
abstract mixin class $GateNotOpenedCopyWith<$Res> implements $OpeningOutcomeCopyWith<$Res> {
  factory $GateNotOpenedCopyWith(GateNotOpened value, $Res Function(GateNotOpened) _then) = _$GateNotOpenedCopyWithImpl;
@useResult
$Res call({
 OpeningFailure failure, ControllerStatus? status
});




}
/// @nodoc
class _$GateNotOpenedCopyWithImpl<$Res>
    implements $GateNotOpenedCopyWith<$Res> {
  _$GateNotOpenedCopyWithImpl(this._self, this._then);

  final GateNotOpened _self;
  final $Res Function(GateNotOpened) _then;

/// Create a copy of OpeningOutcome
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,Object? status = freezed,}) {
  return _then(GateNotOpened(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as OpeningFailure,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ControllerStatus?,
  ));
}


}

// dart format on
