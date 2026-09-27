import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/conversation/entities/conversation_summary.dart';

part 'conversation_summary_response.freezed.dart';
part 'conversation_summary_response.g.dart';

/// Transport summary returned for one item of `GET /conversations`.
@freezed
abstract class ConversationSummaryResponse with _$ConversationSummaryResponse {
  const factory ConversationSummaryResponse({
    /// Stable conversation identifier returned under `id`.
    required String id,

    /// User-visible conversation title returned under `title`.
    required String title,

    /// Latest message preview returned under `latestMessagePreview`.
    required String latestMessagePreview,

    /// Latest generation lifecycle (`queued`, `generating`, `completed`, or
    /// `failed`); unknown state-machine values fail fast.
    required ConversationGenerationStatus latestGenerationStatus,

    /// Whether the latest assistant reply is unread under `hasUnreadReply`.
    required bool hasUnreadReply,

    /// Latest message timestamp in ISO-8601 form under `lastMessageAt`.
    required DateTime lastMessageAt,

    /// Conversation creation timestamp in ISO-8601 form under `createdAt`.
    required DateTime createdAt,
  }) = _ConversationSummaryResponse;

  factory ConversationSummaryResponse.fromJson(Map<String, dynamic> json) =>
      _$ConversationSummaryResponseFromJson(json);
}

extension ConversationSummaryResponseMapping on ConversationSummaryResponse {
  /// Converts the transport summary into the domain conversation summary.
  ConversationSummary toEntity() => ConversationSummary(
    id: id,
    title: title,
    latestMessagePreview: latestMessagePreview,
    latestGenerationStatus: latestGenerationStatus,
    hasUnreadReply: hasUnreadReply,
    lastMessageAt: lastMessageAt,
    createdAt: createdAt,
  );
}
