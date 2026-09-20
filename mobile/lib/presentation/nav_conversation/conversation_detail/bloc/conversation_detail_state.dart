part of 'conversation_detail_bloc.dart';

/// Connection phase of the route-owned SSE request.
enum ConversationConnectionState {
  idle,
  connecting,
  live,
  reconnecting,
  offline,
}

/// Source of the currently visible Conversation snapshot.
enum ConversationSnapshotSource { none, cache, network }

/// Immutable state rendered by the Conversation detail route.
@freezed
abstract class ConversationDetailState with _$ConversationDetailState {
  /// Creates one detail state snapshot.
  const factory ConversationDetailState({
    /// Stable Conversation route identifier.
    String? conversationId,

    /// Authoritative or cached Conversation metadata and loaded messages.
    ConversationDetail? conversation,

    /// Initial/reconciliation request phase.
    @Default(AppBlocStatus.initial) AppBlocStatus status,

    /// Whether a network reconciliation is in flight.
    @Default(false) bool isRefreshing,

    /// Whether the older-page request is in flight.
    @Default(false) bool isLoadingOlder,

    /// Whether another older page can be requested.
    @Default(false) bool hasOlderMessages,

    /// Cursor for the next older page.
    String? olderCursor,

    /// Active assistant message currently eligible for SSE.
    String? activeAssistantMessageId,

    /// Latest applied sequence per assistant message id.
    @Default(<String, int>{}) Map<String, int> lastAppliedSequences,

    /// Whether a follow-up POST is in flight.
    @Default(false) bool isSubmitting,

    /// Current route-owned stream state.
    @Default(ConversationConnectionState.idle)
    ConversationConnectionState connectionState,

    /// Whether the visible snapshot came from cache or network.
    @Default(ConversationSnapshotSource.none)
    ConversationSnapshotSource snapshotSource,

    /// Full-page load/reconciliation failure when no usable content exists.
    ApiException? pageError,

    /// Non-blocking stale, stream, or submission failure.
    ApiException? nonBlockingError,

    /// Inline failure for the older-page retry row.
    ApiException? olderPageError,

    /// Temporary accepted command data without invented timestamps.
    ConversationAcceptedSeed? acceptedSeed,

    /// Optimistic user message waiting for server acknowledgement.
    PendingConversationMessage? pendingUserMessage,

    /// Whether the route opened as a draft with no server-side Conversation.
    @Default(false) bool isDraft,

    /// Whether location access was permanently denied, so the route must point
    /// the user at system settings instead of the suppressed OS prompt.
    @Default(false) bool showLocationSettingsPrompt,
  }) = _ConversationDetailState;

  const ConversationDetailState._();

  /// Whether the composer must wait for an active generation to finish.
  bool get hasActiveGeneration =>
      activeAssistantMessageId != null ||
      acceptedSeed?.generationStatus == ConversationGenerationStatus.queued ||
      acceptedSeed?.generationStatus == ConversationGenerationStatus.generating;

  /// Whether the composer can accept a new follow-up message.
  bool get canSubmit => !isSubmitting && !hasActiveGeneration;

  /// User message whose generation failed and can be re-run, if any.
  ///
  /// A failed assistant reply is withheld from the transcript, so an
  /// unanswered trailing user message is what a failure looks like here. It is
  /// suppressed while a seed or an active generation still owes a reply, so a
  /// message that is merely in flight never offers a retry.
  ConversationMessage? get retryableUserMessage {
    if (hasActiveGeneration || isSubmitting || acceptedSeed != null) {
      return null;
    }
    final messages = conversation?.messages.messages;
    if (messages == null || messages.isEmpty) return null;
    final last = messages.last;
    return last.role == ConversationMessageRole.user ? last : null;
  }

  String get pendingClientMessageId =>
      pendingUserMessage?.clientMessageId ?? '';
}
