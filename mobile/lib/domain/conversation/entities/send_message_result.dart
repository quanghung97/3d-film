import 'package:freezed_annotation/freezed_annotation.dart';

import 'conversation_summary.dart';

part 'send_message_result.freezed.dart';

/// Result accepted by the server after queuing a first Conversation message.
@freezed
abstract class SendMessageResult with _$SendMessageResult {
  const factory SendMessageResult({
    /// Conversation identifier assigned under `conversationId`.
    required String conversationId,

    /// User message identifier assigned under `userMessageId`.
    required String userMessageId,

    /// Assistant message identifier assigned under `assistantMessageId`.
    required String assistantMessageId,

    /// Generation lifecycle returned under `generationStatus`.
    required ConversationGenerationStatus generationStatus,

    /// Last persisted stream sequence returned under `latestEventSequence`.
    required int latestEventSequence,
  }) = _SendMessageResult;
}
