import 'dart:async';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import '../../support/test_auth_bloc.dart';
import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart' show FontLoader;
import 'package:lifelight/common/widgets/keys/refresh_wrapper_key.dart';
import 'package:lifelight/common/widgets/keys/app_bar_wrapper_key.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/core/theme/app_theme.dart';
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
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/keys/conversation_detail_key.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_ask/conversation_ask_page.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/bloc/conversation_list_bloc.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/conversation_list_screen.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/keys/conversation_list_key.dart';

import '../../support/conversation_repository_test_stubs.dart';
import '../../visual/ui_evidence_capture.dart';

const _captureListEvidence = bool.fromEnvironment(
  'CAPTURE_CONVERSATION_EVIDENCE',
);
const _listCaptureKey = ValueKey<String>('conversationList.evidence');

void main() {
  setUpAll(() async {
    if (!_captureListEvidence) return;
    for (final font in {
      'Lora': 'Lora-Variable.ttf',
      'Cormorant Garamond': 'CormorantGaramond-Variable.ttf',
      'Manjari': 'Manjari-Regular.ttf',
    }.entries) {
      final loader = FontLoader(font.key)
        ..addFont(
          File(
            'assets/fonts/${font.value}',
          ).readAsBytes().then((bytes) => bytes.buffer.asByteData()),
        );
      await loader.load();
    }
  });

  setUpAll(loadUiEvidenceFonts);

  testWidgets(
    'empty History shows the localized empty state, not suggestions',
    (tester) async {
      _setFigmaViewport(tester);
      final bloc = ConversationListBloc(
        _EmptyConversationRepository(),
        _ConversationListCache(),
        'user-1',
      )..add(const ConversationListEvent.started());
      addTearDown(bloc.close);
      final router = _listRouter(bloc);
      addTearDown(router.dispose);
      await tester.pumpWidget(_harness(router));
      await _pumpFrames(tester);
      expect(find.byKey(ConversationListKey.emptyIllustration), findsOneWidget);
      expect(find.byKey(ConversationListKey.startAskingButton), findsNothing);
      expect(
        tester.widget<Text>(find.byKey(ConversationListKey.emptyTitle)).data,
        'Your mailbox is quiet.',
      );
      expect(
        tester
            .widget<Text>(find.byKey(ConversationListKey.emptyDescription))
            .data,
        'Send your first question to receive a response from The Priest.',
      );
      expect(find.byKey(ConversationComposeKey.topics), findsNothing);
      expect(
        find.byKey(ConversationComposeKey.suggestion('general.weeklyTheme')),
        findsNothing,
      );
      if (const bool.fromEnvironment('CAPTURE_UI_EVIDENCE')) {
        final context = tester.element(find.byKey(ConversationListKey.screen));
        await tester.runAsync(
          () => precacheImage(
            Assets.images.conversationBackground.provider(),
            context,
          ),
        );
        await tester.pump();
        await tester.runAsync(
          () => captureUiEvidence(
            tester,
            _listCaptureKey,
            screen: 'history',
            state: 'after-empty-without-action',
            locale: 'en',
            theme: 'vedic',
          ),
        );
      }
    },
  );

  testWidgets(
    'empty History remains usable across resize and large Vietnamese text',
    (tester) async {
      _setFigmaViewport(tester);
      final bloc = ConversationListBloc(
        _EmptyConversationRepository(),
        _ConversationListCache(),
        'user-1',
      )..add(const ConversationListEvent.started());
      addTearDown(bloc.close);
      final router = _listRouter(bloc);
      addTearDown(router.dispose);
      await tester.pumpWidget(
        _harness(router, locale: const Locale('vi'), textScale: 1.6),
      );
      await _pumpFrames(tester);

      for (final size in const [
        Size(320, 568),
        Size(844, 390),
        Size(1024, 768),
        Size(390, 844),
      ]) {
        tester.view.physicalSize = size;
        await tester.pumpAndSettle();
        final description = find.byKey(ConversationListKey.emptyDescription);
        await tester.ensureVisible(description);
        expect(description.hitTestable(), findsOneWidget);
        expect(find.byKey(ConversationListKey.startAskingButton), findsNothing);
        expect(
          tester.widget<Text>(find.byKey(ConversationListKey.emptyTitle)).data,
          'Hộp thư của bạn đang yên ắng.',
        );
        expect(find.byKey(ConversationComposeKey.topics), findsNothing);
        expect(tester.takeException(), isNull);
        if (size == const Size(320, 568)) {
          await tester.runAsync(
            () => captureUiEvidence(
              tester,
              _listCaptureKey,
              screen: 'history',
              state: 'after-empty-without-action-large-text',
              locale: 'vi',
              theme: 'vedic',
            ),
          );
        }
      }
    },
  );

  testWidgets('history header shows back and no compose action', (
    tester,
  ) async {
    _setFigmaViewport(tester);
    final bloc = ConversationListBloc(
      _EmptyConversationRepository(),
      _ConversationListCache(),
      'user-1',
    )..add(const ConversationListEvent.started());
    addTearDown(bloc.close);
    final router = _listRouter(bloc);
    addTearDown(router.dispose);
    await tester.pumpWidget(_harness(router));
    await _pumpFrames(tester);

    expect(find.byKey(ConversationListKey.backButton), findsOneWidget);
    expect(find.byKey(ConversationListKey.composeButton), findsNothing);
    expect(find.byKey(AppBarWrapperKey.title), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(AppBarWrapperKey.title)).data,
      'History',
    );
  });

  for (final startsWithError in [false, true]) {
    testWidgets(
      'pull refresh reloads the ${startsWithError ? 'failed' : 'empty'} conversation list',
      (tester) async {
        _setFigmaViewport(tester);
        final repository = _RefreshConversationRepository(
          startsWithError: startsWithError,
        );
        final bloc = ConversationListBloc(
          repository,
          _ConversationListCache(),
          'user-1',
        )..add(const ConversationListEvent.started());
        addTearDown(bloc.close);
        final router = _listRouter(bloc);
        addTearDown(router.dispose);
        await tester.pumpWidget(_harness(router));
        await _pumpFrames(tester);
        expect(
          find.byKey(
            startsWithError
                ? ConversationListKey.errorState
                : ConversationListKey.emptyState,
          ),
          findsOneWidget,
        );
        expect(find.byKey(ConversationListKey.scrollable), findsOneWidget);
        await tester.drag(
          find.byKey(ConversationListKey.scrollable),
          const Offset(0, 400),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));
        await _pumpFrames(tester);
        expect(repository.requestCount, 2);
        expect(find.byKey(RefreshWrapperKey.indicator), findsOneWidget);
        await tester.runAsync(
          () => _captureList(
            tester,
            startsWithError ? 'error-refreshing' : 'empty-refreshing',
          ),
        );
        repository.pending.complete(
          const ConversationPage(
            conversations: [],
            endCursor: null,
            hasNextPage: false,
          ),
        );
        await _pumpFrames(tester);
        await tester.pump(const Duration(seconds: 1));
        expect(find.byKey(RefreshWrapperKey.indicator), findsNothing);
        expect(find.byKey(ConversationListKey.emptyState), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'populated list refresh indicator waits for the network after cached rows emit',
    (tester) async {
      _setFigmaViewport(tester);
      final repository = _RefreshConversationRepository(populated: true);
      final cache = _ConversationListCache();
      final bloc = ConversationListBloc(repository, cache, 'user-1')
        ..add(const ConversationListEvent.started());
      addTearDown(bloc.close);
      final router = _listRouter(bloc);
      addTearDown(router.dispose);
      await tester.pumpWidget(_harness(router));
      await _pumpFrames(tester);
      final summary = bloc.state.conversations.single;
      cache.cachedEntries = [
        ConversationCacheEntry(
          conversationId: summary.id,
          updatedAt: summary.lastMessageAt,
          summary: summary,
        ),
      ];
      await tester.drag(
        find.byKey(ConversationListKey.scrollable),
        const Offset(0, 400),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      await _pumpFrames(tester);
      expect(repository.requestCount, 2);
      expect(find.byKey(RefreshWrapperKey.indicator), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(RefreshWrapperKey.indicator), findsOneWidget);
      expect(
        find.byKey(ConversationListKey.openedItem(summary.id)),
        findsOneWidget,
      );
      await tester.runAsync(() => _captureList(tester, 'loaded-refreshing'));
      repository.pending.complete(
        ConversationPage(
          conversations: [summary],
          endCursor: null,
          hasNextPage: false,
        ),
      );
      await _pumpFrames(tester);
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(RefreshWrapperKey.indicator), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'empty History has no action and Back returns to Ask without creating chat',
    (tester) async {
      _setFigmaViewport(tester);
      final repository = _EmptyConversationRepository();
      final bloc = ConversationListBloc(
        repository,
        _ConversationListCache(),
        'user-1',
      )..add(const ConversationListEvent.started());
      addTearDown(bloc.close);
      final router = GoRouter(
        initialLocation: Routes.conversationList,
        routes: [
          GoRoute(
            path: Routes.conversationList,
            builder: (_, _) => Scaffold(
              body: ConversationAskPage(
                hasUnreadReply: false,
                canAsk: true,
                permissionGate: const SizedBox.shrink(),
                onQuestionSubmitted: (_) => false,
                onHistory: () {},
                onSuggestions: () {},
              ),
            ),
          ),
          GoRoute(
            path: Routes.conversationHistory,
            builder: (_, _) => BlocProvider.value(
              value: bloc,
              child: const ConversationListScreen(),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(_harness(router));
      await tester.pumpAndSettle();
      final history = router.push<void>(Routes.conversationHistory);
      await tester.pumpAndSettle();

      expect(find.byKey(ConversationListKey.startAskingButton), findsNothing);
      await tester.tap(find.byKey(ConversationListKey.backButton));
      await tester.pumpAndSettle();
      await history;

      expect(router.state.uri.path, Routes.conversationList);
      expect(
        find.byKey(ConversationComposeKey.askQuestionField),
        findsOneWidget,
      );
      expect(find.byKey(ConversationDetailKey.screen), findsNothing);
      expect(router.canPop(), isFalse);
    },
  );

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

  testWidgets('shows a conversation created from Ask when History reopens', (
    tester,
  ) async {
    _setFigmaViewport(tester);
    final cache = _ConversationListCache();
    final bloc = ConversationListBloc(
      _EmptyConversationRepository(),
      cache,
      'user-1',
    )..add(const ConversationListEvent.started());
    addTearDown(bloc.close);
    final router = _listRouter(bloc);
    addTearDown(router.dispose);
    await tester.pumpWidget(_harness(router));
    await _pumpFrames(tester);

    // Ask/chat persists this accepted seed before History is reopened.
    cache.cachedEntries = [
      ConversationCacheEntry(
        conversationId: 'conversation-new',
        updatedAt: DateTime.utc(2026, 9, 16, 10),
        acceptedSeed: _acceptedSeed,
      ),
    ];
    bloc.add(const ConversationListEvent.refreshed());
    await _pumpFrames(tester);

    expect(
      find.byKey(ConversationListKey.openedItem('conversation-new')),
      findsOneWidget,
    );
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

    final item = find.byKey(ConversationListKey.openedItem('conversation-1'));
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
    expect(router.state.uri.path, '/conversations/conversation-1');
  });
}

GoRouter _listRouter(ConversationListBloc bloc) => GoRouter(
  initialLocation: '/conversations',
  routes: [
    GoRoute(
      path: '/conversations',
      builder: (context, state) => BlocProvider.value(
        value: bloc,
        child: Scaffold(
          body: RepaintBoundary(
            key: _listCaptureKey,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Positioned.fill(
                  child: Assets.images.transitOrbit.backgroundMoon.image(
                    fit: BoxFit.fitHeight,
                  ),
                ),
                const ConversationListScreen(),
              ],
            ),
          ),
        ),
      ),
    ),
  ],
);

Future<void> _pumpFrames(WidgetTester tester) async {
  for (var frame = 0; frame < 8; frame++) {
    await tester.pump();
  }
}

Future<void> _captureList(WidgetTester tester, String state) async {
  if (!_captureListEvidence) return;
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_listCaptureKey),
  );
  final image = boundary.toImageSync();
  final bytes = await image.toByteData(format: ImageByteFormat.png);
  image.dispose();
  final timestamp = DateTime.now()
      .toIso8601String()
      .replaceAll(RegExp(r'[-:.]'), '')
      .substring(0, 15);
  final file = File(
    '../.ui-workspace/conversation-list-refresh/app_screenshots/'
    'conversation-list--$state--390x844--en--vedic--$timestamp.png',
  )..parent.createSync(recursive: true);
  file.writeAsBytesSync(bytes!.buffer.asUint8List());
}

final class _RefreshConversationRepository
    with ConversationRepositoryTestStubs
    implements IConversationRepository {
  _RefreshConversationRepository({
    this.startsWithError = false,
    this.populated = false,
  });
  final bool startsWithError;
  final bool populated;
  int requestCount = 0;
  final pending = Completer<ConversationPage>();
  @override
  Future<ConversationPage> getConversations({
    String? after,
    int limit = 20,
  }) async {
    requestCount++;
    if (requestCount > 1) return pending.future;
    if (startsWithError) throw const AppFailure(AppFailureReason.network);
    if (populated) return _LoadedConversationRepository().getConversations();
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

void _setFigmaViewport(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Widget _harness(
  GoRouter router, {
  Locale locale = const Locale('en'),
  double textScale = 1,
}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  minTextAdapt: true,
  autoRebuild: false,
  builder: (context, _) => MaterialApp.router(
    theme: AppTheme.vedic,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: router,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(textScale)),
      child: BlocProvider<AuthBloc>(
        create: (_) => TestAuthBloc.withQuota(remaining: 3, limit: 3),
        child: child,
      ),
    ),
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
      throw const AppFailure(AppFailureReason.network);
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

const _acceptedSeed = ConversationAcceptedSeed(
  conversationId: 'conversation-new',
  userMessageId: 'message-user-1',
  assistantMessageId: 'message-assistant-1',
  clientMessageId: 'client-message-1',
  userMessage: 'Please guide me today.',
  generationStatus: ConversationGenerationStatus.queued,
  latestEventSequence: 1,
);

final class _ConversationListCache implements IConversationCache {
  List<ConversationCacheEntry> cachedEntries = const [];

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
  }) async => cachedEntries;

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
