import 'entities/conversation_cache_entry.dart';

/// Owner-scoped local fallback cache for Conversation summaries and detail.
abstract interface class IConversationCache {
  /// Reads one cached Conversation for [ownerUserId], if present and valid.
  Future<ConversationCacheEntry?> readConversation({
    required String ownerUserId,
    required String conversationId,
  });

  /// Reads cached summaries for [ownerUserId] in newest-activity order.
  Future<List<ConversationCacheEntry>> readRecent({
    required String ownerUserId,
  });

  /// Upserts one entry and atomically trims the owner to the newest 20 records.
  Future<void> upsert({
    required String ownerUserId,
    required ConversationCacheEntry entry,
  });

  /// Removes every cached Conversation owned by [ownerUserId].
  Future<void> clearOwner({required String ownerUserId});
}
