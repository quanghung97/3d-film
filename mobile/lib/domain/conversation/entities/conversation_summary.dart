import 'package:freezed_annotation/freezed_annotation.dart';

part 'conversation_summary.freezed.dart';

/// Lifecycle state of the latest assistant generation for a conversation.
enum ConversationGenerationStatus {
  @JsonValue('queued')
  queued,
  @JsonValue('generating')
  generating,
  @JsonValue('completed')
  completed,
  @JsonValue('failed')
  failed,
}

/// Summary row returned by the conversation list operation.
@freezed
abstract class ConversationSummary with _$ConversationSummary {
  const factory ConversationSummary({
    /// Stable conversation identifier returned under the `id` wire key.
    required String id,

    /// User-visible conversation title returned under the `title` wire key.
    required String title,

    /// Latest message preview returned under `latestMessagePreview`.
    required String latestMessagePreview,

    /// Latest generation lifecycle under `latestGenerationStatus`.
    required ConversationGenerationStatus latestGenerationStatus,

    /// Whether a newly generated reply is unread under `hasUnreadReply`.
    required bool hasUnreadReply,

    /// Timestamp of the latest message in ISO-8601 form under `lastMessageAt`.
    required DateTime lastMessageAt,

    /// Conversation creation timestamp in ISO-8601 form under `createdAt`.
    required DateTime createdAt,
  }) = _ConversationSummary;
}
