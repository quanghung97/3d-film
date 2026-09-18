// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'conversation_compose_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ConversationComposeState {

 AppBlocStatus get status;/// One-shot accepted presentation outcome.
 ConversationComposeOutcome? get outcome;/// Typed API failure retained for localized presentation.
 ApiException? get error;/// Accepted server result when submission succeeds.
 SendMessageResult? get result;/// Accepted identity seed used while detail reconciles the server snapshot.
 ConversationAcceptedSeed? get acceptedSeed;/// Id used by the most recent logical submission.
 String? get clientMessageId;/// Optimistic user message displayed immediately after Send.
 PendingConversationMessage? get pendingUserMessage;
/// Create a copy of ConversationComposeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConversationComposeStateCopyWith<ConversationComposeState> get copyWith => _$ConversationComposeStateCopyWithImpl<ConversationComposeState>(this as ConversationComposeState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConversationComposeState&&(identical(other.status, status) || other.status == status)&&(identical(other.outcome, outcome) || other.outcome == outcome)&&(identical(other.error, error) || other.error == error)&&(identical(other.result, result) || other.result == result)&&(identical(other.acceptedSeed, acceptedSeed) || other.acceptedSeed == acceptedSeed)&&(identical(other.clientMessageId, clientMessageId) || other.clientMessageId == clientMessageId)&&(identical(other.pendingUserMessage, pendingUserMessage) || other.pendingUserMessage == pendingUserMessage));
}


@override
int get hashCode => Object.hash(runtimeType,status,outcome,error,result,acceptedSeed,clientMessageId,pendingUserMessage);

@override
String toString() {
  return 'ConversationComposeState(status: $status, outcome: $outcome, error: $error, result: $result, acceptedSeed: $acceptedSeed, clientMessageId: $clientMessageId, pendingUserMessage: $pendingUserMessage)';
}


}

/// @nodoc
abstract mixin class $ConversationComposeStateCopyWith<$Res>  {
  factory $ConversationComposeStateCopyWith(ConversationComposeState value, $Res Function(ConversationComposeState) _then) = _$ConversationComposeStateCopyWithImpl;
@useResult
$Res call({
 AppBlocStatus status, ConversationComposeOutcome? outcome, ApiException? error, SendMessageResult? result, ConversationAcceptedSeed? acceptedSeed, String? clientMessageId, PendingConversationMessage? pendingUserMessage
});


$SendMessageResultCopyWith<$Res>? get result;$ConversationAcceptedSeedCopyWith<$Res>? get acceptedSeed;$PendingConversationMessageCopyWith<$Res>? get pendingUserMessage;

}
/// @nodoc
class _$ConversationComposeStateCopyWithImpl<$Res>
    implements $ConversationComposeStateCopyWith<$Res> {
  _$ConversationComposeStateCopyWithImpl(this._self, this._then);

  final ConversationComposeState _self;
  final $Res Function(ConversationComposeState) _then;

/// Create a copy of ConversationComposeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? outcome = freezed,Object? error = freezed,Object? result = freezed,Object? acceptedSeed = freezed,Object? clientMessageId = freezed,Object? pendingUserMessage = freezed,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,outcome: freezed == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as ConversationComposeOutcome?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,result: freezed == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as SendMessageResult?,acceptedSeed: freezed == acceptedSeed ? _self.acceptedSeed : acceptedSeed // ignore: cast_nullable_to_non_nullable
as ConversationAcceptedSeed?,clientMessageId: freezed == clientMessageId ? _self.clientMessageId : clientMessageId // ignore: cast_nullable_to_non_nullable
as String?,pendingUserMessage: freezed == pendingUserMessage ? _self.pendingUserMessage : pendingUserMessage // ignore: cast_nullable_to_non_nullable
as PendingConversationMessage?,
  ));
}
/// Create a copy of ConversationComposeState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SendMessageResultCopyWith<$Res>? get result {
    if (_self.result == null) {
    return null;
  }

  return $SendMessageResultCopyWith<$Res>(_self.result!, (value) {
    return _then(_self.copyWith(result: value));
  });
}/// Create a copy of ConversationComposeState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConversationAcceptedSeedCopyWith<$Res>? get acceptedSeed {
    if (_self.acceptedSeed == null) {
    return null;
  }

  return $ConversationAcceptedSeedCopyWith<$Res>(_self.acceptedSeed!, (value) {
    return _then(_self.copyWith(acceptedSeed: value));
  });
}/// Create a copy of ConversationComposeState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PendingConversationMessageCopyWith<$Res>? get pendingUserMessage {
    if (_self.pendingUserMessage == null) {
    return null;
  }

  return $PendingConversationMessageCopyWith<$Res>(_self.pendingUserMessage!, (value) {
    return _then(_self.copyWith(pendingUserMessage: value));
  });
}
}


