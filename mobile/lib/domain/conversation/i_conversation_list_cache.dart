import 'entities/conversation_page.dart';
import 'entities/conversation_summary.dart';

/// Durable, owner-scoped cache contract for recent Conversation summaries.
abstract interface class IConversationListCache {
  /// Reads cached Conversation summaries for [ownerUserId], or returns null.
  Future<ConversationPage?> read({required String ownerUserId});

  /// Persists recent Conversation summaries for [ownerUserId].
  Future<void> write({
    required String ownerUserId,
    required List<ConversationSummary> conversations,
  });

  /// Removes the persisted Conversation summary cache.
  Future<void> clear();
}
