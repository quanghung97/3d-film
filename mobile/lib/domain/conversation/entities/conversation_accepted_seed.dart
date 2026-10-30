import 'package:freezed_annotation/freezed_annotation.dart';

import 'conversation_summary.dart';
import 'send_message_result.dart';

part 'conversation_accepted_seed.freezed.dart';

/// Temporary identity data returned by a successful `202 Accepted` command.
///
/// This is a reconciliation/rendering seed only. It deliberately contains no
/// device-generated message timestamp and cannot authorize an SSE connection.
@freezed
abstract class ConversationAcceptedSeed with _$ConversationAcceptedSeed {
  /// Creates a seed for the accepted first or follow-up message.
  const factory ConversationAcceptedSeed({
    /// Conversation assigned by the backend.
    required String conversationId,

    /// User message assigned by the backend.
    required String userMessageId,

    /// Assistant placeholder assigned by the backend.
    required String assistantMessageId,

    /// Client id retained for request reconciliation.
    required String clientMessageId,

    /// Submitted user text shown while the first detail snapshot loads.
    required String userMessage,

    /// Initial assistant lifecycle state.
    required ConversationGenerationStatus generationStatus,

    /// Watermark returned with the accepted command.
    required int latestEventSequence,

    /// The passage the submitted question quotes, if any.
    String? userQuote,
  }) = _ConversationAcceptedSeed;

  /// Creates a seed without inventing message timestamps.
  factory ConversationAcceptedSeed.fromResult({
    required SendMessageResult result,
    required String clientMessageId,
    required String userMessage,
    String? userQuote,
  }) => ConversationAcceptedSeed(
    conversationId: result.conversationId,
    userMessageId: result.userMessageId,
    assistantMessageId: result.assistantMessageId,
    clientMessageId: clientMessageId,
    userMessage: userMessage,
    generationStatus: result.generationStatus,
    latestEventSequence: result.latestEventSequence,
    userQuote: userQuote,
  );
}
