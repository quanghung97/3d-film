import 'entities/conversation_accepted_seed.dart';
import 'entities/conversation_cache_entry.dart';
import 'entities/conversation_summary.dart';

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

  /// Upserts recent summaries without dropping any cached detail fields, and
  /// reconciles the owner's cache against this authoritative fetch: a
  /// summary-only record absent from [summaries] and holding no detail or
  /// accepted seed is evicted, so a conversation the server no longer
  /// returns cannot linger as stale data.
  ///
  /// Implementations must persist the batch, reconciliation, and owner
  /// eviction atomically so a list refresh cannot race a detail stream into
  /// a partial cache state.
  Future<void> upsertSummaries({
    required String ownerUserId,
    required List<ConversationSummary> summaries,
  });

  /// Attaches an accepted [seed] without dropping any cached transcript.
  ///
  /// Implementations must read and write the existing record in one
  /// transaction so an accepted follow-up cannot replace the cached summary,
  /// detail, messages, or older cursor that the fallback transcript needs.
  Future<void> upsertAcceptedSeed({
    required String ownerUserId,
    required ConversationAcceptedSeed seed,
    required DateTime updatedAt,
  });

  /// Removes every cached Conversation owned by [ownerUserId].
  Future<void> clearOwner({required String ownerUserId});
}
