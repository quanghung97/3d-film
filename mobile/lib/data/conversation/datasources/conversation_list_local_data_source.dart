import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/data/conversation/models/responses/conversation_summary_response.dart';
import 'package:lifelight/domain/conversation/entities/conversation_page.dart';
import 'package:lifelight/domain/conversation/entities/conversation_summary.dart';
import 'package:lifelight/domain/conversation/i_conversation_list_cache.dart';

/// Local Conversation list cache data source.
@LazySingleton(as: IConversationListCache)
final class ConversationListLocalDataSource implements IConversationListCache {
  ConversationListLocalDataSource(this._secureStore);

  final SecureStore _secureStore;

  static const _cacheKey = 'app.conversation_list_cache';
  static const _schemaVersion = 1;
  static const _maxCachedConversations = 20;

  @override
  Future<ConversationPage?> read({required String ownerUserId}) async {
    final encodedPayload = await _readPayload();
    if (encodedPayload == null) return null;

    try {
      final decodedPayload = jsonDecode(encodedPayload);
      if (decodedPayload is! Map) throw const FormatException();
      final payload = Map<String, dynamic>.from(decodedPayload);
      if (payload['version'] != _schemaVersion ||
          payload['ownerUserId'] != ownerUserId) {
        await _invalidate();
        return null;
      }

      final rawConversations = payload['conversations'];
      if (rawConversations is! List) throw const FormatException();
      final conversations = rawConversations.map((rawConversation) {
        if (rawConversation is! Map) throw const FormatException();
        return ConversationSummaryResponse.fromJson(
          Map<String, dynamic>.from(rawConversation),
        ).toEntity();
      }).toList();
      final sortedConversations = _sortAndLimit(conversations);

      return ConversationPage(
        conversations: sortedConversations,
        endCursor: null,
        hasNextPage: false,
      );
    } catch (_) {
      await _invalidate();
      return null;
    }
  }

  @override
  Future<void> write({
    required String ownerUserId,
    required List<ConversationSummary> conversations,
  }) async {
    try {
      final payload = <String, dynamic>{
        'version': _schemaVersion,
        'ownerUserId': ownerUserId,
        'conversations': _sortAndLimit(
          conversations,
        ).map(_conversationToJson).toList(growable: false),
      };
      await _secureStore.write(_cacheKey, jsonEncode(payload));
    } catch (_) {
      // The cache is an optimization and must not fail its caller.
    }
  }

  @override
  Future<void> clear() => _invalidate();

  Future<String?> _readPayload() async {
    try {
      return await _secureStore.read(_cacheKey);
    } catch (_) {
      return null;
    }
  }

  Future<void> _invalidate() async {
    try {
      await _secureStore.delete(_cacheKey);
    } catch (_) {
      // A failed invalidation still represents a cache miss to the caller.
    }
  }

  List<ConversationSummary> _sortAndLimit(
    Iterable<ConversationSummary> conversations,
  ) {
    final sorted = conversations.toList(growable: true)
      ..sort(_compareConversations);
    return sorted.take(_maxCachedConversations).toList(growable: false);
  }

  int _compareConversations(
    ConversationSummary first,
    ConversationSummary second,
  ) {
    final activityComparison = second.lastMessageAt.compareTo(
      first.lastMessageAt,
    );
    if (activityComparison != 0) return activityComparison;
    return second.id.compareTo(first.id);
  }

  Map<String, dynamic> _conversationToJson(ConversationSummary conversation) {
    return ConversationSummaryResponse(
      id: conversation.id,
      title: conversation.title,
      latestMessagePreview: conversation.latestMessagePreview,
      latestGenerationStatus: conversation.latestGenerationStatus,
      hasUnreadReply: conversation.hasUnreadReply,
      lastMessageAt: conversation.lastMessageAt,
      createdAt: conversation.createdAt,
    ).toJson();
  }
}
