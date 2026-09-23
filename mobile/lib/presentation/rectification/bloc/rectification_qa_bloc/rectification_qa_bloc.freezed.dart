// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rectification_qa_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RectificationQaEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificationQaEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RectificationQaEvent()';
}


}

/// @nodoc
class $RectificationQaEventCopyWith<$Res>  {
$RectificationQaEventCopyWith(RectificationQaEvent _, $Res Function(RectificationQaEvent) __);
}


/// Adds pattern-matching-related methods to [RectificationQaEvent].
extension RectificationQaEventPatterns on RectificationQaEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( RectificationQaStarted value)?  started,TResult Function( RectificationQaSessionRequested value)?  sessionRequested,TResult Function( RectificationQaAnswerSubmitted value)?  answerSubmitted,TResult Function( RectificationQaApplyRequested value)?  applyRequested,TResult Function( RectificationQaAnswerRetryRequested value)?  answerRetryRequested,required TResult orElse(),}){
final _that = this;
switch (_that) {
case RectificationQaStarted() when started != null:
return started(_that);case RectificationQaSessionRequested() when sessionRequested != null:
return sessionRequested(_that);case RectificationQaAnswerSubmitted() when answerSubmitted != null:
return answerSubmitted(_that);case RectificationQaApplyRequested() when applyRequested != null:
return applyRequested(_that);case RectificationQaAnswerRetryRequested() when answerRetryRequested != null:
return answerRetryRequested(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( RectificationQaStarted value)  started,required TResult Function( RectificationQaSessionRequested value)  sessionRequested,required TResult Function( RectificationQaAnswerSubmitted value)  answerSubmitted,required TResult Function( RectificationQaApplyRequested value)  applyRequested,required TResult Function( RectificationQaAnswerRetryRequested value)  answerRetryRequested,}){
final _that = this;
switch (_that) {
case RectificationQaStarted():
return started(_that);case RectificationQaSessionRequested():
return sessionRequested(_that);case RectificationQaAnswerSubmitted():
return answerSubmitted(_that);case RectificationQaApplyRequested():
return applyRequested(_that);case RectificationQaAnswerRetryRequested():
return answerRetryRequested(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( RectificationQaStarted value)?  started,TResult? Function( RectificationQaSessionRequested value)?  sessionRequested,TResult? Function( RectificationQaAnswerSubmitted value)?  answerSubmitted,TResult? Function( RectificationQaApplyRequested value)?  applyRequested,TResult? Function( RectificationQaAnswerRetryRequested value)?  answerRetryRequested,}){
final _that = this;
switch (_that) {
case RectificationQaStarted() when started != null:
return started(_that);case RectificationQaSessionRequested() when sessionRequested != null:
return sessionRequested(_that);case RectificationQaAnswerSubmitted() when answerSubmitted != null:
return answerSubmitted(_that);case RectificationQaApplyRequested() when applyRequested != null:
return applyRequested(_that);case RectificationQaAnswerRetryRequested() when answerRetryRequested != null:
return answerRetryRequested(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String sessionId)?  started,TResult Function( RectificationQaStartArgs args)?  sessionRequested,TResult Function( String message)?  answerSubmitted,TResult Function( String proposedTimeId)?  applyRequested,TResult Function( String messageId)?  answerRetryRequested,required TResult orElse(),}) {final _that = this;
switch (_that) {
case RectificationQaStarted() when started != null:
return started(_that.sessionId);case RectificationQaSessionRequested() when sessionRequested != null:
return sessionRequested(_that.args);case RectificationQaAnswerSubmitted() when answerSubmitted != null:
return answerSubmitted(_that.message);case RectificationQaApplyRequested() when applyRequested != null:
return applyRequested(_that.proposedTimeId);case RectificationQaAnswerRetryRequested() when answerRetryRequested != null:
return answerRetryRequested(_that.messageId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String sessionId)  started,required TResult Function( RectificationQaStartArgs args)  sessionRequested,required TResult Function( String message)  answerSubmitted,required TResult Function( String proposedTimeId)  applyRequested,required TResult Function( String messageId)  answerRetryRequested,}) {final _that = this;
switch (_that) {
case RectificationQaStarted():
return started(_that.sessionId);case RectificationQaSessionRequested():
return sessionRequested(_that.args);case RectificationQaAnswerSubmitted():
return answerSubmitted(_that.message);case RectificationQaApplyRequested():
return applyRequested(_that.proposedTimeId);case RectificationQaAnswerRetryRequested():
return answerRetryRequested(_that.messageId);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String sessionId)?  started,TResult? Function( RectificationQaStartArgs args)?  sessionRequested,TResult? Function( String message)?  answerSubmitted,TResult? Function( String proposedTimeId)?  applyRequested,TResult? Function( String messageId)?  answerRetryRequested,}) {final _that = this;
switch (_that) {
case RectificationQaStarted() when started != null:
return started(_that.sessionId);case RectificationQaSessionRequested() when sessionRequested != null:
return sessionRequested(_that.args);case RectificationQaAnswerSubmitted() when answerSubmitted != null:
return answerSubmitted(_that.message);case RectificationQaApplyRequested() when applyRequested != null:
return applyRequested(_that.proposedTimeId);case RectificationQaAnswerRetryRequested() when answerRetryRequested != null:
return answerRetryRequested(_that.messageId);case _:
  return null;

}
}

}

