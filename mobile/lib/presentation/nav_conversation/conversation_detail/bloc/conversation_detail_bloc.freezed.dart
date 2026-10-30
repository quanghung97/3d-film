// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'conversation_detail_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ConversationDetailState {

/// Stable Conversation route identifier.
 String? get conversationId;/// Authoritative or cached Conversation metadata and loaded messages.
 ConversationDetail? get conversation;/// Initial/reconciliation request phase.
 AppBlocStatus get status;/// Whether a network reconciliation is in flight.
 bool get isRefreshing;/// Whether the older-page request is in flight.
 bool get isLoadingOlder;/// Whether another older page can be requested.
 bool get hasOlderMessages;/// Cursor for the next older page.
 String? get olderCursor;/// Active assistant message currently eligible for SSE.
 String? get activeAssistantMessageId;/// Latest applied sequence per assistant message id.
 Map<String, int> get lastAppliedSequences;/// Whether a follow-up POST is in flight.
 bool get isSubmitting;/// Current route-owned stream state.
 ConversationConnectionState get connectionState;/// Whether the visible snapshot came from cache or network.
 ConversationSnapshotSource get snapshotSource;/// Full-page load/reconciliation failure when no usable content exists.
 AppFailure? get pageError;/// Non-blocking stale, stream, or submission failure.
 AppFailure? get nonBlockingError;/// Inline failure for the older-page retry row.
 AppFailure? get olderPageError;/// Temporary accepted command data without invented timestamps.
 ConversationAcceptedSeed? get acceptedSeed;/// Optimistic user message waiting for server acknowledgement.
 PendingConversationMessage? get pendingUserMessage;/// Whether the route opened as a draft with no server-side Conversation.
 bool get isDraft;/// The Home transit the conversation was asked from, shown as its card
/// until the loaded detail carries its own.
 ConversationTransit? get transit;/// The passage waiting in the draft's composer to be quoted.
 String? get draftQuote;/// Latest foreground location authorization; null until checked.
 LocationPermissionState? get locationPermission;/// Whether the native permission request is still awaiting a decision.
 bool get isRequestingLocation;
/// Create a copy of ConversationDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConversationDetailStateCopyWith<ConversationDetailState> get copyWith => _$ConversationDetailStateCopyWithImpl<ConversationDetailState>(this as ConversationDetailState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ConversationDetailState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConversationDetailState&&(identical(other.conversationId, _this.conversationId) || other.conversationId == _this.conversationId)&&(identical(other.conversation, _this.conversation) || other.conversation == _this.conversation)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.isRefreshing, _this.isRefreshing) || other.isRefreshing == _this.isRefreshing)&&(identical(other.isLoadingOlder, _this.isLoadingOlder) || other.isLoadingOlder == _this.isLoadingOlder)&&(identical(other.hasOlderMessages, _this.hasOlderMessages) || other.hasOlderMessages == _this.hasOlderMessages)&&(identical(other.olderCursor, _this.olderCursor) || other.olderCursor == _this.olderCursor)&&(identical(other.activeAssistantMessageId, _this.activeAssistantMessageId) || other.activeAssistantMessageId == _this.activeAssistantMessageId)&&const DeepCollectionEquality().equals(other.lastAppliedSequences, _this.lastAppliedSequences)&&(identical(other.isSubmitting, _this.isSubmitting) || other.isSubmitting == _this.isSubmitting)&&(identical(other.connectionState, _this.connectionState) || other.connectionState == _this.connectionState)&&(identical(other.snapshotSource, _this.snapshotSource) || other.snapshotSource == _this.snapshotSource)&&(identical(other.pageError, _this.pageError) || other.pageError == _this.pageError)&&(identical(other.nonBlockingError, _this.nonBlockingError) || other.nonBlockingError == _this.nonBlockingError)&&(identical(other.olderPageError, _this.olderPageError) || other.olderPageError == _this.olderPageError)&&(identical(other.acceptedSeed, _this.acceptedSeed) || other.acceptedSeed == _this.acceptedSeed)&&(identical(other.pendingUserMessage, _this.pendingUserMessage) || other.pendingUserMessage == _this.pendingUserMessage)&&(identical(other.isDraft, _this.isDraft) || other.isDraft == _this.isDraft)&&(identical(other.transit, _this.transit) || other.transit == _this.transit)&&(identical(other.draftQuote, _this.draftQuote) || other.draftQuote == _this.draftQuote)&&(identical(other.locationPermission, _this.locationPermission) || other.locationPermission == _this.locationPermission)&&(identical(other.isRequestingLocation, _this.isRequestingLocation) || other.isRequestingLocation == _this.isRequestingLocation));
}


