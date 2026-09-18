import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/conversation/entities/conversation_accepted_seed.dart';
import 'package:lifelight/domain/conversation/entities/pending_conversation_message.dart';
import 'package:lifelight/domain/conversation/entities/send_message_result.dart';

part 'conversation_compose_state.freezed.dart';

/// One-shot presentation effect emitted by a Conversation submission.
enum ConversationComposeOutcome { success }

/// Immutable render and effect state for the route-scoped composer.
@freezed
abstract class ConversationComposeState with _$ConversationComposeState {
  const ConversationComposeState._();

  const factory ConversationComposeState({
    @Default(AppBlocStatus.initial) AppBlocStatus status,

    /// One-shot accepted presentation outcome.
    ConversationComposeOutcome? outcome,

    /// Typed API failure retained for localized presentation.
    ApiException? error,

    /// Accepted server result when submission succeeds.
    SendMessageResult? result,

    /// Accepted identity seed used while detail reconciles the server snapshot.
    ConversationAcceptedSeed? acceptedSeed,

    /// Id used by the most recent logical submission.
    String? clientMessageId,

    /// Optimistic user message displayed immediately after Send.
    PendingConversationMessage? pendingUserMessage,
  }) = _ConversationComposeState;

  /// Whether a location lookup or POST is currently in flight.
  bool get isSubmitting => status.isLoading;
}