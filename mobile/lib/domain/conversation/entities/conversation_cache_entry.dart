import 'package:freezed_annotation/freezed_annotation.dart';

import 'conversation_accepted_seed.dart';
import 'conversation_detail.dart';
import 'conversation_message.dart';
import 'conversation_summary.dart';

part 'conversation_cache_entry.freezed.dart';

/// Domain value persisted by the single owner-scoped Conversation cache.
@freezed
abstract class ConversationCacheEntry with _$ConversationCacheEntry {
  /// Creates a cache entry for a summary, detail, or accepted seed.
  const factory ConversationCacheEntry({
    /// Backend conversation identifier.
    required String conversationId,

    /// Local cache write timestamp used only for diagnostics/eviction context.
    required DateTime updatedAt,

    /// Cached summary; null is allowed only for a temporary accepted seed.
    ConversationSummary? summary,

    /// Cached detail metadata, when a server snapshot has been received.
    ConversationDetail? detail,

    /// Chronological newest messages retained for this conversation.
    @Default(<ConversationMessage>[]) List<ConversationMessage> messages,

    /// Opaque cursor for the next older page.
    String? olderCursor,

    /// Whether the server reports another older page.
    @Default(false) bool hasOlderMessages,

    /// Accepted command seed awaiting authoritative detail reconciliation.
    ConversationAcceptedSeed? acceptedSeed,
  }) = _ConversationCacheEntry;
}
