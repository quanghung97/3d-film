// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rectification_swap_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RectificationSwapEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificationSwapEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RectificationSwapEvent()';
}


}

/// @nodoc
class $RectificationSwapEventCopyWith<$Res>  {
$RectificationSwapEventCopyWith(RectificationSwapEvent _, $Res Function(RectificationSwapEvent) __);
}


/// Adds pattern-matching-related methods to [RectificationSwapEvent].
extension RectificationSwapEventPatterns on RectificationSwapEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( RectificationSwapStarted value)?  started,TResult Function( RectificationSwapOptionSelected value)?  optionSelected,TResult Function( RectificationSwapApplyRequested value)?  applyRequested,required TResult orElse(),}){
final _that = this;
switch (_that) {
case RectificationSwapStarted() when started != null:
return started(_that);case RectificationSwapOptionSelected() when optionSelected != null:
return optionSelected(_that);case RectificationSwapApplyRequested() when applyRequested != null:
return applyRequested(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( RectificationSwapStarted value)  started,required TResult Function( RectificationSwapOptionSelected value)  optionSelected,required TResult Function( RectificationSwapApplyRequested value)  applyRequested,}){
final _that = this;
switch (_that) {
case RectificationSwapStarted():
return started(_that);case RectificationSwapOptionSelected():
return optionSelected(_that);case RectificationSwapApplyRequested():
return applyRequested(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( RectificationSwapStarted value)?  started,TResult? Function( RectificationSwapOptionSelected value)?  optionSelected,TResult? Function( RectificationSwapApplyRequested value)?  applyRequested,}){
final _that = this;
switch (_that) {
case RectificationSwapStarted() when started != null:
return started(_that);case RectificationSwapOptionSelected() when optionSelected != null:
return optionSelected(_that);case RectificationSwapApplyRequested() when applyRequested != null:
return applyRequested(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String sessionId)?  started,TResult Function( String proposedTimeId)?  optionSelected,TResult Function()?  applyRequested,required TResult orElse(),}) {final _that = this;
switch (_that) {
case RectificationSwapStarted() when started != null:
return started(_that.sessionId);case RectificationSwapOptionSelected() when optionSelected != null:
return optionSelected(_that.proposedTimeId);case RectificationSwapApplyRequested() when applyRequested != null:
return applyRequested();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String sessionId)  started,required TResult Function( String proposedTimeId)  optionSelected,required TResult Function()  applyRequested,}) {final _that = this;
switch (_that) {
case RectificationSwapStarted():
return started(_that.sessionId);case RectificationSwapOptionSelected():
return optionSelected(_that.proposedTimeId);case RectificationSwapApplyRequested():
return applyRequested();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String sessionId)?  started,TResult? Function( String proposedTimeId)?  optionSelected,TResult? Function()?  applyRequested,}) {final _that = this;
switch (_that) {
case RectificationSwapStarted() when started != null:
return started(_that.sessionId);case RectificationSwapOptionSelected() when optionSelected != null:
return optionSelected(_that.proposedTimeId);case RectificationSwapApplyRequested() when applyRequested != null:
return applyRequested();case _:
  return null;

}
}

}

/// @nodoc


class RectificationSwapStarted implements RectificationSwapEvent {
  const RectificationSwapStarted(this.sessionId);
  

 final  String sessionId;

/// Create a copy of RectificationSwapEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RectificationSwapStartedCopyWith<RectificationSwapStarted> get copyWith => _$RectificationSwapStartedCopyWithImpl<RectificationSwapStarted>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificationSwapStarted&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,sessionId);
}

@override
String toString() {
    return 'RectificationSwapEvent.started(sessionId: $sessionId)';
}


}