@override
int get hashCode {
  final _this = this as ConversationDetailState;
  return Object.hashAll([runtimeType,_this.conversationId,_this.conversation,_this.status,_this.isRefreshing,_this.isLoadingOlder,_this.hasOlderMessages,_this.olderCursor,_this.activeAssistantMessageId,const DeepCollectionEquality().hash(_this.lastAppliedSequences),_this.isSubmitting,_this.connectionState,_this.snapshotSource,_this.pageError,_this.nonBlockingError,_this.olderPageError,_this.acceptedSeed,_this.pendingUserMessage,_this.isDraft,_this.transit,_this.draftQuote,_this.locationPermission,_this.isRequestingLocation]);
}

@override
String toString() {
  final _this = this as ConversationDetailState;
  return 'ConversationDetailState(conversationId: ${_this.conversationId}, conversation: ${_this.conversation}, status: ${_this.status}, isRefreshing: ${_this.isRefreshing}, isLoadingOlder: ${_this.isLoadingOlder}, hasOlderMessages: ${_this.hasOlderMessages}, olderCursor: ${_this.olderCursor}, activeAssistantMessageId: ${_this.activeAssistantMessageId}, lastAppliedSequences: ${_this.lastAppliedSequences}, isSubmitting: ${_this.isSubmitting}, connectionState: ${_this.connectionState}, snapshotSource: ${_this.snapshotSource}, pageError: ${_this.pageError}, nonBlockingError: ${_this.nonBlockingError}, olderPageError: ${_this.olderPageError}, acceptedSeed: ${_this.acceptedSeed}, pendingUserMessage: ${_this.pendingUserMessage}, isDraft: ${_this.isDraft}, transit: ${_this.transit}, draftQuote: ${_this.draftQuote}, locationPermission: ${_this.locationPermission}, isRequestingLocation: ${_this.isRequestingLocation})';
}


}

