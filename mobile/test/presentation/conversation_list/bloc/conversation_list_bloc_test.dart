import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/domain/conversation/entities/conversation_accepted_seed.dart';
import 'package:lifelight/domain/conversation/entities/conversation_cache_entry.dart';
import 'package:lifelight/domain/conversation/entities/conversation_page.dart';
import 'package:lifelight/domain/conversation/entities/conversation_summary.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';
import 'package:lifelight/domain/conversation/entities/send_message_result.dart';
import 'package:lifelight/domain/conversation/i_conversation_cache.dart';
import 'package:lifelight/domain/conversation/i_conversation_repository.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/bloc/conversation_list_bloc.dart';

import '../../../support/conversation_repository_test_stubs.dart';

void main() {
  test('loads the first cursor page on start', () async {
    final repository = _ConversationRepository();
    final cache = _ConversationListCache();
    final bloc = ConversationListBloc(repository, cache, 'user-1');
    addTearDown(bloc.close);

    bloc.add(const ConversationListEvent.started());
    await Future<void>.delayed(Duration.zero);

    expect(repository.requestedCursors, [null]);
    expect(bloc.state.status, AppBlocStatus.success);
    expect(bloc.state.conversations, [_conversation]);
    expect(bloc.state.endCursor, 'cursor-next');
    expect(bloc.state.hasNextPage, isTrue);
    expect(cache.lastWriteOwner, 'user-1');
    expect(cache.lastWrittenConversations, [_conversation]);
  });

  test('retains loaded rows when refresh fails', () async {
    final repository = _ConversationRepository();
    final bloc = ConversationListBloc(
      repository,
      _ConversationListCache(),
      'user-1',
    );
    addTearDown(bloc.close);

    bloc.add(const ConversationListEvent.started());
    await Future<void>.delayed(Duration.zero);

    repository.error = const AppFailure(AppFailureReason.network);
    bloc.add(const ConversationListEvent.refreshed());
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.status, AppBlocStatus.failure);
    expect(bloc.state.conversations, [_conversation]);
    expect(bloc.state.error, const AppFailure(AppFailureReason.network));
  });

  test('appends a de-duplicated cursor page once', () async {
    final repository = _PagedConversationRepository();
    final bloc = ConversationListBloc(
      repository,
      _ConversationListCache(),
      'user-1',
    );
    addTearDown(bloc.close);

    bloc.add(const ConversationListEvent.started());
    await Future<void>.delayed(Duration.zero);
    bloc.add(const ConversationListEvent.loadMoreRequested());
    await Future<void>.delayed(Duration.zero);

    expect(repository.requestedCursors, [null, 'cursor-next']);
    expect(bloc.state.conversations.map((conversation) => conversation.id), [
      'conversation-1',
      'conversation-2',
    ]);
    expect(bloc.state.hasNextPage, isFalse);

    bloc.add(const ConversationListEvent.loadMoreRequested());
    await Future<void>.delayed(Duration.zero);
    expect(repository.requestedCursors, [null, 'cursor-next']);
  });

  test(
    'retains an owner-scoped cache when the first network load fails',
    () async {
      final repository = _ConversationRepository()
        ..error = const AppFailure(AppFailureReason.network);
      final cache = _ConversationListCache()
        ..cachedEntries = [
          ConversationCacheEntry(
            conversationId: _cachedConversation.id,
            updatedAt: DateTime.utc(2026, 9, 12),
            summary: _cachedConversation,
          ),
        ];
      final bloc = ConversationListBloc(repository, cache, 'user-1');
      addTearDown(bloc.close);

      bloc.add(const ConversationListEvent.started());
      await Future<void>.delayed(Duration.zero);

      expect(cache.readOwners, ['user-1']);
      expect(bloc.state.status, AppBlocStatus.failure);
      expect(bloc.state.conversations, [_cachedConversation]);
    },
  );

  test(
    'shows a cached accepted seed before a refreshed page completes',
    () async {
      final repository = _DelayedConversationRepository();
      final cache = _ConversationListCache()
        ..cachedEntries = [
          ConversationCacheEntry(
            conversationId: _acceptedSeed.conversationId,
            updatedAt: DateTime.utc(2026, 9, 15, 9),
            acceptedSeed: _acceptedSeed,
          ),
        ];
      final bloc = ConversationListBloc(repository, cache, 'user-1');
      addTearDown(bloc.close);

      bloc.add(const ConversationListEvent.refreshed());
      await Future<void>.delayed(Duration.zero);

      expect(cache.readOwners, ['user-1']);
      expect(bloc.state.conversations, hasLength(1));
      expect(bloc.state.conversations.single.id, _acceptedSeed.conversationId);
      expect(
        bloc.state.conversations.single.latestMessagePreview,
        _acceptedSeed.userMessage,
      );

      repository.complete(
        const ConversationPage(
          conversations: [],
          endCursor: null,
          hasNextPage: false,
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state.conversations.map((item) => item.id), [
        _acceptedSeed.conversationId,
      ]);
    },
  );
}

