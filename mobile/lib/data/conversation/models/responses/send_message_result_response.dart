import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/conversation/entities/conversation_summary.dart';
import 'package:lifelight/domain/conversation/entities/send_message_result.dart';

part 'send_message_result_response.freezed.dart';
part 'send_message_result_response.g.dart';

/// Transport result returned after `POST /conversations` is accepted.
@freezed
abstract class SendMessageResultResponse with _$SendMessageResultResponse {
  const factory SendMessageResultResponse({
    /// Conversation identifier assigned under `conversationId`.
    required String conversationId,

    /// User message identifier assigned under `userMessageId`.
    required String userMessageId,

    /// Assistant message identifier assigned under `assistantMessageId`.
    required String assistantMessageId,

    /// Generation lifecycle (`queued`, `generating`, `completed`, or `failed`);
    /// unknown state-machine values fail fast.
    required ConversationGenerationStatus generationStatus,

    /// Latest persisted event sequence under `latestEventSequence`.
    required int latestEventSequence,
  }) = _SendMessageResultResponse;

  factory SendMessageResultResponse.fromJson(Map<String, dynamic> json) =>
      _$SendMessageResultResponseFromJson(json);
}

extension SendMessageResultResponseMapping on SendMessageResultResponse {
  /// Converts the accepted transport result into a domain result.
  SendMessageResult toEntity() => SendMessageResult(
    conversationId: conversationId,
    userMessageId: userMessageId,
    assistantMessageId: assistantMessageId,
    generationStatus: generationStatus,
    latestEventSequence: latestEventSequence,
  );
}