/// @nodoc
abstract mixin class $ConversationDetailStateCopyWith<$Res>  {
  factory $ConversationDetailStateCopyWith(ConversationDetailState value, $Res Function(ConversationDetailState) _then) = _$ConversationDetailStateCopyWithImpl;
@useResult
$Res call({
 String? conversationId, ConversationDetail? conversation, AppBlocStatus status, bool isRefreshing, bool isLoadingOlder, bool hasOlderMessages, String? olderCursor, String? activeAssistantMessageId, Map<String, int> lastAppliedSequences, bool isSubmitting, ConversationConnectionState connectionState, ConversationSnapshotSource snapshotSource, AppFailure? pageError, AppFailure? nonBlockingError, AppFailure? olderPageError, ConversationAcceptedSeed? acceptedSeed, PendingConversationMessage? pendingUserMessage, bool isDraft, ConversationTransit? transit, String? draftQuote, LocationPermissionState? locationPermission, bool isRequestingLocation
});


$ConversationDetailCopyWith<$Res>? get conversation;$ConversationAcceptedSeedCopyWith<$Res>? get acceptedSeed;$PendingConversationMessageCopyWith<$Res>? get pendingUserMessage;$ConversationTransitCopyWith<$Res>? get transit;

}
/// @nodoc
class _$ConversationDetailStateCopyWithImpl<$Res>
    implements $ConversationDetailStateCopyWith<$Res> {
  _$ConversationDetailStateCopyWithImpl(this._self, this._then);

  final ConversationDetailState _self;
  final $Res Function(ConversationDetailState) _then;

/// Create a copy of ConversationDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? conversationId = freezed,Object? conversation = freezed,Object? status = null,Object? isRefreshing = null,Object? isLoadingOlder = null,Object? hasOlderMessages = null,Object? olderCursor = freezed,Object? activeAssistantMessageId = freezed,Object? lastAppliedSequences = null,Object? isSubmitting = null,Object? connectionState = null,Object? snapshotSource = null,Object? pageError = freezed,Object? nonBlockingError = freezed,Object? olderPageError = freezed,Object? acceptedSeed = freezed,Object? pendingUserMessage = freezed,Object? isDraft = null,Object? transit = freezed,Object? draftQuote = freezed,Object? locationPermission = freezed,Object? isRequestingLocation = null,}) {
  return _then(ConversationDetailState(
conversationId: freezed == conversationId ? _self.conversationId : conversationId // ignore: cast_nullable_to_non_nullable
as String?,conversation: freezed == conversation ? _self.conversation : conversation // ignore: cast_nullable_to_non_nullable
as ConversationDetail?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,isRefreshing: null == isRefreshing ? _self.isRefreshing : isRefreshing // ignore: cast_nullable_to_non_nullable
as bool,isLoadingOlder: null == isLoadingOlder ? _self.isLoadingOlder : isLoadingOlder // ignore: cast_nullable_to_non_nullable
as bool,hasOlderMessages: null == hasOlderMessages ? _self.hasOlderMessages : hasOlderMessages // ignore: cast_nullable_to_non_nullable
as bool,olderCursor: freezed == olderCursor ? _self.olderCursor : olderCursor // ignore: cast_nullable_to_non_nullable
as String?,activeAssistantMessageId: freezed == activeAssistantMessageId ? _self.activeAssistantMessageId : activeAssistantMessageId // ignore: cast_nullable_to_non_nullable
as String?,lastAppliedSequences: null == lastAppliedSequences ? _self.lastAppliedSequences : lastAppliedSequences // ignore: cast_nullable_to_non_nullable
as Map<String, int>,isSubmitting: null == isSubmitting ? _self.isSubmitting : isSubmitting // ignore: cast_nullable_to_non_nullable
as bool,connectionState: null == connectionState ? _self.connectionState : connectionState // ignore: cast_nullable_to_non_nullable
as ConversationConnectionState,snapshotSource: null == snapshotSource ? _self.snapshotSource : snapshotSource // ignore: cast_nullable_to_non_nullable
as ConversationSnapshotSource,pageError: freezed == pageError ? _self.pageError : pageError // ignore: cast_nullable_to_non_nullable
as AppFailure?,nonBlockingError: freezed == nonBlockingError ? _self.nonBlockingError : nonBlockingError // ignore: cast_nullable_to_non_nullable
as AppFailure?,olderPageError: freezed == olderPageError ? _self.olderPageError : olderPageError // ignore: cast_nullable_to_non_nullable
as AppFailure?,acceptedSeed: freezed == acceptedSeed ? _self.acceptedSeed : acceptedSeed // ignore: cast_nullable_to_non_nullable
as ConversationAcceptedSeed?,pendingUserMessage: freezed == pendingUserMessage ? _self.pendingUserMessage : pendingUserMessage // ignore: cast_nullable_to_non_nullable
as PendingConversationMessage?,isDraft: null == isDraft ? _self.isDraft : isDraft // ignore: cast_nullable_to_non_nullable
as bool,transit: freezed == transit ? _self.transit : transit // ignore: cast_nullable_to_non_nullable
as ConversationTransit?,draftQuote: freezed == draftQuote ? _self.draftQuote : draftQuote // ignore: cast_nullable_to_non_nullable
as String?,locationPermission: freezed == locationPermission ? _self.locationPermission : locationPermission // ignore: cast_nullable_to_non_nullable
as LocationPermissionState?,isRequestingLocation: null == isRequestingLocation ? _self.isRequestingLocation : isRequestingLocation // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of ConversationDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConversationDetailCopyWith<$Res>? get conversation {
    if (_self.conversation == null) {
    return null;
  }

  return $ConversationDetailCopyWith<$Res>(_self.conversation!, (value) {
    return _then(_self.copyWith(conversation: value));
  });
}/// Create a copy of ConversationDetailState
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
}/// Create a copy of ConversationDetailState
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
}/// Create a copy of ConversationDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConversationTransitCopyWith<$Res>? get transit {
    if (_self.transit == null) {
    return null;
  }

  return $ConversationTransitCopyWith<$Res>(_self.transit!, (value) {
    return _then(_self.copyWith(transit: value));
  });
}
}