final _conversation = ConversationSummary(
  id: 'conversation-1',
  title: 'Morning guidance',
  latestMessagePreview: 'Focus on one clear next step.',
  latestGenerationStatus: ConversationGenerationStatus.completed,
  hasUnreadReply: false,
  lastMessageAt: DateTime.utc(2026, 9, 14, 9, 30),
  createdAt: DateTime.utc(2026, 9, 14, 9),
);

final _secondConversation = ConversationSummary(
  id: 'conversation-2',
  title: 'Evening reflection',
  latestMessagePreview: 'Take one thing at a time.',
  latestGenerationStatus: ConversationGenerationStatus.generating,
  hasUnreadReply: false,
  lastMessageAt: DateTime.utc(2026, 9, 13, 9, 30),
  createdAt: DateTime.utc(2026, 9, 13, 9),
);

final _cachedConversation = ConversationSummary(
  id: 'conversation-cached',
  title: 'Cached guidance',
  latestMessagePreview: 'Available offline.',
  latestGenerationStatus: ConversationGenerationStatus.completed,
  hasUnreadReply: false,
  lastMessageAt: DateTime.utc(2026, 9, 12, 9, 30),
  createdAt: DateTime.utc(2026, 9, 12, 9),
);

const _acceptedSeed = ConversationAcceptedSeed(
  conversationId: 'conversation-pending',
  userMessageId: 'message-user-1',
  assistantMessageId: 'message-assistant-1',
  clientMessageId: 'client-message-1',
  userMessage: 'Please guide me today.',
  generationStatus: ConversationGenerationStatus.queued,
  latestEventSequence: 1,
);

final class _ConversationListCache implements IConversationCache {
  List<ConversationCacheEntry> cachedEntries = const [];
  final readOwners = <String>[];
  String? lastWriteOwner;
  List<ConversationSummary>? lastWrittenConversations;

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
  }) async {
    readOwners.add(ownerUserId);
    return cachedEntries;
  }

  @override
  Future<void> upsert({
    required String ownerUserId,
    required ConversationCacheEntry entry,
  }) async {}

  @override
  Future<void> upsertSummaries({
    required String ownerUserId,
    required List<ConversationSummary> summaries,
  }) async {
    lastWriteOwner = ownerUserId;
    lastWrittenConversations = summaries;
  }

  @override
  Future<void> upsertAcceptedSeed({
    required String ownerUserId,
    required ConversationAcceptedSeed seed,
    required DateTime updatedAt,
  }) async {}
}

final class _ConversationRepository
    with ConversationRepositoryTestStubs
    implements IConversationRepository {
  final requestedCursors = <String?>[];
  AppFailure? error;

  @override
  Future<ConversationPage> getConversations({
    String? after,
    int limit = 20,
  }) async {
    requestedCursors.add(after);
    if (error case final failure?) throw failure;
    return ConversationPage(
      conversations: [_conversation],
      endCursor: 'cursor-next',
      hasNextPage: true,
    );
  }

  @override
  Future<SendMessageResult> createConversation(CreateConversationInput input) =>
      throw UnimplementedError();
}

final class _DelayedConversationRepository
    with ConversationRepositoryTestStubs
    implements IConversationRepository {
  final _completer = Completer<ConversationPage>();

  @override
  Future<ConversationPage> getConversations({String? after, int limit = 20}) =>
      _completer.future;

  void complete(ConversationPage page) => _completer.complete(page);

  @override
  Future<SendMessageResult> createConversation(CreateConversationInput input) =>
      throw UnimplementedError();
}

final class _PagedConversationRepository
    with ConversationRepositoryTestStubs
    implements IConversationRepository {
  final requestedCursors = <String?>[];

  @override
  Future<ConversationPage> getConversations({
    String? after,
    int limit = 20,
  }) async {
    requestedCursors.add(after);
    return after == null
        ? ConversationPage(
            conversations: [_conversation],
            endCursor: 'cursor-next',
            hasNextPage: true,
          )
        : ConversationPage(
            conversations: [_conversation, _secondConversation],
            endCursor: null,
            hasNextPage: false,
          );
  }

  @override
  Future<SendMessageResult> createConversation(CreateConversationInput input) =>
      throw UnimplementedError();
}
