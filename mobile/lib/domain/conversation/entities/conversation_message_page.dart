import 'package:freezed_annotation/freezed_annotation.dart';

import 'conversation_message.dart';

part 'conversation_message_page.freezed.dart';

/// Cursor metadata for a chronological Conversation message page.
@freezed
abstract class ConversationMessagePage with _$ConversationMessagePage {
  /// Creates a message page and its opaque cursors.
  const factory ConversationMessagePage({
    /// Messages in chronological display order.
    required List<ConversationMessage> messages,

    /// Cursor identifying the first returned message, when present.
    required String? startCursor,

    /// Cursor used to request the next older page.
    required String? endCursor,

    /// Whether the backend has another older page after [endCursor].
    required bool hasNextPage,

    /// Whether the page has a previous cursor in server terms.
    required bool hasPreviousPage,
  }) = _ConversationMessagePage;
}