/// Adds pattern-matching-related methods to [ConversationDetailState].
extension ConversationDetailStatePatterns on ConversationDetailState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ConversationDetailState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ConversationDetailState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ConversationDetailState value)  $default,){
final _that = this;
switch (_that) {
case _ConversationDetailState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ConversationDetailState value)?  $default,){
final _that = this;
switch (_that) {
case _ConversationDetailState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? conversationId,  ConversationDetail? conversation,  AppBlocStatus status,  bool isRefreshing,  bool isLoadingOlder,  bool hasOlderMessages,  String? olderCursor,  String? activeAssistantMessageId,  Map<String, int> lastAppliedSequences,  bool isSubmitting,  ConversationConnectionState connectionState,  ConversationSnapshotSource snapshotSource,  AppFailure? pageError,  AppFailure? nonBlockingError,  AppFailure? olderPageError,  ConversationAcceptedSeed? acceptedSeed,  PendingConversationMessage? pendingUserMessage,  bool isDraft,  ConversationTransit? transit,  String? draftQuote,  LocationPermissionState? locationPermission,  bool isRequestingLocation)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ConversationDetailState() when $default != null:
return $default(_that.conversationId,_that.conversation,_that.status,_that.isRefreshing,_that.isLoadingOlder,_that.hasOlderMessages,_that.olderCursor,_that.activeAssistantMessageId,_that.lastAppliedSequences,_that.isSubmitting,_that.connectionState,_that.snapshotSource,_that.pageError,_that.nonBlockingError,_that.olderPageError,_that.acceptedSeed,_that.pendingUserMessage,_that.isDraft,_that.transit,_that.draftQuote,_that.locationPermission,_that.isRequestingLocation);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? conversationId,  ConversationDetail? conversation,  AppBlocStatus status,  bool isRefreshing,  bool isLoadingOlder,  bool hasOlderMessages,  String? olderCursor,  String? activeAssistantMessageId,  Map<String, int> lastAppliedSequences,  bool isSubmitting,  ConversationConnectionState connectionState,  ConversationSnapshotSource snapshotSource,  AppFailure? pageError,  AppFailure? nonBlockingError,  AppFailure? olderPageError,  ConversationAcceptedSeed? acceptedSeed,  PendingConversationMessage? pendingUserMessage,  bool isDraft,  ConversationTransit? transit,  String? draftQuote,  LocationPermissionState? locationPermission,  bool isRequestingLocation)  $default,) {final _that = this;
switch (_that) {
case _ConversationDetailState():
return $default(_that.conversationId,_that.conversation,_that.status,_that.isRefreshing,_that.isLoadingOlder,_that.hasOlderMessages,_that.olderCursor,_that.activeAssistantMessageId,_that.lastAppliedSequences,_that.isSubmitting,_that.connectionState,_that.snapshotSource,_that.pageError,_that.nonBlockingError,_that.olderPageError,_that.acceptedSeed,_that.pendingUserMessage,_that.isDraft,_that.transit,_that.draftQuote,_that.locationPermission,_that.isRequestingLocation);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? conversationId,  ConversationDetail? conversation,  AppBlocStatus status,  bool isRefreshing,  bool isLoadingOlder,  bool hasOlderMessages,  String? olderCursor,  String? activeAssistantMessageId,  Map<String, int> lastAppliedSequences,  bool isSubmitting,  ConversationConnectionState connectionState,  ConversationSnapshotSource snapshotSource,  AppFailure? pageError,  AppFailure? nonBlockingError,  AppFailure? olderPageError,  ConversationAcceptedSeed? acceptedSeed,  PendingConversationMessage? pendingUserMessage,  bool isDraft,  ConversationTransit? transit,  String? draftQuote,  LocationPermissionState? locationPermission,  bool isRequestingLocation)?  $default,) {final _that = this;
switch (_that) {
case _ConversationDetailState() when $default != null:
return $default(_that.conversationId,_that.conversation,_that.status,_that.isRefreshing,_that.isLoadingOlder,_that.hasOlderMessages,_that.olderCursor,_that.activeAssistantMessageId,_that.lastAppliedSequences,_that.isSubmitting,_that.connectionState,_that.snapshotSource,_that.pageError,_that.nonBlockingError,_that.olderPageError,_that.acceptedSeed,_that.pendingUserMessage,_that.isDraft,_that.transit,_that.draftQuote,_that.locationPermission,_that.isRequestingLocation);case _:
  return null;

}
}

}

/// @nodoc


