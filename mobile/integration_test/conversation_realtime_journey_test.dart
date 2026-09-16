import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/core/i18n/app_language_manager.dart';
import 'package:lifelight/core/identifiers/client_message_id_generator.dart';
import 'package:lifelight/core/theme/app_theme.dart';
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
import 'package:lifelight/domain/location/entities/location_coordinate.dart';
import 'package:lifelight/domain/location/i_location_manager.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/conversation_compose/bloc/conversation_compose_bloc.dart';
import 'package:lifelight/presentation/conversation_compose/conversation_compose_screen.dart';
import 'package:lifelight/presentation/conversation_compose/keys/conversation_compose_key.dart';
import 'package:lifelight/presentation/conversation_detail/bloc/conversation_detail_bloc.dart';
import 'package:lifelight/presentation/conversation_detail/conversation_detail_screen.dart';
import 'package:lifelight/presentation/conversation_detail/keys/conversation_detail_key.dart';
import 'package:lifelight/presentation/conversation_list/bloc/conversation_list_bloc.dart';
import 'package:lifelight/presentation/conversation_list/conversation_list_screen.dart';
import 'package:lifelight/presentation/conversation_list/keys/conversation_list_key.dart';

import '../test/support/conversation_repository_test_stubs.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'creates, streams, follows up, reconciles, and loads older messages',
    (tester) async {
      _setViewport(tester);
      final repository = _RealtimeConversationRepository();
      final cache = _ConversationCache();
      final router = _buildRouter(repository, cache);
      addTearDown(() async {
        router.dispose();
        await repository.dispose();
      });

      await tester.pumpWidget(_harness(router));
      await _pumpFrames(tester);

      expect(find.byKey(ConversationListKey.emptyState), findsOneWidget);
      await tester.tap(find.byKey(ConversationListKey.startAskingButton));
      await _pumpFrames(tester);
      expect(find.byKey(ConversationComposeKey.screen), findsOneWidget);

      await tester.enterText(
        find.byKey(ConversationComposeKey.questionField),
        'What should I focus on next?',
      );
      await tester.tap(find.byKey(ConversationComposeKey.sendAction));
      await _pumpFrames(tester);

      expect(find.byKey(ConversationDetailKey.screen), findsOneWidget);
      expect(repository.createdInputs, hasLength(1));
      expect(repository.streamAfter, [1]);

      repository.emit(
        const ConversationStatusStreamEvent(
          sequence: 2,
          assistantMessageId: 'assistant-message-1',
          status: ConversationMessageStatus.generating,
        ),
      );
      repository.emit(
        const ConversationTextDeltaStreamEvent(
          sequence: 3,
          assistantMessageId: 'assistant-message-1',
          content: 'Focus on one clear step.',
        ),
      );
      repository.emit(
        ConversationDoneStreamEvent(
          sequence: 4,
          assistantMessageId: 'assistant-message-1',
          completedAt: DateTime.utc(2026, 9, 16, 1, 2),
        ),
      );
      await _pumpFrames(tester);

      expect(
        find.byKey(ConversationDetailKey.messageContent('assistant-message-1')),
        findsOneWidget,
      );
      expect(repository.latestAssistant?.isComplete, isTrue);

      await tester.enterText(
        find.byKey(ConversationComposeKey.questionField),
        'Can you explain that further?',
      );
      await tester.tap(find.byKey(ConversationComposeKey.sendAction));
      await _pumpFrames(tester);
      expect(repository.sentInputs, hasLength(1));
      expect(repository.streamAfter, [1, 1]);

      repository.emit(
        const ConversationStatusStreamEvent(
          sequence: 2,
          assistantMessageId: 'assistant-message-2',
          status: ConversationMessageStatus.generating,
        ),
      );
      repository.emit(
        const ConversationTextDeltaStreamEvent(
          sequence: 3,
          assistantMessageId: 'assistant-message-2',
          content: 'Here is the next detail.',
        ),
      );
      await _pumpFrames(tester);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await _pumpFrames(tester);
      expect(repository.streamCancelCount, greaterThanOrEqualTo(1));

      repository.completeLatestAssistant();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await _pumpFrames(tester);
      expect(repository.detailRequests, contains(null));
      expect(repository.latestAssistant?.isComplete, isTrue);

      await tester.drag(
        find.byKey(ConversationDetailKey.scrollable),
        const Offset(0, 1200),
      );
      await _pumpFrames(tester);

      expect(repository.detailRequests, contains('older-1'));
      expect(
        find.byKey(ConversationDetailKey.messageRow('older-user-1')),
        findsOneWidget,
      );
    },
  );
}

