// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ask_read_reply_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AskReadReplyEvent {

 String get turnId;
/// Create a copy of AskReadReplyEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AskReadReplyEventCopyWith<AskReadReplyEvent> get copyWith => _$AskReadReplyEventCopyWithImpl<AskReadReplyEvent>(this as AskReadReplyEvent, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AskReadReplyEvent&&(identical(other.turnId, turnId) || other.turnId == turnId));
}


@override
int get hashCode => Object.hash(runtimeType,turnId);

@override
String toString() {
  return 'AskReadReplyEvent(turnId: $turnId)';
}


}

/// @nodoc
abstract mixin class $AskReadReplyEventCopyWith<$Res>  {
  factory $AskReadReplyEventCopyWith(AskReadReplyEvent value, $Res Function(AskReadReplyEvent) _then) = _$AskReadReplyEventCopyWithImpl;
@useResult
$Res call({
 String turnId
});




}
/// @nodoc
class _$AskReadReplyEventCopyWithImpl<$Res>
    implements $AskReadReplyEventCopyWith<$Res> {
  _$AskReadReplyEventCopyWithImpl(this._self, this._then);

  final AskReadReplyEvent _self;
  final $Res Function(AskReadReplyEvent) _then;

/// Create a copy of AskReadReplyEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? turnId = null,}) {
  return _then(_self.copyWith(
turnId: null == turnId ? _self.turnId : turnId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AskReadReplyEvent].
extension AskReadReplyEventPatterns on AskReadReplyEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AskReadReplyStarted value)?  started,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AskReadReplyStarted() when started != null:
return started(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AskReadReplyStarted value)  started,}){
final _that = this;
switch (_that) {
case AskReadReplyStarted():
return started(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AskReadReplyStarted value)?  started,}){
final _that = this;
switch (_that) {
case AskReadReplyStarted() when started != null:
return started(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String turnId)?  started,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AskReadReplyStarted() when started != null:
return started(_that.turnId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String turnId)  started,}) {final _that = this;
switch (_that) {
case AskReadReplyStarted():
return started(_that.turnId);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String turnId)?  started,}) {final _that = this;
switch (_that) {
case AskReadReplyStarted() when started != null:
return started(_that.turnId);case _:
  return null;

}
}

}

/// @nodoc


class AskReadReplyStarted implements AskReadReplyEvent {
  const AskReadReplyStarted(this.turnId);
  

@override final  String turnId;

/// Create a copy of AskReadReplyEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AskReadReplyStartedCopyWith<AskReadReplyStarted> get copyWith => _$AskReadReplyStartedCopyWithImpl<AskReadReplyStarted>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AskReadReplyStarted&&(identical(other.turnId, turnId) || other.turnId == turnId));
}


@override
int get hashCode => Object.hash(runtimeType,turnId);

@override
String toString() {
  return 'AskReadReplyEvent.started(turnId: $turnId)';
}


}

/// @nodoc
abstract mixin class $AskReadReplyStartedCopyWith<$Res> implements $AskReadReplyEventCopyWith<$Res> {
  factory $AskReadReplyStartedCopyWith(AskReadReplyStarted value, $Res Function(AskReadReplyStarted) _then) = _$AskReadReplyStartedCopyWithImpl;
@override @useResult
$Res call({
 String turnId
});




}
/// @nodoc
class _$AskReadReplyStartedCopyWithImpl<$Res>
    implements $AskReadReplyStartedCopyWith<$Res> {
  _$AskReadReplyStartedCopyWithImpl(this._self, this._then);

  final AskReadReplyStarted _self;
  final $Res Function(AskReadReplyStarted) _then;

/// Create a copy of AskReadReplyEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? turnId = null,}) {
  return _then(AskReadReplyStarted(
null == turnId ? _self.turnId : turnId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$AskReadReplyState {

 AppBlocStatus get status; AskTurnEntity? get turn; ApiException? get error;
/// Create a copy of AskReadReplyState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AskReadReplyStateCopyWith<AskReadReplyState> get copyWith => _$AskReadReplyStateCopyWithImpl<AskReadReplyState>(this as AskReadReplyState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AskReadReplyState&&(identical(other.status, status) || other.status == status)&&(identical(other.turn, turn) || other.turn == turn)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode => Object.hash(runtimeType,status,turn,error);

@override
String toString() {
  return 'AskReadReplyState(status: $status, turn: $turn, error: $error)';
}


}

/// @nodoc
abstract mixin class $AskReadReplyStateCopyWith<$Res>  {
  factory $AskReadReplyStateCopyWith(AskReadReplyState value, $Res Function(AskReadReplyState) _then) = _$AskReadReplyStateCopyWithImpl;
@useResult
$Res call({
 AppBlocStatus status, AskTurnEntity? turn, ApiException? error
});


$AskTurnEntityCopyWith<$Res>? get turn;

}
/// @nodoc
class _$AskReadReplyStateCopyWithImpl<$Res>
    implements $AskReadReplyStateCopyWith<$Res> {
  _$AskReadReplyStateCopyWithImpl(this._self, this._then);

  final AskReadReplyState _self;
  final $Res Function(AskReadReplyState) _then;

/// Create a copy of AskReadReplyState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? turn = freezed,Object? error = freezed,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,turn: freezed == turn ? _self.turn : turn // ignore: cast_nullable_to_non_nullable
as AskTurnEntity?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,
  ));
}
/// Create a copy of AskReadReplyState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AskTurnEntityCopyWith<$Res>? get turn {
    if (_self.turn == null) {
    return null;
  }

  return $AskTurnEntityCopyWith<$Res>(_self.turn!, (value) {
    return _then(_self.copyWith(turn: value));
  });
}
}