class _ConversationDetailState extends ConversationDetailState {
  const _ConversationDetailState({this.conversationId, this.conversation, this.status = AppBlocStatus.initial, this.isRefreshing = false, this.isLoadingOlder = false, this.hasOlderMessages = false, this.olderCursor, this.activeAssistantMessageId,  Map<String, int> lastAppliedSequences = const <String, int>{}, this.isSubmitting = false, this.connectionState = ConversationConnectionState.idle, this.snapshotSource = ConversationSnapshotSource.none, this.pageError, this.nonBlockingError, this.olderPageError, this.acceptedSeed, this.pendingUserMessage, this.isDraft = false, this.transit, this.draftQuote, this.locationPermission, this.isRequestingLocation = false}): _lastAppliedSequences = lastAppliedSequences,super._();
  

/// Stable Conversation route identifier.
@override final  String? conversationId;
/// Authoritative or cached Conversation metadata and loaded messages.
@override final  ConversationDetail? conversation;
/// Initial/reconciliation request phase.
@override@JsonKey() final  AppBlocStatus status;
/// Whether a network reconciliation is in flight.
@override@JsonKey() final  bool isRefreshing;
/// Whether the older-page request is in flight.
@override@JsonKey() final  bool isLoadingOlder;
/// Whether another older page can be requested.
@override@JsonKey() final  bool hasOlderMessages;
/// Cursor for the next older page.
@override final  String? olderCursor;
/// Active assistant message currently eligible for SSE.
@override final  String? activeAssistantMessageId;
/// Latest applied sequence per assistant message id.
 final  Map<String, int> _lastAppliedSequences;
/// Latest applied sequence per assistant message id.
@override@JsonKey() Map<String, int> get lastAppliedSequences {
  if (_lastAppliedSequences is EqualUnmodifiableMapView) return _lastAppliedSequences;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_lastAppliedSequences);
}

/// Whether a follow-up POST is in flight.
@override@JsonKey() final  bool isSubmitting;
/// Current route-owned stream state.
@override@JsonKey() final  ConversationConnectionState connectionState;
/// Whether the visible snapshot came from cache or network.
@override@JsonKey() final  ConversationSnapshotSource snapshotSource;
/// Full-page load/reconciliation failure when no usable content exists.
@override final  AppFailure? pageError;
/// Non-blocking stale, stream, or submission failure.
@override final  AppFailure? nonBlockingError;
/// Inline failure for the older-page retry row.
@override final  AppFailure? olderPageError;
/// Temporary accepted command data without invented timestamps.
@override final  ConversationAcceptedSeed? acceptedSeed;
/// Optimistic user message waiting for server acknowledgement.
@override final  PendingConversationMessage? pendingUserMessage;
/// Whether the route opened as a draft with no server-side Conversation.
@override@JsonKey() final  bool isDraft;
/// The Home transit the conversation was asked from, shown as its card
/// until the loaded detail carries its own.
@override final  ConversationTransit? transit;
/// The passage waiting in the draft's composer to be quoted.
@override final  String? draftQuote;
/// Latest foreground location authorization; null until checked.
@override final  LocationPermissionState? locationPermission;
/// Whether the native permission request is still awaiting a decision.
@override@JsonKey() final  bool isRequestingLocation;