GoRouter _buildRouter(
  _RealtimeConversationRepository repository,
  _ConversationCache cache,
) => GoRouter(
  initialLocation: Routes.conversationList,
  routes: [
    GoRoute(
      path: Routes.conversationList,
      builder: (context, state) => BlocProvider(
        create: (_) =>
            ConversationListBloc(repository, cache, 'user-1')
              ..add(const ConversationListEvent.started()),
        child: const Scaffold(body: ConversationListScreen()),
      ),
    ),
    GoRoute(
      path: Routes.conversationCompose,
      builder: (context, state) => BlocProvider(
        create: (_) => ConversationComposeBloc(
          repository,
          _LocationManager(),
          AppLanguageManager()..updateLanguage('en'),
          _ClientMessageIdGenerator(),
          'user-1',
        ),
        child: const ConversationComposeScreen(),
      ),
    ),
    GoRoute(
      path: Routes.conversationDetail,
      builder: (context, state) {
        final seed = state.extra as ConversationAcceptedSeed?;
        return BlocProvider(
          create: (_) =>
              ConversationDetailBloc(
                repository,
                cache,
                _ClientMessageIdGenerator(),
                'user-1',
              )..add(
                ConversationDetailEvent.started(
                  state.pathParameters['conversationId']!,
                  acceptedSeed: seed,
                ),
              ),
          child: const ConversationDetailScreen(),
        );
      },
    ),
  ],
);

Widget _harness(GoRouter router) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp.router(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.dark,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: router,
  ),
);

Future<void> _pumpFrames(WidgetTester tester) async {
  for (var index = 0; index < 8; index++) {
    await tester.pump(const Duration(milliseconds: 20));
  }
}

