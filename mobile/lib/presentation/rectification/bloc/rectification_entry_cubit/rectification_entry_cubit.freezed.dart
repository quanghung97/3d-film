// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rectification_entry_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RectificationEntryState {

/// The one round-trip this cubit owns: resolving where a tap leads.
 AppBlocStatus get status;/// The resolved facts, once [status] is success. `destinationHandled`
/// drops [status] back to initial but keeps these, so a refusal already
/// paid for can answer the next tap; `cacheInvalidated` drops them.
 RectificationRecommendation? get recommendation; ApiException? get error;
/// Create a copy of RectificationEntryState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RectificationEntryStateCopyWith<RectificationEntryState> get copyWith => _$RectificationEntryStateCopyWithImpl<RectificationEntryState>(this as RectificationEntryState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RectificationEntryState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificationEntryState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.recommendation, _this.recommendation) || other.recommendation == _this.recommendation)&&(identical(other.error, _this.error) || other.error == _this.error));
}


@override
int get hashCode {
  final _this = this as RectificationEntryState;
  return Object.hash(runtimeType,_this.status,_this.recommendation,_this.error);
}

@override
String toString() {
  final _this = this as RectificationEntryState;
  return 'RectificationEntryState(status: ${_this.status}, recommendation: ${_this.recommendation}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $RectificationEntryStateCopyWith<$Res>  {
  factory $RectificationEntryStateCopyWith(RectificationEntryState value, $Res Function(RectificationEntryState) _then) = _$RectificationEntryStateCopyWithImpl;
@useResult
$Res call({
 AppBlocStatus status, RectificationRecommendation? recommendation, ApiException? error
});


$RectificationRecommendationCopyWith<$Res>? get recommendation;

}
/// @nodoc
class _$RectificationEntryStateCopyWithImpl<$Res>
    implements $RectificationEntryStateCopyWith<$Res> {
  _$RectificationEntryStateCopyWithImpl(this._self, this._then);

  final RectificationEntryState _self;
  final $Res Function(RectificationEntryState) _then;

/// Create a copy of RectificationEntryState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? recommendation = freezed,Object? error = freezed,}) {
  return _then(RectificationEntryState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,recommendation: freezed == recommendation ? _self.recommendation : recommendation // ignore: cast_nullable_to_non_nullable
as RectificationRecommendation?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,
  ));
}
/// Create a copy of RectificationEntryState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RectificationRecommendationCopyWith<$Res>? get recommendation {
    if (_self.recommendation == null) {
    return null;
  }

  return $RectificationRecommendationCopyWith<$Res>(_self.recommendation!, (value) {
    return _then(_self.copyWith(recommendation: value));
  });
}
}


/// Adds pattern-matching-related methods to [RectificationEntryState].
extension RectificationEntryStatePatterns on RectificationEntryState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RectificationEntryState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RectificationEntryState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RectificationEntryState value)  $default,){
final _that = this;
switch (_that) {
case _RectificationEntryState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RectificationEntryState value)?  $default,){
final _that = this;
switch (_that) {
case _RectificationEntryState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AppBlocStatus status,  RectificationRecommendation? recommendation,  ApiException? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RectificationEntryState() when $default != null:
return $default(_that.status,_that.recommendation,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AppBlocStatus status,  RectificationRecommendation? recommendation,  ApiException? error)  $default,) {final _that = this;
switch (_that) {
case _RectificationEntryState():
return $default(_that.status,_that.recommendation,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AppBlocStatus status,  RectificationRecommendation? recommendation,  ApiException? error)?  $default,) {final _that = this;
switch (_that) {
case _RectificationEntryState() when $default != null:
return $default(_that.status,_that.recommendation,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class _RectificationEntryState implements RectificationEntryState {
  const _RectificationEntryState({this.status = AppBlocStatus.initial, this.recommendation, this.error});
  

/// The one round-trip this cubit owns: resolving where a tap leads.
@override@JsonKey() final  AppBlocStatus status;
/// The resolved facts, once [status] is success. `destinationHandled`
/// drops [status] back to initial but keeps these, so a refusal already
/// paid for can answer the next tap; `cacheInvalidated` drops them.
@override final  RectificationRecommendation? recommendation;
@override final  ApiException? error;

/// Create a copy of RectificationEntryState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RectificationEntryStateCopyWith<_RectificationEntryState> get copyWith => __$RectificationEntryStateCopyWithImpl<_RectificationEntryState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RectificationEntryState&&(identical(other.status, status) || other.status == status)&&(identical(other.recommendation, recommendation) || other.recommendation == recommendation)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,recommendation,error);
}

@override
String toString() {
    return 'RectificationEntryState(status: $status, recommendation: $recommendation, error: $error)';
}


}

/// @nodoc
abstract mixin class _$RectificationEntryStateCopyWith<$Res> implements $RectificationEntryStateCopyWith<$Res> {
  factory _$RectificationEntryStateCopyWith(_RectificationEntryState value, $Res Function(_RectificationEntryState) _then) = __$RectificationEntryStateCopyWithImpl;
@override @useResult
$Res call({
 AppBlocStatus status, RectificationRecommendation? recommendation, ApiException? error
});


@override $RectificationRecommendationCopyWith<$Res>? get recommendation;

}
/// @nodoc
class __$RectificationEntryStateCopyWithImpl<$Res>
    implements _$RectificationEntryStateCopyWith<$Res> {
  __$RectificationEntryStateCopyWithImpl(this._self, this._then);

  final _RectificationEntryState _self;
  final $Res Function(_RectificationEntryState) _then;

/// Create a copy of RectificationEntryState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? recommendation = freezed,Object? error = freezed,}) {
  return _then(_RectificationEntryState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,recommendation: freezed == recommendation ? _self.recommendation : recommendation // ignore: cast_nullable_to_non_nullable
as RectificationRecommendation?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,
  ));
}

/// Create a copy of RectificationEntryState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RectificationRecommendationCopyWith<$Res>? get recommendation {
    if (_self.recommendation == null) {
    return null;
  }

  return $RectificationRecommendationCopyWith<$Res>(_self.recommendation!, (value) {
    return _then(_self.copyWith(recommendation: value));
  });
}
}

// dart format on
