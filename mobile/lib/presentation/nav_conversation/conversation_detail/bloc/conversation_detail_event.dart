part of 'conversation_detail_bloc.dart';

/// User and internal events handled by one Conversation detail route.
sealed class ConversationDetailEvent {
  const ConversationDetailEvent();

  /// Starts or reloads one Conversation route.
  const factory ConversationDetailEvent.started(
    String conversationId, {
    ConversationAcceptedSeed? acceptedSeed,
  }) = ConversationDetailStarted;

  /// Opens the route as an unsent draft with no server-side Conversation yet,
  /// optionally asked from a Home [transit] and quoting a passage of it.
  const factory ConversationDetailEvent.draftStarted({
    ConversationTransit? transit,
    String? quote,
    AstrologyMode? mode,
  }) = ConversationDetailDraftStarted;

  /// Drops the quoted passage waiting in the draft's composer.
  const factory ConversationDetailEvent.quoteDismissed() =
      ConversationDetailQuoteDismissed;

  /// Re-syncs the current route against the authoritative server snapshot.
  ///
  /// Covers foreground resume, an accepted follow-up, and 409 reconciliation:
  /// all three continue one logical realtime session. Unlike
  /// [ConversationDetailEvent.started] the reconnect history is preserved, so a
  /// successful REST call cannot hide an ongoing SSE outage.
  const factory ConversationDetailEvent.reconcileRequested({
    ConversationAcceptedSeed? acceptedSeed,
  }) = ConversationDetailReconcileRequested;

  /// Requests the next older message page.
  const factory ConversationDetailEvent.olderMessagesRequested() =
      ConversationDetailOlderMessagesRequested;

  /// Submits one follow-up message.
  const factory ConversationDetailEvent.messageSubmitted(String message) =
      ConversationDetailMessageSubmitted;

  /// Applies one validated SSE event.
  const factory ConversationDetailEvent.streamEventReceived(
    ConversationStreamEvent event,
  ) = ConversationDetailStreamEventReceived;

  /// Reports a stream transport/parser failure to the route owner.
  const factory ConversationDetailEvent.streamFailed(Object error) =
      ConversationDetailStreamFailed;

  /// Reports that the underlying stream closed without a terminal event.
  const factory ConversationDetailEvent.streamEnded(String assistantMessageId) =
      ConversationDetailStreamEnded;

  /// Reconciles after the bounded reconnect delay.
  const factory ConversationDetailEvent.reconnectRequested() =
      ConversationDetailReconnectRequested;

  /// Retries the last pre-acceptance follow-up using its original client id.
  const factory ConversationDetailEvent.retryRequested() =
      ConversationDetailRetryRequested;

  /// Re-runs the failed generation that answers [userMessageId].
  const factory ConversationDetailEvent.generationRetryRequested(
    String userMessageId,
  ) = ConversationDetailGenerationRetryRequested;

  /// Applies app lifecycle changes while this route is mounted.
  const factory ConversationDetailEvent.appLifecycleChanged(
    AppLifecycleState lifecycleState,
  ) = ConversationDetailAppLifecycleChanged;

  /// Resolves foreground location permission once per mounted route.
  const factory ConversationDetailEvent.locationPermissionRequested() =
      ConversationDetailLocationPermissionRequested;

  /// Clears the settings prompt after the route has shown it.
  const factory ConversationDetailEvent.locationSettingsPromptDismissed() =
      ConversationDetailLocationSettingsPromptDismissed;

  /// Sends the user to the app's system settings page.
  const factory ConversationDetailEvent.locationSettingsOpened() =
      ConversationDetailLocationSettingsOpened;
}

/// Starts or reloads one Conversation route.
final class ConversationDetailStarted extends ConversationDetailEvent {
  /// Creates a start event.
  const ConversationDetailStarted(this.conversationId, {this.acceptedSeed});

  /// Conversation route id.
  final String conversationId;

  /// Optional accepted seed from the previous compose route.
  final ConversationAcceptedSeed? acceptedSeed;
}