/// Adds pattern-matching-related methods to [ConversationComposeState].
extension ConversationComposeStatePatterns on ConversationComposeState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ConversationComposeState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ConversationComposeState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ConversationComposeState value)  $default,){
final _that = this;
switch (_that) {
case _ConversationComposeState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ConversationComposeState value)?  $default,){
final _that = this;
switch (_that) {
case _ConversationComposeState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AppBlocStatus status,  ConversationComposeOutcome? outcome,  ApiException? error,  SendMessageResult? result,  ConversationAcceptedSeed? acceptedSeed,  String? clientMessageId,  PendingConversationMessage? pendingUserMessage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ConversationComposeState() when $default != null:
return $default(_that.status,_that.outcome,_that.error,_that.result,_that.acceptedSeed,_that.clientMessageId,_that.pendingUserMessage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AppBlocStatus status,  ConversationComposeOutcome? outcome,  ApiException? error,  SendMessageResult? result,  ConversationAcceptedSeed? acceptedSeed,  String? clientMessageId,  PendingConversationMessage? pendingUserMessage)  $default,) {final _that = this;
switch (_that) {
case _ConversationComposeState():
return $default(_that.status,_that.outcome,_that.error,_that.result,_that.acceptedSeed,_that.clientMessageId,_that.pendingUserMessage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AppBlocStatus status,  ConversationComposeOutcome? outcome,  ApiException? error,  SendMessageResult? result,  ConversationAcceptedSeed? acceptedSeed,  String? clientMessageId,  PendingConversationMessage? pendingUserMessage)?  $default,) {final _that = this;
switch (_that) {
case _ConversationComposeState() when $default != null:
return $default(_that.status,_that.outcome,_that.error,_that.result,_that.acceptedSeed,_that.clientMessageId,_that.pendingUserMessage);case _:
  return null;

}
}

}

/// @nodoc


class _ConversationComposeState extends ConversationComposeState {
  const _ConversationComposeState({this.status = AppBlocStatus.initial, this.outcome, this.error, this.result, this.acceptedSeed, this.clientMessageId, this.pendingUserMessage}): super._();
  

@override@JsonKey() final  AppBlocStatus status;
/// One-shot accepted presentation outcome.
@override final  ConversationComposeOutcome? outcome;
/// Typed API failure retained for localized presentation.
@override final  ApiException? error;
/// Accepted server result when submission succeeds.
@override final  SendMessageResult? result;
/// Accepted identity seed used while detail reconciles the server snapshot.
@override final  ConversationAcceptedSeed? acceptedSeed;
/// Id used by the most recent logical submission.
@override final  String? clientMessageId;
/// Optimistic user message displayed immediately after Send.
@override final  PendingConversationMessage? pendingUserMessage;

/// Create a copy of ConversationComposeState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConversationComposeStateCopyWith<_ConversationComposeState> get copyWith => __$ConversationComposeStateCopyWithImpl<_ConversationComposeState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConversationComposeState&&(identical(other.status, status) || other.status == status)&&(identical(other.outcome, outcome) || other.outcome == outcome)&&(identical(other.error, error) || other.error == error)&&(identical(other.result, result) || other.result == result)&&(identical(other.acceptedSeed, acceptedSeed) || other.acceptedSeed == acceptedSeed)&&(identical(other.clientMessageId, clientMessageId) || other.clientMessageId == clientMessageId)&&(identical(other.pendingUserMessage, pendingUserMessage) || other.pendingUserMessage == pendingUserMessage));
}


@override
int get hashCode => Object.hash(runtimeType,status,outcome,error,result,acceptedSeed,clientMessageId,pendingUserMessage);

@override
String toString() {
  return 'ConversationComposeState(status: $status, outcome: $outcome, error: $error, result: $result, acceptedSeed: $acceptedSeed, clientMessageId: $clientMessageId, pendingUserMessage: $pendingUserMessage)';
}


}

