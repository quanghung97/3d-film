// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'synastry_turn_open_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SynastryTurnOpenState {

 AppBlocStatus get status;/// The opened turn once [status] is success. Carries
/// `resultText`/`result`/`dashaTimeline` now that the backend has
/// authorized them, but [SynastrySealedEnvelopeScreen] never reads those
/// fields off it — it only forwards the whole value to `onOpened` for
/// F-07 to render.
 SynastryTurn? get turn; ApiException? get error;
/// Create a copy of SynastryTurnOpenState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SynastryTurnOpenStateCopyWith<SynastryTurnOpenState> get copyWith => _$SynastryTurnOpenStateCopyWithImpl<SynastryTurnOpenState>(this as SynastryTurnOpenState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SynastryTurnOpenState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryTurnOpenState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.turn, _this.turn) || other.turn == _this.turn)&&(identical(other.error, _this.error) || other.error == _this.error));
}


@override
int get hashCode {
  final _this = this as SynastryTurnOpenState;
  return Object.hash(runtimeType,_this.status,_this.turn,_this.error);
}

@override
String toString() {
  final _this = this as SynastryTurnOpenState;
  return 'SynastryTurnOpenState(status: ${_this.status}, turn: ${_this.turn}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $SynastryTurnOpenStateCopyWith<$Res>  {
  factory $SynastryTurnOpenStateCopyWith(SynastryTurnOpenState value, $Res Function(SynastryTurnOpenState) _then) = _$SynastryTurnOpenStateCopyWithImpl;
@useResult
$Res call({
 AppBlocStatus status, SynastryTurn? turn, ApiException? error
});




}
/// @nodoc
class _$SynastryTurnOpenStateCopyWithImpl<$Res>
    implements $SynastryTurnOpenStateCopyWith<$Res> {
  _$SynastryTurnOpenStateCopyWithImpl(this._self, this._then);

  final SynastryTurnOpenState _self;
  final $Res Function(SynastryTurnOpenState) _then;

/// Create a copy of SynastryTurnOpenState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? turn = freezed,Object? error = freezed,}) {
  return _then(SynastryTurnOpenState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,turn: freezed == turn ? _self.turn : turn // ignore: cast_nullable_to_non_nullable
as SynastryTurn?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,
  ));
}

}


/// Adds pattern-matching-related methods to [SynastryTurnOpenState].
extension SynastryTurnOpenStatePatterns on SynastryTurnOpenState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SynastryTurnOpenState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SynastryTurnOpenState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SynastryTurnOpenState value)  $default,){
final _that = this;
switch (_that) {
case _SynastryTurnOpenState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SynastryTurnOpenState value)?  $default,){
final _that = this;
switch (_that) {
case _SynastryTurnOpenState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AppBlocStatus status,  SynastryTurn? turn,  ApiException? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SynastryTurnOpenState() when $default != null:
return $default(_that.status,_that.turn,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AppBlocStatus status,  SynastryTurn? turn,  ApiException? error)  $default,) {final _that = this;
switch (_that) {
case _SynastryTurnOpenState():
return $default(_that.status,_that.turn,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AppBlocStatus status,  SynastryTurn? turn,  ApiException? error)?  $default,) {final _that = this;
switch (_that) {
case _SynastryTurnOpenState() when $default != null:
return $default(_that.status,_that.turn,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class _SynastryTurnOpenState implements SynastryTurnOpenState {
  const _SynastryTurnOpenState({this.status = AppBlocStatus.initial, this.turn, this.error});
  

@override@JsonKey() final  AppBlocStatus status;
/// The opened turn once [status] is success. Carries
/// `resultText`/`result`/`dashaTimeline` now that the backend has
/// authorized them, but [SynastrySealedEnvelopeScreen] never reads those
/// fields off it — it only forwards the whole value to `onOpened` for
/// F-07 to render.
@override final  SynastryTurn? turn;
@override final  ApiException? error;

/// Create a copy of SynastryTurnOpenState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SynastryTurnOpenStateCopyWith<_SynastryTurnOpenState> get copyWith => __$SynastryTurnOpenStateCopyWithImpl<_SynastryTurnOpenState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SynastryTurnOpenState&&(identical(other.status, status) || other.status == status)&&(identical(other.turn, turn) || other.turn == turn)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,turn,error);
}

@override
String toString() {
    return 'SynastryTurnOpenState(status: $status, turn: $turn, error: $error)';
}


}

/// @nodoc
abstract mixin class _$SynastryTurnOpenStateCopyWith<$Res> implements $SynastryTurnOpenStateCopyWith<$Res> {
  factory _$SynastryTurnOpenStateCopyWith(_SynastryTurnOpenState value, $Res Function(_SynastryTurnOpenState) _then) = __$SynastryTurnOpenStateCopyWithImpl;
@override @useResult
$Res call({
 AppBlocStatus status, SynastryTurn? turn, ApiException? error
});




}
/// @nodoc
class __$SynastryTurnOpenStateCopyWithImpl<$Res>
    implements _$SynastryTurnOpenStateCopyWith<$Res> {
  __$SynastryTurnOpenStateCopyWithImpl(this._self, this._then);

  final _SynastryTurnOpenState _self;
  final $Res Function(_SynastryTurnOpenState) _then;

/// Create a copy of SynastryTurnOpenState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? turn = freezed,Object? error = freezed,}) {
  return _then(_SynastryTurnOpenState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,turn: freezed == turn ? _self.turn : turn // ignore: cast_nullable_to_non_nullable
as SynastryTurn?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,
  ));
}


}

// dart format on