/// @nodoc
abstract mixin class $RectificationSwapStartedCopyWith<$Res> implements $RectificationSwapEventCopyWith<$Res> {
  factory $RectificationSwapStartedCopyWith(RectificationSwapStarted value, $Res Function(RectificationSwapStarted) _then) = _$RectificationSwapStartedCopyWithImpl;
@useResult
$Res call({
 String sessionId
});




}
/// @nodoc
class _$RectificationSwapStartedCopyWithImpl<$Res>
    implements $RectificationSwapStartedCopyWith<$Res> {
  _$RectificationSwapStartedCopyWithImpl(this._self, this._then);

  final RectificationSwapStarted _self;
  final $Res Function(RectificationSwapStarted) _then;

/// Create a copy of RectificationSwapEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? sessionId = null,}) {
  return _then(RectificationSwapStarted(
null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class RectificationSwapOptionSelected implements RectificationSwapEvent {
  const RectificationSwapOptionSelected(this.proposedTimeId);
  

 final  String proposedTimeId;

/// Create a copy of RectificationSwapEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RectificationSwapOptionSelectedCopyWith<RectificationSwapOptionSelected> get copyWith => _$RectificationSwapOptionSelectedCopyWithImpl<RectificationSwapOptionSelected>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificationSwapOptionSelected&&(identical(other.proposedTimeId, proposedTimeId) || other.proposedTimeId == proposedTimeId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,proposedTimeId);
}

@override
String toString() {
    return 'RectificationSwapEvent.optionSelected(proposedTimeId: $proposedTimeId)';
}


}

/// @nodoc
abstract mixin class $RectificationSwapOptionSelectedCopyWith<$Res> implements $RectificationSwapEventCopyWith<$Res> {
  factory $RectificationSwapOptionSelectedCopyWith(RectificationSwapOptionSelected value, $Res Function(RectificationSwapOptionSelected) _then) = _$RectificationSwapOptionSelectedCopyWithImpl;
@useResult
$Res call({
 String proposedTimeId
});




}
/// @nodoc
class _$RectificationSwapOptionSelectedCopyWithImpl<$Res>
    implements $RectificationSwapOptionSelectedCopyWith<$Res> {
  _$RectificationSwapOptionSelectedCopyWithImpl(this._self, this._then);

  final RectificationSwapOptionSelected _self;
  final $Res Function(RectificationSwapOptionSelected) _then;

/// Create a copy of RectificationSwapEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? proposedTimeId = null,}) {
  return _then(RectificationSwapOptionSelected(
null == proposedTimeId ? _self.proposedTimeId : proposedTimeId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class RectificationSwapApplyRequested implements RectificationSwapEvent {
  const RectificationSwapApplyRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificationSwapApplyRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RectificationSwapEvent.applyRequested()';
}


}




/// @nodoc
mixin _$RectificationSwapState {

/// Set by the route's path parameter at mount.
 String get sessionId;/// First-load phase: loading the applied session.
 AppBlocStatus get status;/// The loaded session; `null` until [status] is
/// [AppBlocStatus.success].
 RectificationSession? get session;/// The deck's locally selected proposal id, independent of [session]
/// .selectedTimeId until [RectificationSwapEvent.applyRequested]
/// commits it.
 String? get selectedTimeId;/// The `Áp dụng phương án mới` round-trip phase, independent of
/// [status] so an apply failure never re-triggers the first-load
/// loading UI.
 AppBlocStatus get applyStatus; ApiException? get error;
/// Create a copy of RectificationSwapState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RectificationSwapStateCopyWith<RectificationSwapState> get copyWith => _$RectificationSwapStateCopyWithImpl<RectificationSwapState>(this as RectificationSwapState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RectificationSwapState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificationSwapState&&(identical(other.sessionId, _this.sessionId) || other.sessionId == _this.sessionId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.session, _this.session) || other.session == _this.session)&&(identical(other.selectedTimeId, _this.selectedTimeId) || other.selectedTimeId == _this.selectedTimeId)&&(identical(other.applyStatus, _this.applyStatus) || other.applyStatus == _this.applyStatus)&&(identical(other.error, _this.error) || other.error == _this.error));
}


@override
int get hashCode {
  final _this = this as RectificationSwapState;
  return Object.hash(runtimeType,_this.sessionId,_this.status,_this.session,_this.selectedTimeId,_this.applyStatus,_this.error);
}

@override
String toString() {
  final _this = this as RectificationSwapState;
  return 'RectificationSwapState(sessionId: ${_this.sessionId}, status: ${_this.status}, session: ${_this.session}, selectedTimeId: ${_this.selectedTimeId}, applyStatus: ${_this.applyStatus}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $RectificationSwapStateCopyWith<$Res>  {
  factory $RectificationSwapStateCopyWith(RectificationSwapState value, $Res Function(RectificationSwapState) _then) = _$RectificationSwapStateCopyWithImpl;
@useResult
$Res call({
 String sessionId, AppBlocStatus status, RectificationSession? session, String? selectedTimeId, AppBlocStatus applyStatus, ApiException? error
});


$RectificationSessionCopyWith<$Res>? get session;

}
/// @nodoc
class _$RectificationSwapStateCopyWithImpl<$Res>
    implements $RectificationSwapStateCopyWith<$Res> {
  _$RectificationSwapStateCopyWithImpl(this._self, this._then);

  final RectificationSwapState _self;
  final $Res Function(RectificationSwapState) _then;

/// Create a copy of RectificationSwapState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sessionId = null,Object? status = null,Object? session = freezed,Object? selectedTimeId = freezed,Object? applyStatus = null,Object? error = freezed,}) {
  return _then(RectificationSwapState(
sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,session: freezed == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as RectificationSession?,selectedTimeId: freezed == selectedTimeId ? _self.selectedTimeId : selectedTimeId // ignore: cast_nullable_to_non_nullable
as String?,applyStatus: null == applyStatus ? _self.applyStatus : applyStatus // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,
  ));
}
/// Create a copy of RectificationSwapState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RectificationSessionCopyWith<$Res>? get session {
    if (_self.session == null) {
    return null;
  }

  return $RectificationSessionCopyWith<$Res>(_self.session!, (value) {
    return _then(_self.copyWith(session: value));
  });
}
}


/// Adds pattern-matching-related methods to [RectificationSwapState].
extension RectificationSwapStatePatterns on RectificationSwapState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RectificationSwapState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RectificationSwapState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RectificationSwapState value)  $default,){
final _that = this;
switch (_that) {
case _RectificationSwapState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RectificationSwapState value)?  $default,){
final _that = this;
switch (_that) {
case _RectificationSwapState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String sessionId,  AppBlocStatus status,  RectificationSession? session,  String? selectedTimeId,  AppBlocStatus applyStatus,  ApiException? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RectificationSwapState() when $default != null:
return $default(_that.sessionId,_that.status,_that.session,_that.selectedTimeId,_that.applyStatus,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String sessionId,  AppBlocStatus status,  RectificationSession? session,  String? selectedTimeId,  AppBlocStatus applyStatus,  ApiException? error)  $default,) {final _that = this;
switch (_that) {
case _RectificationSwapState():
return $default(_that.sessionId,_that.status,_that.session,_that.selectedTimeId,_that.applyStatus,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String sessionId,  AppBlocStatus status,  RectificationSession? session,  String? selectedTimeId,  AppBlocStatus applyStatus,  ApiException? error)?  $default,) {final _that = this;
switch (_that) {
case _RectificationSwapState() when $default != null:
return $default(_that.sessionId,_that.status,_that.session,_that.selectedTimeId,_that.applyStatus,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class _RectificationSwapState implements RectificationSwapState {
  const _RectificationSwapState({required this.sessionId, this.status = AppBlocStatus.initial, this.session, this.selectedTimeId, this.applyStatus = AppBlocStatus.initial, this.error});
  

/// Set by the route's path parameter at mount.
@override final  String sessionId;
/// First-load phase: loading the applied session.
@override@JsonKey() final  AppBlocStatus status;
/// The loaded session; `null` until [status] is
/// [AppBlocStatus.success].
@override final  RectificationSession? session;
/// The deck's locally selected proposal id, independent of [session]
/// .selectedTimeId until [RectificationSwapEvent.applyRequested]
/// commits it.
@override final  String? selectedTimeId;
/// The `Áp dụng phương án mới` round-trip phase, independent of
/// [status] so an apply failure never re-triggers the first-load
/// loading UI.
@override@JsonKey() final  AppBlocStatus applyStatus;
@override final  ApiException? error;

/// Create a copy of RectificationSwapState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RectificationSwapStateCopyWith<_RectificationSwapState> get copyWith => __$RectificationSwapStateCopyWithImpl<_RectificationSwapState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RectificationSwapState&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.status, status) || other.status == status)&&(identical(other.session, session) || other.session == session)&&(identical(other.selectedTimeId, selectedTimeId) || other.selectedTimeId == selectedTimeId)&&(identical(other.applyStatus, applyStatus) || other.applyStatus == applyStatus)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,sessionId,status,session,selectedTimeId,applyStatus,error);
}

@override
String toString() {
    return 'RectificationSwapState(sessionId: $sessionId, status: $status, session: $session, selectedTimeId: $selectedTimeId, applyStatus: $applyStatus, error: $error)';
}


}

/// @nodoc
abstract mixin class _$RectificationSwapStateCopyWith<$Res> implements $RectificationSwapStateCopyWith<$Res> {
  factory _$RectificationSwapStateCopyWith(_RectificationSwapState value, $Res Function(_RectificationSwapState) _then) = __$RectificationSwapStateCopyWithImpl;
@override @useResult
$Res call({
 String sessionId, AppBlocStatus status, RectificationSession? session, String? selectedTimeId, AppBlocStatus applyStatus, ApiException? error
});


@override $RectificationSessionCopyWith<$Res>? get session;

}
/// @nodoc
class __$RectificationSwapStateCopyWithImpl<$Res>
    implements _$RectificationSwapStateCopyWith<$Res> {
  __$RectificationSwapStateCopyWithImpl(this._self, this._then);

  final _RectificationSwapState _self;
  final $Res Function(_RectificationSwapState) _then;

/// Create a copy of RectificationSwapState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sessionId = null,Object? status = null,Object? session = freezed,Object? selectedTimeId = freezed,Object? applyStatus = null,Object? error = freezed,}) {
  return _then(_RectificationSwapState(
sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,session: freezed == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as RectificationSession?,selectedTimeId: freezed == selectedTimeId ? _self.selectedTimeId : selectedTimeId // ignore: cast_nullable_to_non_nullable
as String?,applyStatus: null == applyStatus ? _self.applyStatus : applyStatus // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,
  ));
}

/// Create a copy of RectificationSwapState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RectificationSessionCopyWith<$Res>? get session {
    if (_self.session == null) {
    return null;
  }

  return $RectificationSessionCopyWith<$Res>(_self.session!, (value) {
    return _then(_self.copyWith(session: value));
  });
}
}

// dart format on