void _setViewport(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

final class _RealtimeConversationRepository
    with ConversationRepositoryTestStubs
    implements IConversationRepository {
  _RealtimeConversationRepository() : _detail = _initialDetail();

  final createdInputs = <CreateConversationInput>[];
  final sentInputs = <SendMessageInput>[];
  final detailRequests = <String?>[];
  final streamAfter = <int>[];
  final _streams = <StreamController<ConversationStreamEvent>>[];
  ConversationDetail _detail;
  var _conversationCreated = false;
  int streamCancelCount = 0;

  ConversationMessage? get latestAssistant =>
      _detail.messages.messages.lastWhere(
        (message) => message.role == ConversationMessageRole.assistant,
      );

  @override
  Future<ConversationPage> getConversations({
    String? after,
    int limit = 20,
  }) async => ConversationPage(
    conversations: !_conversationCreated
        ? const []
        : [
            ConversationSummary(
              id: _detail.id,
              title: _detail.title,
              latestMessagePreview: latestAssistant?.content ?? _detail.title,
              latestGenerationStatus: _generationStatus(
                latestAssistant!.status,
              ),
              hasUnreadReply: false,
              lastMessageAt: _detail.lastMessageAt,
              createdAt: _detail.createdAt,
            ),
          ],
    endCursor: null,
    hasNextPage: false,
  );

  @override
  Future<ConversationDetail> getConversation(
    String conversationId, {
    String? after,
    int limit = 20,
  }) async {
    detailRequests.add(after);
    if (after == 'older-1') return _olderPage();
    return _detail;
  }

  @override
  Future<SendMessageResult> createConversation(
    CreateConversationInput input,
  ) async {
    createdInputs.add(input);
    _conversationCreated = true;
    _detail = _detail.copyWith(
      messages: _detail.messages.copyWith(
        messages: [
          ..._detail.messages.messages,
          _message(
            'user-message-1',
            role: ConversationMessageRole.user,
            content: input.message,
            createdAt: 100,
            clientMessageId: input.clientMessageId,
          ),
          _message(
            'assistant-message-1',
            status: ConversationMessageStatus.queued,
            content: '',
            createdAt: 101,
            latestSequence: 1,
          ),
        ],
      ),
    );
    return const SendMessageResult(
      conversationId: 'conversation-1',
      userMessageId: 'user-message-1',
      assistantMessageId: 'assistant-message-1',
      generationStatus: ConversationGenerationStatus.queued,
      latestEventSequence: 1,
    );
  }

  @override
  Future<SendMessageResult> sendMessage(
    String conversationId,
    SendMessageInput input,
  ) async {
    sentInputs.add(input);
    _detail = _detail.copyWith(
      messages: _detail.messages.copyWith(
        messages: [
          ..._detail.messages.messages,
          _message(
            'user-message-2',
            role: ConversationMessageRole.user,
            content: input.message,
            createdAt: 102,
            clientMessageId: input.clientMessageId,
          ),
          _message(
            'assistant-message-2',
            status: ConversationMessageStatus.queued,
            content: '',
            createdAt: 103,
            latestSequence: 1,
          ),
        ],
      ),
    );
    return const SendMessageResult(
      conversationId: 'conversation-1',
      userMessageId: 'user-message-2',
      assistantMessageId: 'assistant-message-2',
      generationStatus: ConversationGenerationStatus.queued,
      latestEventSequence: 1,
    );
  }

  @override
  Stream<ConversationStreamEvent> streamMessage(
    String assistantMessageId, {
    required int after,
  }) {
    streamAfter.add(after);
    final controller = StreamController<ConversationStreamEvent>(
      onCancel: () {
        streamCancelCount++;
      },
    );
    _streams.add(controller);
    return controller.stream;
  }

  @override
  Future<void> markConversationRead(String conversationId) async {}

  @override
  Future<void> reportMessage(String assistantMessageId, String reason) async {}

  void emit(ConversationStreamEvent event) {
    _applyEvent(event);
    _streams.last.add(event);
  }

  void completeLatestAssistant() {
    final assistant = latestAssistant!;
    _applyEvent(
      ConversationDoneStreamEvent(
        sequence: assistant.latestEventSequence + 1,
        assistantMessageId: assistant.id,
        completedAt: DateTime.utc(2026, 9, 16, 1, 3),
      ),
    );
  }

  Future<void> dispose() async {
    for (final stream in _streams) {
      await stream.close();
    }
  }

  void _applyEvent(ConversationStreamEvent event) {
    final messages = [..._detail.messages.messages];
    final index = messages.indexWhere(
      (message) => message.id == event.assistantMessageId,
    );
    if (index < 0) return;
    final current = messages[index];
    messages[index] = switch (event) {
      ConversationStatusStreamEvent(:final status) => current.copyWith(
        status: status,
        isComplete: false,
        latestEventSequence: event.sequence,
      ),
      ConversationTextDeltaStreamEvent(:final content) => current.copyWith(
        content: current.content + content,
        latestEventSequence: event.sequence,
      ),
      ConversationDoneStreamEvent() => current.copyWith(
        status: ConversationMessageStatus.completed,
        isComplete: true,
        latestEventSequence: event.sequence,
      ),
      ConversationErrorStreamEvent(:final code) => current.copyWith(
        status: ConversationMessageStatus.failed,
        isComplete: false,
        failureCode: code,
        latestEventSequence: event.sequence,
      ),
    };
    _detail = _detail.copyWith(
      messages: _detail.messages.copyWith(messages: messages),
    );
  }

  ConversationDetail _olderPage() => _detail.copyWith(
    messages: ConversationMessagePage(
      messages: [
        _message(
          'older-user-1',
          role: ConversationMessageRole.user,
          content: 'An older question from this conversation.',
          createdAt: 1,
        ),
        _message(
          'older-assistant-1',
          content: 'An older answer from this conversation.',
          createdAt: 2,
        ),
      ],
      startCursor: null,
      endCursor: null,
      hasNextPage: false,
      hasPreviousPage: true,
    ),
  );
}

ConversationDetail _initialDetail() => ConversationDetail(
  id: 'conversation-1',
  title: 'Morning guidance',
  settings: const ConversationSettings(
    mode: 'western',
    personaId: 'digital-soulmate',
    language: 'en',
  ),
  messages: ConversationMessagePage(
    messages: [
      for (var index = 0; index < 7; index++) ...[
        _message(
          'history-user-$index',
          role: ConversationMessageRole.user,
          content: 'Previous question $index with enough context to scroll.',
          createdAt: index * 2 + 1,
        ),
        _message(
          'history-assistant-$index',
          content: 'Previous answer $index with enough context to scroll.',
          createdAt: index * 2 + 2,
        ),
      ],
    ],
    startCursor: null,
    endCursor: 'older-1',
    hasNextPage: true,
    hasPreviousPage: false,
  ),
  lastMessageAt: DateTime.utc(2026, 9, 16, 1),
  createdAt: DateTime.utc(2026, 9, 16),
);

ConversationMessage _message(
  String id, {
  required String content,
  required int createdAt,
  ConversationMessageRole role = ConversationMessageRole.assistant,
  ConversationMessageStatus status = ConversationMessageStatus.completed,
  String? clientMessageId,
  int latestSequence = 0,
}) => ConversationMessage(
  id: id,
  role: role,
  content: content,
  status: status,
  isComplete: status == ConversationMessageStatus.completed,
  clientMessageId: clientMessageId,
  createdAt: DateTime.utc(2026, 9, 16, 0, 0, createdAt),
  latestEventSequence: latestSequence,
);

ConversationGenerationStatus _generationStatus(
  ConversationMessageStatus status,
) => switch (status) {
  ConversationMessageStatus.queued => ConversationGenerationStatus.queued,
  ConversationMessageStatus.generating =>
    ConversationGenerationStatus.generating,
  ConversationMessageStatus.completed => ConversationGenerationStatus.completed,
  ConversationMessageStatus.failed => ConversationGenerationStatus.failed,
};

final class _ConversationCache implements IConversationCache {
  final entries = <String, ConversationCacheEntry>{};

  @override
  Future<void> clearOwner({required String ownerUserId}) async {
    entries.clear();
  }

  @override
  Future<ConversationCacheEntry?> readConversation({
    required String ownerUserId,
    required String conversationId,
  }) async => entries[conversationId];

  @override
  Future<List<ConversationCacheEntry>> readRecent({
    required String ownerUserId,
  }) async => entries.values.toList();

  @override
  Future<void> upsert({
    required String ownerUserId,
    required ConversationCacheEntry entry,
  }) async {
    entries[entry.conversationId] = entry;
  }

  @override
  Future<void> upsertSummaries({
    required String ownerUserId,
    required List<ConversationSummary> summaries,
  }) async {}
}

final class _LocationManager implements ILocationManager {
  @override
  Future<LocationCoordinate?> getLocationForMessage({
    String? ownerUserId,
  }) async => null;

  @override
  Stream<LocationCoordinate> get positionUpdates => const Stream.empty();

  @override
  Future<void> dispose() async {}
}

final class _ClientMessageIdGenerator implements IClientMessageIdGenerator {
  var _index = 0;

  @override
  String generate() {
    _index++;
    return '550e8400-e29b-41d4-a716-44665544000$_index';
  }
}