/// Create a copy of ConversationDetailState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConversationDetailStateCopyWith<_ConversationDetailState> get copyWith => __$ConversationDetailStateCopyWithImpl<_ConversationDetailState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConversationDetailState&&(identical(other.conversationId, conversationId) || other.conversationId == conversationId)&&(identical(other.conversation, conversation) || other.conversation == conversation)&&(identical(other.status, status) || other.status == status)&&(identical(other.isRefreshing, isRefreshing) || other.isRefreshing == isRefreshing)&&(identical(other.isLoadingOlder, isLoadingOlder) || other.isLoadingOlder == isLoadingOlder)&&(identical(other.hasOlderMessages, hasOlderMessages) || other.hasOlderMessages == hasOlderMessages)&&(identical(other.olderCursor, olderCursor) || other.olderCursor == olderCursor)&&(identical(other.activeAssistantMessageId, activeAssistantMessageId) || other.activeAssistantMessageId == activeAssistantMessageId)&&const DeepCollectionEquality().equals(other.lastAppliedSequences, _lastAppliedSequences)&&(identical(other.isSubmitting, isSubmitting) || other.isSubmitting == isSubmitting)&&(identical(other.connectionState, connectionState) || other.connectionState == connectionState)&&(identical(other.snapshotSource, snapshotSource) || other.snapshotSource == snapshotSource)&&(identical(other.pageError, pageError) || other.pageError == pageError)&&(identical(other.nonBlockingError, nonBlockingError) || other.nonBlockingError == nonBlockingError)&&(identical(other.olderPageError, olderPageError) || other.olderPageError == olderPageError)&&(identical(other.acceptedSeed, acceptedSeed) || other.acceptedSeed == acceptedSeed)&&(identical(other.pendingUserMessage, pendingUserMessage) || other.pendingUserMessage == pendingUserMessage)&&(identical(other.isDraft, isDraft) || other.isDraft == isDraft)&&(identical(other.transit, transit) || other.transit == transit)&&(identical(other.draftQuote, draftQuote) || other.draftQuote == draftQuote)&&(identical(other.locationPermission, locationPermission) || other.locationPermission == locationPermission)&&(identical(other.isRequestingLocation, isRequestingLocation) || other.isRequestingLocation == isRequestingLocation));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,conversationId,conversation,status,isRefreshing,isLoadingOlder,hasOlderMessages,olderCursor,activeAssistantMessageId,const DeepCollectionEquality().hash(_lastAppliedSequences),isSubmitting,connectionState,snapshotSource,pageError,nonBlockingError,olderPageError,acceptedSeed,pendingUserMessage,isDraft,transit,draftQuote,locationPermission,isRequestingLocation]);
}

@override
String toString() {
    return 'ConversationDetailState(conversationId: $conversationId, conversation: $conversation, status: $status, isRefreshing: $isRefreshing, isLoadingOlder: $isLoadingOlder, hasOlderMessages: $hasOlderMessages, olderCursor: $olderCursor, activeAssistantMessageId: $activeAssistantMessageId, lastAppliedSequences: $lastAppliedSequences, isSubmitting: $isSubmitting, connectionState: $connectionState, snapshotSource: $snapshotSource, pageError: $pageError, nonBlockingError: $nonBlockingError, olderPageError: $olderPageError, acceptedSeed: $acceptedSeed, pendingUserMessage: $pendingUserMessage, isDraft: $isDraft, transit: $transit, draftQuote: $draftQuote, locationPermission: $locationPermission, isRequestingLocation: $isRequestingLocation)';
}


}

