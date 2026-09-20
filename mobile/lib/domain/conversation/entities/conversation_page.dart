import 'conversation_summary.dart';

/// Cursor page returned by the conversation list operation.
final class ConversationPage {
  const ConversationPage({
    required this.conversations,
    required this.endCursor,
    required this.hasNextPage,
  });

  /// Conversation summaries in the order supplied by the server.
  final List<ConversationSummary> conversations;

  /// Opaque cursor for the next page, or null when the server omits it.
  final String? endCursor;

  /// Whether another page can be requested after [endCursor].
  final bool hasNextPage;
}