/// @nodoc


class RectificationQaStarted implements RectificationQaEvent {
  const RectificationQaStarted(this.sessionId);
  

 final  String sessionId;

/// Create a copy of RectificationQaEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RectificationQaStartedCopyWith<RectificationQaStarted> get copyWith => _$RectificationQaStartedCopyWithImpl<RectificationQaStarted>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificationQaStarted&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,sessionId);
}

@override
String toString() {
    return 'RectificationQaEvent.started(sessionId: $sessionId)';
}


}

/// @nodoc
abstract mixin class $RectificationQaStartedCopyWith<$Res> implements $RectificationQaEventCopyWith<$Res> {
  factory $RectificationQaStartedCopyWith(RectificationQaStarted value, $Res Function(RectificationQaStarted) _then) = _$RectificationQaStartedCopyWithImpl;
@useResult
$Res call({
 String sessionId
});




}
/// @nodoc
class _$RectificationQaStartedCopyWithImpl<$Res>
    implements $RectificationQaStartedCopyWith<$Res> {
  _$RectificationQaStartedCopyWithImpl(this._self, this._then);

  final RectificationQaStarted _self;
  final $Res Function(RectificationQaStarted) _then;

/// Create a copy of RectificationQaEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? sessionId = null,}) {
  return _then(RectificationQaStarted(
null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class RectificationQaSessionRequested implements RectificationQaEvent {
  const RectificationQaSessionRequested(this.args);
  

 final  RectificationQaStartArgs args;

/// Create a copy of RectificationQaEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RectificationQaSessionRequestedCopyWith<RectificationQaSessionRequested> get copyWith => _$RectificationQaSessionRequestedCopyWithImpl<RectificationQaSessionRequested>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificationQaSessionRequested&&(identical(other.args, args) || other.args == args));
}


@override
int get hashCode {
    return Object.hash(runtimeType,args);
}

@override
String toString() {
    return 'RectificationQaEvent.sessionRequested(args: $args)';
}


}

/// @nodoc
abstract mixin class $RectificationQaSessionRequestedCopyWith<$Res> implements $RectificationQaEventCopyWith<$Res> {
  factory $RectificationQaSessionRequestedCopyWith(RectificationQaSessionRequested value, $Res Function(RectificationQaSessionRequested) _then) = _$RectificationQaSessionRequestedCopyWithImpl;
@useResult
$Res call({
 RectificationQaStartArgs args
});




}
/// @nodoc
class _$RectificationQaSessionRequestedCopyWithImpl<$Res>
    implements $RectificationQaSessionRequestedCopyWith<$Res> {
  _$RectificationQaSessionRequestedCopyWithImpl(this._self, this._then);

  final RectificationQaSessionRequested _self;
  final $Res Function(RectificationQaSessionRequested) _then;

/// Create a copy of RectificationQaEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? args = null,}) {
  return _then(RectificationQaSessionRequested(
null == args ? _self.args : args // ignore: cast_nullable_to_non_nullable
as RectificationQaStartArgs,
  ));
}


}

/// @nodoc


class RectificationQaAnswerSubmitted implements RectificationQaEvent {
  const RectificationQaAnswerSubmitted(this.message);
  

 final  String message;

/// Create a copy of RectificationQaEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RectificationQaAnswerSubmittedCopyWith<RectificationQaAnswerSubmitted> get copyWith => _$RectificationQaAnswerSubmittedCopyWithImpl<RectificationQaAnswerSubmitted>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificationQaAnswerSubmitted&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'RectificationQaEvent.answerSubmitted(message: $message)';
}


}

