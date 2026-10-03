import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/conversation/entities/conversation_message.dart';

part 'conversation_message_response.freezed.dart';
part 'conversation_message_response.g.dart';

/// Transport representation of one Conversation message.
@freezed
abstract class ConversationMessageResponse with _$ConversationMessageResponse {
  /// Creates a strict message response model.
  const factory ConversationMessageResponse({
    /// Stable backend message identifier.
    required String id,

    /// Message role from the closed Conversation contract; unknown values
    /// fail fast rather than changing authorship.
    required ConversationMessageRole role,

    /// Plain user text or markdown assistant content.
    required String content,

    /// Assistant lifecycle status; unknown values fail fast rather than
    /// inventing a terminal or retryable state.
    required ConversationMessageStatus status,

    /// Authoritative completion flag; never infer this from [content].
    required bool isComplete,

    /// Server-created message timestamp.
    required DateTime createdAt,

    /// Last durable stream sequence represented by this message.
    required int latestEventSequence,

    /// Optional backend failure code.
    String? failureCode,

    /// Optional parent user message identifier.
    String? replyToMessageId,

    /// Optional client id used for idempotency reconciliation.
    String? clientMessageId,

    /// The passage a user message quotes from a transit's reading, under
    /// `quote`; null otherwise.
    String? quote,
  }) = _ConversationMessageResponse;

  /// Decodes one message and fails on missing required fields or unknown enums.
  factory ConversationMessageResponse.fromJson(Map<String, dynamic> json) =>
      _$ConversationMessageResponseFromJson(json);
}

/// Maps the transport message into a presentation-independent domain entity.
extension ConversationMessageResponseMapping on ConversationMessageResponse {
  /// Converts this response without changing completion semantics.
  ConversationMessage toEntity() => ConversationMessage(
    id: id,
    role: role,
    content: content,
    status: status,
    isComplete: isComplete,
    failureCode: failureCode,
    replyToMessageId: replyToMessageId,
    clientMessageId: clientMessageId,
    createdAt: createdAt,
    latestEventSequence: latestEventSequence,
    quote: quote,
  );
}