/// Adds pattern-matching-related methods to [AskReadReplyState].
extension AskReadReplyStatePatterns on AskReadReplyState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AskReadReplyState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AskReadReplyState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AskReadReplyState value)  $default,){
final _that = this;
switch (_that) {
case _AskReadReplyState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AskReadReplyState value)?  $default,){
final _that = this;
switch (_that) {
case _AskReadReplyState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AppBlocStatus status,  AskTurnEntity? turn,  ApiException? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AskReadReplyState() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AppBlocStatus status,  AskTurnEntity? turn,  ApiException? error)  $default,) {final _that = this;
switch (_that) {
case _AskReadReplyState():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AppBlocStatus status,  AskTurnEntity? turn,  ApiException? error)?  $default,) {final _that = this;
switch (_that) {
case _AskReadReplyState() when $default != null:
return $default(_that.status,_that.turn,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class _AskReadReplyState implements AskReadReplyState {
  const _AskReadReplyState({this.status = AppBlocStatus.initial, this.turn, this.error});
  

@override@JsonKey() final  AppBlocStatus status;
@override final  AskTurnEntity? turn;
@override final  ApiException? error;

/// Create a copy of AskReadReplyState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AskReadReplyStateCopyWith<_AskReadReplyState> get copyWith => __$AskReadReplyStateCopyWithImpl<_AskReadReplyState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AskReadReplyState&&(identical(other.status, status) || other.status == status)&&(identical(other.turn, turn) || other.turn == turn)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode => Object.hash(runtimeType,status,turn,error);

@override
String toString() {
  return 'AskReadReplyState(status: $status, turn: $turn, error: $error)';
}


}

/// @nodoc
abstract mixin class _$AskReadReplyStateCopyWith<$Res> implements $AskReadReplyStateCopyWith<$Res> {
  factory _$AskReadReplyStateCopyWith(_AskReadReplyState value, $Res Function(_AskReadReplyState) _then) = __$AskReadReplyStateCopyWithImpl;
@override @useResult
$Res call({
 AppBlocStatus status, AskTurnEntity? turn, ApiException? error
});


@override $AskTurnEntityCopyWith<$Res>? get turn;

}
/// @nodoc
class __$AskReadReplyStateCopyWithImpl<$Res>
    implements _$AskReadReplyStateCopyWith<$Res> {
  __$AskReadReplyStateCopyWithImpl(this._self, this._then);

  final _AskReadReplyState _self;
  final $Res Function(_AskReadReplyState) _then;

/// Create a copy of AskReadReplyState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? turn = freezed,Object? error = freezed,}) {
  return _then(_AskReadReplyState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,turn: freezed == turn ? _self.turn : turn // ignore: cast_nullable_to_non_nullable
as AskTurnEntity?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,
  ));
}

/// Create a copy of AskReadReplyState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AskTurnEntityCopyWith<$Res>? get turn {
    if (_self.turn == null) {
    return null;
  }

  return $AskTurnEntityCopyWith<$Res>(_self.turn!, (value) {
    return _then(_self.copyWith(turn: value));
  });
}
}

// dart format on