/// @nodoc
abstract mixin class $RectificationQaAnswerSubmittedCopyWith<$Res> implements $RectificationQaEventCopyWith<$Res> {
  factory $RectificationQaAnswerSubmittedCopyWith(RectificationQaAnswerSubmitted value, $Res Function(RectificationQaAnswerSubmitted) _then) = _$RectificationQaAnswerSubmittedCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$RectificationQaAnswerSubmittedCopyWithImpl<$Res>
    implements $RectificationQaAnswerSubmittedCopyWith<$Res> {
  _$RectificationQaAnswerSubmittedCopyWithImpl(this._self, this._then);

  final RectificationQaAnswerSubmitted _self;
  final $Res Function(RectificationQaAnswerSubmitted) _then;

/// Create a copy of RectificationQaEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(RectificationQaAnswerSubmitted(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class RectificationQaApplyRequested implements RectificationQaEvent {
  const RectificationQaApplyRequested(this.proposedTimeId);
  

 final  String proposedTimeId;

/// Create a copy of RectificationQaEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RectificationQaApplyRequestedCopyWith<RectificationQaApplyRequested> get copyWith => _$RectificationQaApplyRequestedCopyWithImpl<RectificationQaApplyRequested>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificationQaApplyRequested&&(identical(other.proposedTimeId, proposedTimeId) || other.proposedTimeId == proposedTimeId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,proposedTimeId);
}

@override
String toString() {
    return 'RectificationQaEvent.applyRequested(proposedTimeId: $proposedTimeId)';
}


}

