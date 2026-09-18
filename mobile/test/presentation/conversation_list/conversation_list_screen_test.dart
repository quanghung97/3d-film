import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/conversation/entities/conversation_accepted_seed.dart';
import 'package:lifelight/domain/conversation/entities/conversation_cache_entry.dart';
import 'package:lifelight/domain/conversation/entities/conversation_page.dart';
import 'package:lifelight/domain/conversation/entities/conversation_summary.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';
import 'package:lifelight/domain/conversation/entities/send_message_result.dart';
import 'package:lifelight/domain/conversation/i_conversation_cache.dart';
import 'package:lifelight/domain/conversation/i_conversation_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/bloc/conversation_list_bloc.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/conversation_list_screen.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/keys/conversation_list_key.dart';

import '../../support/conversation_repository_test_stubs.dart';

void main() {
  testWidgets('opens the composer from the empty conversation list', (
    tester,
  ) async {
    _setFigmaViewport(tester);
    final bloc = ConversationListBloc(
      _EmptyConversationRepository(),
      _ConversationListCache(),
      'user-1',
    )..add(const ConversationListEvent.started());
    addTearDown(bloc.close);
    final router = GoRouter(
      initialLocation: '/conversations',
      routes: [
        GoRoute(
          path: '/conversations',
          builder: (context, state) => BlocProvider.value(
            value: bloc,
            child: const Scaffold(body: ConversationListScreen()),
          ),
        ),
        GoRoute(
          path: '/conversations/new',
          builder: (context, state) =>
              const Scaffold(key: ConversationComposeKey.screen),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(_harness(router));
    await tester.pump();
    await tester.pump();

    expect(find.byKey(ConversationListKey.screen), findsOneWidget);
    expect(find.byKey(ConversationListKey.emptyState), findsOneWidget);
    final action = find.byKey(ConversationListKey.startAskingButton);
    expect(action, findsOneWidget);

    await tester.ensureVisible(action);
    await tester.tap(action);
    await tester.pumpAndSettle();

    expect(find.byKey(ConversationComposeKey.screen), findsOneWidget);
  });

  testWidgets('shows retry after an initial load error and reloads the list', (
    tester,
  ) async {
    _setFigmaViewport(tester);
    final repository = _RetryableConversationRepository();
    final bloc = ConversationListBloc(
      repository,
      _ConversationListCache(),
      'user-1',
    )..add(const ConversationListEvent.started());
    addTearDown(bloc.close);
    final router = GoRouter(
      initialLocation: '/conversations',
      routes: [
        GoRoute(
          path: '/conversations',
          builder: (context, state) => BlocProvider.value(
            value: bloc,
            child: const Scaffold(body: ConversationListScreen()),
          ),
        ),
        GoRoute(
          path: '/conversations/new',
          builder: (context, state) => const Scaffold(),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(_harness(router));
    await tester.pump();
    await tester.pump();

    final retry = find.byKey(ConversationListKey.retryButton);
    expect(find.byKey(ConversationListKey.errorState), findsOneWidget);
    expect(retry, findsOneWidget);

    await tester.ensureVisible(retry);
    await tester.tap(retry);
    await tester.pump();
    await tester.pump();

    expect(repository.requestCount, 2);
    expect(find.byKey(ConversationListKey.emptyState), findsOneWidget);
  });

  testWidgets('opens a selected Conversation detail route', (tester) async {
    _setFigmaViewport(tester);
    final bloc = ConversationListBloc(
      _LoadedConversationRepository(),
      _ConversationListCache(),
      'user-1',
    )..add(const ConversationListEvent.started());
    addTearDown(bloc.close);
    final router = GoRouter(
      initialLocation: '/conversations',
      routes: [
        GoRoute(
          path: '/conversations',
          builder: (context, state) => BlocProvider.value(
            value: bloc,
            child: const Scaffold(body: ConversationListScreen()),
          ),
        ),
        GoRoute(
          path: '/conversations/:conversationId',
          builder: (context, state) =>
              Scaffold(body: Text(state.pathParameters['conversationId']!)),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(_harness(router));
    await tester.pump();
    await tester.pump();

    final item = find.byKey(
      ConversationListKey.conversationItem('conversation-1'),
    );
    expect(item, findsOneWidget);
    await tester.ensureVisible(item);
    await tester.tap(item);
    await tester.pumpAndSettle();

    final detailMatch = router.routerDelegate.currentConfiguration.matches.last;
    expect(detailMatch, isA<ImperativeRouteMatch>());
    expect(
      (detailMatch as ImperativeRouteMatch).matches.uri.path,
      '/conversations/conversation-1',
    );
    expect(find.text('conversation-1'), findsOneWidget);
  });
}

void _setFigmaViewport(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Widget _harness(GoRouter router) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp.router(
    theme: AppTheme.dark,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: router,
  ),
);

final class _EmptyConversationRepository
    with ConversationRepositoryTestStubs
    implements IConversationRepository {
  @override
  Future<ConversationPage> getConversations({
    String? after,
    int limit = 20,
  }) async => const ConversationPage(
    conversations: [],
    endCursor: null,
    hasNextPage: false,
  );

  @override
  Future<SendMessageResult> createConversation(CreateConversationInput input) =>
      throw UnimplementedError();
}

final class _RetryableConversationRepository
    with ConversationRepositoryTestStubs
    implements IConversationRepository {
  int requestCount = 0;

  @override
  Future<ConversationPage> getConversations({
    String? after,
    int limit = 20,
  }) async {
    requestCount++;
    if (requestCount == 1) {
      throw ApiException.customError(errorMessage: 'offline');
    }
    return const ConversationPage(
      conversations: [],
      endCursor: null,
      hasNextPage: false,
    );
  }

  @override
  Future<SendMessageResult> createConversation(CreateConversationInput input) =>
      throw UnimplementedError();
}

final class _LoadedConversationRepository
    with ConversationRepositoryTestStubs
    implements IConversationRepository {
  @override
  Future<ConversationPage> getConversations({
    String? after,
    int limit = 20,
  }) async => ConversationPage(
    conversations: [
      ConversationSummary(
        id: 'conversation-1',
        title: 'Morning guidance',
        latestMessagePreview: 'One clear next step.',
        latestGenerationStatus: ConversationGenerationStatus.completed,
        hasUnreadReply: false,
        lastMessageAt: DateTime.utc(2026, 9, 16),
        createdAt: DateTime.utc(2026, 9, 16),
      ),
    ],
    endCursor: null,
    hasNextPage: false,
  );

  @override
  Future<SendMessageResult> createConversation(CreateConversationInput input) =>
      throw UnimplementedError();
}

final class _ConversationListCache implements IConversationCache {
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