/// Opens the route as an unsent draft with no server-side Conversation yet.
final class ConversationDetailDraftStarted extends ConversationDetailEvent {
  /// Creates a draft start event.
  const ConversationDetailDraftStarted({this.transit, this.quote, this.mode});

  /// The Home transit the draft is asked from, if any.
  final ConversationTransit? transit;

  /// The passage of that transit's reading the question will quote, if any.
  final String? quote;

  /// Optional mode retained with a prepared notification question.
  final AstrologyMode? mode;
}

/// Drops the quoted passage waiting in the draft's composer.
final class ConversationDetailQuoteDismissed extends ConversationDetailEvent {
  /// Creates a quote dismissal.
  const ConversationDetailQuoteDismissed();
}

/// Re-syncs the current route against the authoritative server snapshot.
final class ConversationDetailReconcileRequested
    extends ConversationDetailEvent {
  /// Creates a reconcile event.
  const ConversationDetailReconcileRequested({this.acceptedSeed});

  /// Seed accepted by a follow-up that triggered this reconcile.
  final ConversationAcceptedSeed? acceptedSeed;
}

/// Requests the next older message page.
final class ConversationDetailOlderMessagesRequested
    extends ConversationDetailEvent {
  /// Creates an older-page request.
  const ConversationDetailOlderMessagesRequested();
}

/// Submits one follow-up message.
final class ConversationDetailMessageSubmitted extends ConversationDetailEvent {
  /// Creates a message submission event.
  const ConversationDetailMessageSubmitted(this.message);

  /// User-entered message.
  final String message;
}

/// Applies one validated SSE event.
final class ConversationDetailStreamEventReceived
    extends ConversationDetailEvent {
  /// Creates an SSE event event.
  const ConversationDetailStreamEventReceived(this.event);

  /// Parsed stream event.
  final ConversationStreamEvent event;
}

/// Reports a stream transport/parser failure to the route owner.
final class ConversationDetailStreamFailed extends ConversationDetailEvent {
  /// Creates a stream failure event.
  const ConversationDetailStreamFailed(this.error);

  /// Failure raised by the transport or parser.
  final Object error;
}

/// Reports that the underlying stream closed without a terminal event.
final class ConversationDetailStreamEnded extends ConversationDetailEvent {
  /// Creates a non-terminal EOF event.
  const ConversationDetailStreamEnded(this.assistantMessageId);

  /// Assistant stream that closed.
  final String assistantMessageId;
}

/// Reconciles after the bounded reconnect delay.
final class ConversationDetailReconnectRequested
    extends ConversationDetailEvent {
  /// Creates a reconnect event.
  const ConversationDetailReconnectRequested();
}

/// Retries the last pre-acceptance follow-up using its original client id.
final class ConversationDetailRetryRequested extends ConversationDetailEvent {
  /// Creates a retry event.
  const ConversationDetailRetryRequested();
}

/// Re-runs the failed generation for one user message.
final class ConversationDetailGenerationRetryRequested
    extends ConversationDetailEvent {
  /// Creates a generation retry event.
  const ConversationDetailGenerationRetryRequested(this.userMessageId);

  /// User message whose answer failed.
  final String userMessageId;
}

/// Applies app lifecycle changes while this route is mounted.
final class ConversationDetailAppLifecycleChanged
    extends ConversationDetailEvent {
  /// Creates a lifecycle event.
  const ConversationDetailAppLifecycleChanged(this.lifecycleState);

  /// New app lifecycle state.
  final AppLifecycleState lifecycleState;
}

/// Resolves foreground location permission once per mounted route.
final class ConversationDetailLocationPermissionRequested
    extends ConversationDetailEvent {
  /// Creates a location permission event.
  const ConversationDetailLocationPermissionRequested();
}

/// Clears the settings prompt after the route has shown it.
final class ConversationDetailLocationSettingsPromptDismissed
    extends ConversationDetailEvent {
  /// Creates a prompt dismissal event.
  const ConversationDetailLocationSettingsPromptDismissed();
}

/// Sends the user to the app's system settings page.
final class ConversationDetailLocationSettingsOpened
    extends ConversationDetailEvent {
  /// Creates a settings-open event.
  const ConversationDetailLocationSettingsOpened();
}