/// @nodoc
abstract mixin class $RectificationQaApplyRequestedCopyWith<$Res> implements $RectificationQaEventCopyWith<$Res> {
  factory $RectificationQaApplyRequestedCopyWith(RectificationQaApplyRequested value, $Res Function(RectificationQaApplyRequested) _then) = _$RectificationQaApplyRequestedCopyWithImpl;
@useResult
$Res call({
 String proposedTimeId
});




}
/// @nodoc
class _$RectificationQaApplyRequestedCopyWithImpl<$Res>
    implements $RectificationQaApplyRequestedCopyWith<$Res> {
  _$RectificationQaApplyRequestedCopyWithImpl(this._self, this._then);

  final RectificationQaApplyRequested _self;
  final $Res Function(RectificationQaApplyRequested) _then;

/// Create a copy of RectificationQaEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? proposedTimeId = null,}) {
  return _then(RectificationQaApplyRequested(
null == proposedTimeId ? _self.proposedTimeId : proposedTimeId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class RectificationQaAnswerRetryRequested implements RectificationQaEvent {
  const RectificationQaAnswerRetryRequested(this.messageId);
  

 final  String messageId;

/// Create a copy of RectificationQaEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RectificationQaAnswerRetryRequestedCopyWith<RectificationQaAnswerRetryRequested> get copyWith => _$RectificationQaAnswerRetryRequestedCopyWithImpl<RectificationQaAnswerRetryRequested>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificationQaAnswerRetryRequested&&(identical(other.messageId, messageId) || other.messageId == messageId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,messageId);
}

@override
String toString() {
    return 'RectificationQaEvent.answerRetryRequested(messageId: $messageId)';
}


}

/// @nodoc
abstract mixin class $RectificationQaAnswerRetryRequestedCopyWith<$Res> implements $RectificationQaEventCopyWith<$Res> {
  factory $RectificationQaAnswerRetryRequestedCopyWith(RectificationQaAnswerRetryRequested value, $Res Function(RectificationQaAnswerRetryRequested) _then) = _$RectificationQaAnswerRetryRequestedCopyWithImpl;
@useResult
$Res call({
 String messageId
});




}
/// @nodoc
class _$RectificationQaAnswerRetryRequestedCopyWithImpl<$Res>
    implements $RectificationQaAnswerRetryRequestedCopyWith<$Res> {
  _$RectificationQaAnswerRetryRequestedCopyWithImpl(this._self, this._then);

  final RectificationQaAnswerRetryRequested _self;
  final $Res Function(RectificationQaAnswerRetryRequested) _then;

/// Create a copy of RectificationQaEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? messageId = null,}) {
  return _then(RectificationQaAnswerRetryRequested(
null == messageId ? _self.messageId : messageId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$RectificationQaState {

/// Empty until a session exists: adopted from the
/// `RectificationSessionStartedTurnEvent` on the `sessionRequested`
/// path, or supplied up front by `started` on a deep link.
 String get sessionId;/// First-load phase: loading the session's opening turn.
 AppBlocStatus get status;/// One answer-turn round-trip phase, independent of [status] so a
/// send failure never re-triggers the first-load loading UI.
 AppBlocStatus get sendStatus; List<RectificationMessage> get messages; List<ProposedTime> get proposedTimes;/// SRS `REQ-RECT-05`'s dynamic-turn counter, shown as `n/14` in the
/// eyebrow row and bounded by [RectificationConstants.maxQuestions].
 int get answeredCount;/// The apply confirm sheet's `REQ-RECT-02` round-trip phase, independent
/// of [status]/[sendStatus] so it never re-triggers the first-load or
/// per-turn loading UI.
 AppBlocStatus get applyStatus; ApiException? get error;
/// Create a copy of RectificationQaState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RectificationQaStateCopyWith<RectificationQaState> get copyWith => _$RectificationQaStateCopyWithImpl<RectificationQaState>(this as RectificationQaState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RectificationQaState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificationQaState&&(identical(other.sessionId, _this.sessionId) || other.sessionId == _this.sessionId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.sendStatus, _this.sendStatus) || other.sendStatus == _this.sendStatus)&&const DeepCollectionEquality().equals(other.messages, _this.messages)&&const DeepCollectionEquality().equals(other.proposedTimes, _this.proposedTimes)&&(identical(other.answeredCount, _this.answeredCount) || other.answeredCount == _this.answeredCount)&&(identical(other.applyStatus, _this.applyStatus) || other.applyStatus == _this.applyStatus)&&(identical(other.error, _this.error) || other.error == _this.error));
}


@override
int get hashCode {
  final _this = this as RectificationQaState;
  return Object.hash(runtimeType,_this.sessionId,_this.status,_this.sendStatus,const DeepCollectionEquality().hash(_this.messages),const DeepCollectionEquality().hash(_this.proposedTimes),_this.answeredCount,_this.applyStatus,_this.error);
}

@override
String toString() {
  final _this = this as RectificationQaState;
  return 'RectificationQaState(sessionId: ${_this.sessionId}, status: ${_this.status}, sendStatus: ${_this.sendStatus}, messages: ${_this.messages}, proposedTimes: ${_this.proposedTimes}, answeredCount: ${_this.answeredCount}, applyStatus: ${_this.applyStatus}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $RectificationQaStateCopyWith<$Res>  {
  factory $RectificationQaStateCopyWith(RectificationQaState value, $Res Function(RectificationQaState) _then) = _$RectificationQaStateCopyWithImpl;
@useResult
$Res call({
 String sessionId, AppBlocStatus status, AppBlocStatus sendStatus, List<RectificationMessage> messages, List<ProposedTime> proposedTimes, int answeredCount, AppBlocStatus applyStatus, ApiException? error
});




}
/// @nodoc
class _$RectificationQaStateCopyWithImpl<$Res>
    implements $RectificationQaStateCopyWith<$Res> {
  _$RectificationQaStateCopyWithImpl(this._self, this._then);

  final RectificationQaState _self;
  final $Res Function(RectificationQaState) _then;

/// Create a copy of RectificationQaState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sessionId = null,Object? status = null,Object? sendStatus = null,Object? messages = null,Object? proposedTimes = null,Object? answeredCount = null,Object? applyStatus = null,Object? error = freezed,}) {
  return _then(RectificationQaState(
sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,sendStatus: null == sendStatus ? _self.sendStatus : sendStatus // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,messages: null == messages ? _self.messages : messages // ignore: cast_nullable_to_non_nullable
as List<RectificationMessage>,proposedTimes: null == proposedTimes ? _self.proposedTimes : proposedTimes // ignore: cast_nullable_to_non_nullable
as List<ProposedTime>,answeredCount: null == answeredCount ? _self.answeredCount : answeredCount // ignore: cast_nullable_to_non_nullable
as int,applyStatus: null == applyStatus ? _self.applyStatus : applyStatus // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,
  ));
}

}


/// Adds pattern-matching-related methods to [RectificationQaState].
extension RectificationQaStatePatterns on RectificationQaState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RectificationQaState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RectificationQaState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RectificationQaState value)  $default,){
final _that = this;
switch (_that) {
case _RectificationQaState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RectificationQaState value)?  $default,){
final _that = this;
switch (_that) {
case _RectificationQaState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String sessionId,  AppBlocStatus status,  AppBlocStatus sendStatus,  List<RectificationMessage> messages,  List<ProposedTime> proposedTimes,  int answeredCount,  AppBlocStatus applyStatus,  ApiException? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RectificationQaState() when $default != null:
return $default(_that.sessionId,_that.status,_that.sendStatus,_that.messages,_that.proposedTimes,_that.answeredCount,_that.applyStatus,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String sessionId,  AppBlocStatus status,  AppBlocStatus sendStatus,  List<RectificationMessage> messages,  List<ProposedTime> proposedTimes,  int answeredCount,  AppBlocStatus applyStatus,  ApiException? error)  $default,) {final _that = this;
switch (_that) {
case _RectificationQaState():
return $default(_that.sessionId,_that.status,_that.sendStatus,_that.messages,_that.proposedTimes,_that.answeredCount,_that.applyStatus,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String sessionId,  AppBlocStatus status,  AppBlocStatus sendStatus,  List<RectificationMessage> messages,  List<ProposedTime> proposedTimes,  int answeredCount,  AppBlocStatus applyStatus,  ApiException? error)?  $default,) {final _that = this;
switch (_that) {
case _RectificationQaState() when $default != null:
return $default(_that.sessionId,_that.status,_that.sendStatus,_that.messages,_that.proposedTimes,_that.answeredCount,_that.applyStatus,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class _RectificationQaState implements RectificationQaState {
  const _RectificationQaState({required this.sessionId, this.status = AppBlocStatus.initial, this.sendStatus = AppBlocStatus.initial,  List<RectificationMessage> messages = const <RectificationMessage>[],  List<ProposedTime> proposedTimes = const <ProposedTime>[], this.answeredCount = 0, this.applyStatus = AppBlocStatus.initial, this.error}): _messages = messages,_proposedTimes = proposedTimes;
  

/// Empty until a session exists: adopted from the
/// `RectificationSessionStartedTurnEvent` on the `sessionRequested`
/// path, or supplied up front by `started` on a deep link.
@override final  String sessionId;
/// First-load phase: loading the session's opening turn.
@override@JsonKey() final  AppBlocStatus status;
/// One answer-turn round-trip phase, independent of [status] so a
/// send failure never re-triggers the first-load loading UI.
@override@JsonKey() final  AppBlocStatus sendStatus;
 final  List<RectificationMessage> _messages;
@override@JsonKey() List<RectificationMessage> get messages {
  if (_messages is EqualUnmodifiableListView) return _messages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_messages);
}

 final  List<ProposedTime> _proposedTimes;
@override@JsonKey() List<ProposedTime> get proposedTimes {
  if (_proposedTimes is EqualUnmodifiableListView) return _proposedTimes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_proposedTimes);
}

/// SRS `REQ-RECT-05`'s dynamic-turn counter, shown as `n/14` in the
/// eyebrow row and bounded by [RectificationConstants.maxQuestions].
@override@JsonKey() final  int answeredCount;
/// The apply confirm sheet's `REQ-RECT-02` round-trip phase, independent
/// of [status]/[sendStatus] so it never re-triggers the first-load or
/// per-turn loading UI.
@override@JsonKey() final  AppBlocStatus applyStatus;
@override final  ApiException? error;

/// Create a copy of RectificationQaState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RectificationQaStateCopyWith<_RectificationQaState> get copyWith => __$RectificationQaStateCopyWithImpl<_RectificationQaState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RectificationQaState&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.status, status) || other.status == status)&&(identical(other.sendStatus, sendStatus) || other.sendStatus == sendStatus)&&const DeepCollectionEquality().equals(other.messages, _messages)&&const DeepCollectionEquality().equals(other.proposedTimes, _proposedTimes)&&(identical(other.answeredCount, answeredCount) || other.answeredCount == answeredCount)&&(identical(other.applyStatus, applyStatus) || other.applyStatus == applyStatus)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,sessionId,status,sendStatus,const DeepCollectionEquality().hash(_messages),const DeepCollectionEquality().hash(_proposedTimes),answeredCount,applyStatus,error);
}

@override
String toString() {
    return 'RectificationQaState(sessionId: $sessionId, status: $status, sendStatus: $sendStatus, messages: $messages, proposedTimes: $proposedTimes, answeredCount: $answeredCount, applyStatus: $applyStatus, error: $error)';
}


}

/// @nodoc
abstract mixin class _$RectificationQaStateCopyWith<$Res> implements $RectificationQaStateCopyWith<$Res> {
  factory _$RectificationQaStateCopyWith(_RectificationQaState value, $Res Function(_RectificationQaState) _then) = __$RectificationQaStateCopyWithImpl;
@override @useResult
$Res call({
 String sessionId, AppBlocStatus status, AppBlocStatus sendStatus, List<RectificationMessage> messages, List<ProposedTime> proposedTimes, int answeredCount, AppBlocStatus applyStatus, ApiException? error
});




}
/// @nodoc
class __$RectificationQaStateCopyWithImpl<$Res>
    implements _$RectificationQaStateCopyWith<$Res> {
  __$RectificationQaStateCopyWithImpl(this._self, this._then);

  final _RectificationQaState _self;
  final $Res Function(_RectificationQaState) _then;

/// Create a copy of RectificationQaState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sessionId = null,Object? status = null,Object? sendStatus = null,Object? messages = null,Object? proposedTimes = null,Object? answeredCount = null,Object? applyStatus = null,Object? error = freezed,}) {
  return _then(_RectificationQaState(
sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,sendStatus: null == sendStatus ? _self.sendStatus : sendStatus // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,messages: null == messages ? _self._messages : messages // ignore: cast_nullable_to_non_nullable
as List<RectificationMessage>,proposedTimes: null == proposedTimes ? _self._proposedTimes : proposedTimes // ignore: cast_nullable_to_non_nullable
as List<ProposedTime>,answeredCount: null == answeredCount ? _self.answeredCount : answeredCount // ignore: cast_nullable_to_non_nullable
as int,applyStatus: null == applyStatus ? _self.applyStatus : applyStatus // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,
  ));
}


}

// dart format on
