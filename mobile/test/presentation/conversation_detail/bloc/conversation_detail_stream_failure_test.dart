import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/identifiers/client_message_id_generator.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/conversation/entities/conversation_accepted_seed.dart';
import 'package:lifelight/domain/conversation/entities/conversation_cache_entry.dart';
import 'package:lifelight/domain/conversation/entities/conversation_detail.dart';
import 'package:lifelight/domain/conversation/entities/conversation_message.dart';
import 'package:lifelight/domain/conversation/entities/conversation_message_page.dart';
import 'package:lifelight/domain/conversation/entities/conversation_page.dart';
import 'package:lifelight/domain/conversation/entities/conversation_stream_event.dart';
import 'package:lifelight/domain/conversation/entities/conversation_summary.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';
import 'package:lifelight/domain/conversation/entities/send_message_input.dart';
import 'package:lifelight/domain/conversation/entities/send_message_result.dart';
import 'package:lifelight/domain/conversation/i_conversation_cache.dart';
import 'package:lifelight/domain/conversation/i_conversation_repository.dart';
import 'package:lifelight/presentation/conversation_detail/bloc/conversation_detail_bloc.dart';

void main() {
  test('treats stream EOF without a terminal event as reconnecting', () async {
    final repository = _Repository();
    final bloc = ConversationDetailBloc(repository, _Cache(), _Ids(), 'user-1');
    addTearDown(() async {
      await bloc.close();
      await repository.controller.close();
    });

    bloc.add(const ConversationDetailEvent.started('conversation-1'));
    await _settle();
    await repository.controller.close();
    await _settle();

    expect(
      bloc.state.connectionState,
      ConversationConnectionState.reconnecting,
    );
    expect(bloc.state.nonBlockingError, isA<ApiException>());
  });
}

Future<void> _settle() async {
  for (var index = 0; index < 8; index++) {
    await Future<void>.delayed(Duration.zero);
  }
}

final class _Repository implements IConversationRepository {
  // Closed by the test tear-down after the EOF assertion.
  // ignore: close_sinks
  final controller = StreamController<ConversationStreamEvent>();

  @override
  Future<ConversationPage> getConversations({String? after, int limit = 20}) =>
      throw UnimplementedError();

  @override
  Future<ConversationDetail> getConversation(
    String conversationId, {
    String? after,
    int limit = 20,
  }) async => _detail();

  @override
  Future<SendMessageResult> createConversation(CreateConversationInput input) =>
      throw UnimplementedError();

  @override
  Future<SendMessageResult> sendMessage(
    String conversationId,
    SendMessageInput input,
  ) => throw UnimplementedError();

  @override
  Stream<ConversationStreamEvent> streamMessage(
    String assistantMessageId, {
    required int after,
  }) => controller.stream;

  @override
  Future<void> markConversationRead(String conversationId) async {}

  @override
  Future<void> reportMessage(String assistantMessageId, String reason) async {}
}

final class _Cache implements IConversationCache {
  @override
  Future<void> clearOwner({required String ownerUserId}) async {}

  @override
  Future<ConversationCacheEntry?> readConversation({
    required String ownerUserId,
    required String conversationId,
  }) async => null;

  @override
  Future<List<ConversationCacheEntry>> readRecent({
    required String ownerUserId,
  }) async => const [];

  @override
  Future<void> upsert({
    required String ownerUserId,
    required ConversationCacheEntry entry,
  }) async {}

  @override
  Future<void> upsertSummaries({
    required String ownerUserId,
    required List<ConversationSummary> summaries,
  }) async {}

  @override
  Future<void> upsertAcceptedSeed({
    required String ownerUserId,
    required ConversationAcceptedSeed seed,
    required DateTime updatedAt,
  }) async {}
}

final class _Ids implements IClientMessageIdGenerator {
  @override
  String generate() => '550e8400-e29b-41d4-a716-446655440000';
}

ConversationDetail _detail() => ConversationDetail(
  id: 'conversation-1',
  title: 'Conversation',
  settings: const ConversationSettings(
    mode: 'western',
    personaId: 'digital-soulmate',
    language: 'en',
  ),
  messages: ConversationMessagePage(
    messages: [
      ConversationMessage(
        id: 'assistant-1',
        role: ConversationMessageRole.assistant,
        content: '',
        status: ConversationMessageStatus.generating,
        isComplete: false,
        createdAt: DateTime.utc(2026, 9, 16),
        latestEventSequence: 1,
      ),
    ],
    startCursor: null,
    endCursor: null,
    hasNextPage: false,
    hasPreviousPage: false,
  ),
  lastMessageAt: DateTime.utc(2026, 9, 16),
  createdAt: DateTime.utc(2026, 9, 16),
);