/// @nodoc
abstract mixin class _$ConversationDetailStateCopyWith<$Res> implements $ConversationDetailStateCopyWith<$Res> {
  factory _$ConversationDetailStateCopyWith(_ConversationDetailState value, $Res Function(_ConversationDetailState) _then) = __$ConversationDetailStateCopyWithImpl;
@override @useResult
$Res call({
 String? conversationId, ConversationDetail? conversation, AppBlocStatus status, bool isRefreshing, bool isLoadingOlder, bool hasOlderMessages, String? olderCursor, String? activeAssistantMessageId, Map<String, int> lastAppliedSequences, bool isSubmitting, ConversationConnectionState connectionState, ConversationSnapshotSource snapshotSource, AppFailure? pageError, AppFailure? nonBlockingError, AppFailure? olderPageError, ConversationAcceptedSeed? acceptedSeed, PendingConversationMessage? pendingUserMessage, bool isDraft, ConversationTransit? transit, String? draftQuote, LocationPermissionState? locationPermission, bool isRequestingLocation
});


@override $ConversationDetailCopyWith<$Res>? get conversation;@override $ConversationAcceptedSeedCopyWith<$Res>? get acceptedSeed;@override $PendingConversationMessageCopyWith<$Res>? get pendingUserMessage;@override $ConversationTransitCopyWith<$Res>? get transit;

}
/// @nodoc
class __$ConversationDetailStateCopyWithImpl<$Res>
    implements _$ConversationDetailStateCopyWith<$Res> {
  __$ConversationDetailStateCopyWithImpl(this._self, this._then);

  final _ConversationDetailState _self;
  final $Res Function(_ConversationDetailState) _then;

/// Create a copy of ConversationDetailState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? conversationId = freezed,Object? conversation = freezed,Object? status = null,Object? isRefreshing = null,Object? isLoadingOlder = null,Object? hasOlderMessages = null,Object? olderCursor = freezed,Object? activeAssistantMessageId = freezed,Object? lastAppliedSequences = null,Object? isSubmitting = null,Object? connectionState = null,Object? snapshotSource = null,Object? pageError = freezed,Object? nonBlockingError = freezed,Object? olderPageError = freezed,Object? acceptedSeed = freezed,Object? pendingUserMessage = freezed,Object? isDraft = null,Object? transit = freezed,Object? draftQuote = freezed,Object? locationPermission = freezed,Object? isRequestingLocation = null,}) {
  return _then(_ConversationDetailState(
conversationId: freezed == conversationId ? _self.conversationId : conversationId // ignore: cast_nullable_to_non_nullable
as String?,conversation: freezed == conversation ? _self.conversation : conversation // ignore: cast_nullable_to_non_nullable
as ConversationDetail?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,isRefreshing: null == isRefreshing ? _self.isRefreshing : isRefreshing // ignore: cast_nullable_to_non_nullable
as bool,isLoadingOlder: null == isLoadingOlder ? _self.isLoadingOlder : isLoadingOlder // ignore: cast_nullable_to_non_nullable
as bool,hasOlderMessages: null == hasOlderMessages ? _self.hasOlderMessages : hasOlderMessages // ignore: cast_nullable_to_non_nullable
as bool,olderCursor: freezed == olderCursor ? _self.olderCursor : olderCursor // ignore: cast_nullable_to_non_nullable
as String?,activeAssistantMessageId: freezed == activeAssistantMessageId ? _self.activeAssistantMessageId : activeAssistantMessageId // ignore: cast_nullable_to_non_nullable
as String?,lastAppliedSequences: null == lastAppliedSequences ? _self._lastAppliedSequences : lastAppliedSequences // ignore: cast_nullable_to_non_nullable
as Map<String, int>,isSubmitting: null == isSubmitting ? _self.isSubmitting : isSubmitting // ignore: cast_nullable_to_non_nullable
as bool,connectionState: null == connectionState ? _self.connectionState : connectionState // ignore: cast_nullable_to_non_nullable
as ConversationConnectionState,snapshotSource: null == snapshotSource ? _self.snapshotSource : snapshotSource // ignore: cast_nullable_to_non_nullable
as ConversationSnapshotSource,pageError: freezed == pageError ? _self.pageError : pageError // ignore: cast_nullable_to_non_nullable
as AppFailure?,nonBlockingError: freezed == nonBlockingError ? _self.nonBlockingError : nonBlockingError // ignore: cast_nullable_to_non_nullable
as AppFailure?,olderPageError: freezed == olderPageError ? _self.olderPageError : olderPageError // ignore: cast_nullable_to_non_nullable
as AppFailure?,acceptedSeed: freezed == acceptedSeed ? _self.acceptedSeed : acceptedSeed // ignore: cast_nullable_to_non_nullable
as ConversationAcceptedSeed?,pendingUserMessage: freezed == pendingUserMessage ? _self.pendingUserMessage : pendingUserMessage // ignore: cast_nullable_to_non_nullable
as PendingConversationMessage?,isDraft: null == isDraft ? _self.isDraft : isDraft // ignore: cast_nullable_to_non_nullable
as bool,transit: freezed == transit ? _self.transit : transit // ignore: cast_nullable_to_non_nullable
as ConversationTransit?,draftQuote: freezed == draftQuote ? _self.draftQuote : draftQuote // ignore: cast_nullable_to_non_nullable
as String?,locationPermission: freezed == locationPermission ? _self.locationPermission : locationPermission // ignore: cast_nullable_to_non_nullable
as LocationPermissionState?,isRequestingLocation: null == isRequestingLocation ? _self.isRequestingLocation : isRequestingLocation // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of ConversationDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConversationDetailCopyWith<$Res>? get conversation {
    if (_self.conversation == null) {
    return null;
  }

  return $ConversationDetailCopyWith<$Res>(_self.conversation!, (value) {
    return _then(_self.copyWith(conversation: value));
  });
}/// Create a copy of ConversationDetailState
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
}/// Create a copy of ConversationDetailState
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
}/// Create a copy of ConversationDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConversationTransitCopyWith<$Res>? get transit {
    if (_self.transit == null) {
    return null;
  }

  return $ConversationTransitCopyWith<$Res>(_self.transit!, (value) {
    return _then(_self.copyWith(transit: value));
  });
}
}

// dart format on
