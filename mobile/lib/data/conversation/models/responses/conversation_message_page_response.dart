import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/domain/conversation/entities/conversation_message_page.dart';

import 'conversation_message_response.dart';

part 'conversation_message_page_response.freezed.dart';
part 'conversation_message_page_response.g.dart';

/// Cursor-paginated message collection nested in Conversation detail.
@freezed
abstract class ConversationMessagePageResponse
    with _$ConversationMessagePageResponse {
  /// Creates a strict message page response model.
  const factory ConversationMessagePageResponse({
    /// Messages returned in server response order.
    required List<ConversationMessageResponse> data,

    /// Cursor metadata for older-message pagination.
    required ApiPaginationMeta meta,
  }) = _ConversationMessagePageResponse;

  /// Decodes one nested message page.
  factory ConversationMessagePageResponse.fromJson(Map<String, dynamic> json) =>
      _$ConversationMessagePageResponseFromJson(json);
}

/// Maps the nested response page to the chronological domain page.
extension ConversationMessagePageResponseMapping
    on ConversationMessagePageResponse {
  /// Converts each message and preserves all cursor metadata.
  ConversationMessagePage toEntity() => ConversationMessagePage(
    messages: data.map((message) => message.toEntity()).toList(growable: false),
    startCursor: meta.startCursor,
    endCursor: meta.endCursor,
    hasNextPage: meta.hasNextPage,
    hasPreviousPage: meta.hasPrevPage,
  );
}