/// @nodoc
abstract mixin class _$ConversationComposeStateCopyWith<$Res> implements $ConversationComposeStateCopyWith<$Res> {
  factory _$ConversationComposeStateCopyWith(_ConversationComposeState value, $Res Function(_ConversationComposeState) _then) = __$ConversationComposeStateCopyWithImpl;
@override @useResult
$Res call({
 AppBlocStatus status, ConversationComposeOutcome? outcome, ApiException? error, SendMessageResult? result, ConversationAcceptedSeed? acceptedSeed, String? clientMessageId, PendingConversationMessage? pendingUserMessage
});


@override $SendMessageResultCopyWith<$Res>? get result;@override $ConversationAcceptedSeedCopyWith<$Res>? get acceptedSeed;@override $PendingConversationMessageCopyWith<$Res>? get pendingUserMessage;

}
/// @nodoc
class __$ConversationComposeStateCopyWithImpl<$Res>
    implements _$ConversationComposeStateCopyWith<$Res> {
  __$ConversationComposeStateCopyWithImpl(this._self, this._then);

  final _ConversationComposeState _self;
  final $Res Function(_ConversationComposeState) _then;

/// Create a copy of ConversationComposeState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? outcome = freezed,Object? error = freezed,Object? result = freezed,Object? acceptedSeed = freezed,Object? clientMessageId = freezed,Object? pendingUserMessage = freezed,}) {
  return _then(_ConversationComposeState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,outcome: freezed == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as ConversationComposeOutcome?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,result: freezed == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as SendMessageResult?,acceptedSeed: freezed == acceptedSeed ? _self.acceptedSeed : acceptedSeed // ignore: cast_nullable_to_non_nullable
as ConversationAcceptedSeed?,clientMessageId: freezed == clientMessageId ? _self.clientMessageId : clientMessageId // ignore: cast_nullable_to_non_nullable
as String?,pendingUserMessage: freezed == pendingUserMessage ? _self.pendingUserMessage : pendingUserMessage // ignore: cast_nullable_to_non_nullable
as PendingConversationMessage?,
  ));
}

/// Create a copy of ConversationComposeState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SendMessageResultCopyWith<$Res>? get result {
    if (_self.result == null) {
    return null;
  }

  return $SendMessageResultCopyWith<$Res>(_self.result!, (value) {
    return _then(_self.copyWith(result: value));
  });
}/// Create a copy of ConversationComposeState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConversationAcceptedSeedCopyWith<$Res>? get acceptedSeed {
    if (_self.acceptedSeed == null) {
    return null;
  }

  return $ConversationAcceptedSeedCopyWith<$Res>(_self.acceptedSeed!, (value) {
    return _then(_self.copyWith(acceptedSeed: value));
  });
}/// Create a copy of ConversationComposeState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PendingConversationMessageCopyWith<$Res>? get pendingUserMessage {
    if (_self.pendingUserMessage == null) {
    return null;
  }

  return $PendingConversationMessageCopyWith<$Res>(_self.pendingUserMessage!, (value) {
    return _then(_self.copyWith(pendingUserMessage: value));
  });
}
}

// dart format on
