import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_entity.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_page_entity.dart';
import 'package:lifelight/domain/ask/i_ask_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/ask_conversation_list/ask_conversation_list_screen.dart';
import 'package:lifelight/presentation/ask_letter_list/bloc/ask_letter_list_bloc.dart';
import 'package:lifelight/presentation/ask_conversation_list/keys/ask_conversation_list_key.dart';

void main() {
  testWidgets('shows opened-card shimmer only while the initial list loads', (
    tester,
  ) async {
    _setFigmaViewport(tester);
    final repository = _DeferredAskRepository();
    final bloc = AskLetterListBloc(repository);
    bloc.add(const AskLetterListEvent.started());
    addTearDown(() async {
      repository.complete();
      await tester.pump();
      await bloc.close();
    });
    await tester.pump();

    await tester.pumpWidget(
      _harness(
        BlocProvider.value(
          value: bloc,
          child: const AskConversationListScreen(),
        ),
      ),
    );

    expect(find.byKey(AskConversationListKey.screen), findsOneWidget);
    expect(find.byKey(AskConversationListKey.shimmer), findsOneWidget);
  });

  testWidgets('renders real opened and sealed letters from envelopeOpenedAt', (
    tester,
  ) async {
    _setFigmaViewport(tester);
    final bloc = AskLetterListBloc(_LoadedAskRepository())
      ..add(const AskLetterListEvent.started());
    addTearDown(bloc.close);
    await tester.pump();
    await tester.pump();

    await tester.pumpWidget(
      _harness(
        BlocProvider.value(
          value: bloc,
          child: const AskConversationListScreen(),
        ),
      ),
    );

    expect(
      find.byKey(AskConversationListKey.sealedTurnItem(_sealedTurn.id)),
      findsOneWidget,
    );
    expect(
      find.byKey(AskConversationListKey.openedTurnItem(_openedTurn.id)),
      findsOneWidget,
    );
    expect(
      tester
          .widget<MarkdownPreview>(
            find.byKey(AskConversationListKey.answerPreview(_openedTurn.id)),
          )
          .data,
      'Focus on steady work.',
    );
    final answerPreview = tester.widget<MarkdownPreview>(
      find.byKey(AskConversationListKey.answerPreview(_openedTurn.id)),
    );
    expect(answerPreview.maxLines, 1);
    expect(answerPreview.overflow, TextOverflow.ellipsis);
  });

  testWidgets('keeps the inbox chrome and presents a failure as a toast', (
    tester,
  ) async {
    _setFigmaViewport(tester);
    final bloc = AskLetterListBloc(_FailingAskRepository());
    addTearDown(bloc.close);
    await tester.pumpWidget(
      _harness(
        BlocProvider.value(
          value: bloc,
          child: const AskConversationListScreen(),
        ),
      ),
    );

    bloc.add(const AskLetterListEvent.started());
    await tester.pump();
    await tester.pump();

    expect(find.byKey(AskConversationListKey.screen), findsOneWidget);
    expect(find.byKey(AskConversationListKey.composeButton), findsOneWidget);
    expect(find.byKey(AskConversationListKey.errorMessage), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('groups timestamps after converting them to the local day', (
    tester,
  ) async {
    _setFigmaViewport(tester);
    final now = DateTime.now().toLocal();
    final today = DateTime(now.year, now.month, now.day, 10).toUtc();
    final yesterday = DateTime(now.year, now.month, now.day - 1, 10).toUtc();
    final bloc = AskLetterListBloc(_DatedAskRepository(today, yesterday))
      ..add(const AskLetterListEvent.started());
    addTearDown(bloc.close);
    await tester.pump();
    await tester.pump();

    await tester.pumpWidget(
      _harness(
        BlocProvider.value(
          value: bloc,
          child: const AskConversationListScreen(),
        ),
      ),
    );

    expect(
      find.byKey(AskConversationListKey.dateGroup(today.toLocal())),
      findsOneWidget,
    );
    expect(
      find.byKey(AskConversationListKey.dateGroup(yesterday.toLocal())),
      findsOneWidget,
    );
  });

  testWidgets('loads another page when the inbox is scrolled near its end', (
    tester,
  ) async {
    _setFigmaViewport(tester);
    final repository = _PagedAskRepository();
    final bloc = AskLetterListBloc(repository)
      ..add(const AskLetterListEvent.started());
    addTearDown(bloc.close);
    await tester.pumpWidget(
      _harness(
        BlocProvider.value(
          value: bloc,
          child: const AskConversationListScreen(),
        ),
      ),
    );
    await tester.pump();

    await tester.drag(
      find.byKey(AskConversationListKey.scrollable),
      const Offset(0, -1200),
    );
    await tester.pump();
    await tester.pump();

    expect(repository.requestedPages, [1, 2]);
    expect(
      find.byKey(AskConversationListKey.sealedTurnItem('page-2')),
      findsOneWidget,
    );
  });

  testWidgets('refreshes the inbox after a pull gesture', (tester) async {
    _setFigmaViewport(tester);
    final repository = _PagedAskRepository();
    final bloc = AskLetterListBloc(repository)
      ..add(const AskLetterListEvent.started());
    addTearDown(bloc.close);
    await tester.pumpWidget(
      _harness(
        BlocProvider.value(
          value: bloc,
          child: const AskConversationListScreen(),
        ),
      ),
    );
    await tester.pump();

    await tester.drag(
      find.byKey(AskConversationListKey.scrollable),
      const Offset(0, 300),
    );
    await tester.pumpAndSettle();

    expect(repository.requestedPages, [1, 1]);
  });

  testWidgets('keeps the footer loading indicator visible for a pending page', (
    tester,
  ) async {
    _setFigmaViewport(tester);
    final repository = _DeferredNextPageRepository();
    final bloc = AskLetterListBloc(repository)
      ..add(const AskLetterListEvent.started());
    addTearDown(() {
      repository.completeNextPage();
      return bloc.close();
    });
    await tester.pumpWidget(
      _harness(
        BlocProvider.value(
          value: bloc,
          child: const AskConversationListScreen(),
        ),
      ),
    );
    await tester.pump();

    await tester.drag(
      find.byKey(AskConversationListKey.scrollable),
      const Offset(0, -1200),
    );
    await tester.pump();

    expect(repository.requestedPages, [1, 2]);
    expect(
      find.byKey(AskConversationListKey.loadMoreIndicator),
      findsOneWidget,
    );

    repository.completeNextPage();
    await tester.pump();
    await tester.pump();

    expect(find.byKey(AskConversationListKey.loadMoreIndicator), findsNothing);
  });

  testWidgets(
    'keeps a tapped conversation in the inbox until detail is available',
    (tester) async {
      _setFigmaViewport(tester);
      final router = GoRouter(
        initialLocation: Routes.home,
        routes: [
          GoRoute(
            path: Routes.home,
            builder: (context, state) => BlocProvider<AskLetterListBloc>(
              create: (_) =>
                  AskLetterListBloc(_LoadedAskRepository())
                    ..add(const AskLetterListEvent.started()),
              child: const Scaffold(body: AskConversationListScreen()),
            ),
          ),
          GoRoute(
            path: _legacyAskReadReplyRoute,
            builder: (context, state) => const SizedBox(),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(_routerHarness(router));
      await tester.pump();
      await tester.pump();

      await tester.tap(
        find.byKey(AskConversationListKey.sealedTurnItem(_sealedTurn.id)),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(AskConversationListKey.screen), findsOneWidget);
    },
  );
}

const _legacyAskReadReplyRoute = '/ask-read-reply/:turnId';

Widget _harness(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    navigatorKey: rootNavigatorKey,
    theme: AppTheme.light,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  ),
);

Widget _routerHarness(GoRouter router) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp.router(
    theme: AppTheme.light,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: router,
  ),
);

void _setFigmaViewport(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(() {
    tester.view
      ..physicalSize = const Size(800, 600)
      ..devicePixelRatio = 1;
  });
}

final class _DeferredAskRepository implements IAskRepository {
  final _completer = Completer<AskTurnPageEntity>();

  @override
  Future<AskTurnPageEntity> getTurns({int page = 1, int limit = 20}) =>
      _completer.future;

  void complete() {
    if (!_completer.isCompleted) {
      _completer.complete(
        const AskTurnPageEntity(turns: <AskTurnEntity>[], hasNextPage: false),
      );
    }
  }

  @override
  Future<AskTurnEntity> openTurn(String turnId) => throw UnimplementedError();

  @override
  Future<AskTurnEntity> submitTurn(String question) =>
      throw UnimplementedError();
}

final class _LoadedAskRepository implements IAskRepository {
  @override
  Future<AskTurnPageEntity> getTurns({int page = 1, int limit = 20}) async =>
      AskTurnPageEntity(turns: [_sealedTurn, _openedTurn], hasNextPage: false);

  @override
  Future<AskTurnEntity> openTurn(String turnId) => throw UnimplementedError();

  @override
  Future<AskTurnEntity> submitTurn(String question) =>
      throw UnimplementedError();
}

final class _FailingAskRepository implements IAskRepository {
  @override
  Future<AskTurnPageEntity> getTurns({int page = 1, int limit = 20}) async {
    throw ApiException.customError(errorMessage: 'offline');
  }

  @override
  Future<AskTurnEntity> openTurn(String turnId) => throw UnimplementedError();

  @override
  Future<AskTurnEntity> submitTurn(String question) =>
      throw UnimplementedError();
}

final class _DatedAskRepository implements IAskRepository {
  _DatedAskRepository(this.today, this.yesterday);

  final DateTime today;
  final DateTime yesterday;

  @override
  Future<AskTurnPageEntity> getTurns({int page = 1, int limit = 20}) async =>
      AskTurnPageEntity(
        turns: [
          AskTurnEntity(
            id: 'today',
            sessionId: 'session-1',
            question: 'Today question',
            status: AskTurnStatus.answered,
            mode: AskMode.vedic,
            envelopeOpenedAt: today,
            createdAt: today,
          ),
          AskTurnEntity(
            id: 'yesterday',
            sessionId: 'session-1',
            question: 'Yesterday question',
            status: AskTurnStatus.answered,
            mode: AskMode.vedic,
            envelopeOpenedAt: yesterday,
            createdAt: yesterday,
          ),
        ],
        hasNextPage: false,
      );

  @override
  Future<AskTurnEntity> openTurn(String turnId) => throw UnimplementedError();

  @override
  Future<AskTurnEntity> submitTurn(String question) =>
      throw UnimplementedError();
}

final class _PagedAskRepository implements IAskRepository {
  final requestedPages = <int>[];

  @override
  Future<AskTurnPageEntity> getTurns({int page = 1, int limit = 20}) async {
    requestedPages.add(page);
    if (page == 1) {
      return AskTurnPageEntity(
        turns: List.generate(
          5,
          (index) => AskTurnEntity(
            id: 'page-1-$index',
            sessionId: 'session-1',
            question: 'Question $index',
            status: AskTurnStatus.answered,
            mode: AskMode.vedic,
            createdAt: DateTime.utc(2026, 9, 14, 8 - index),
          ),
        ),
        hasNextPage: true,
      );
    }

    return AskTurnPageEntity(
      turns: [
        AskTurnEntity(
          id: 'page-2',
          sessionId: 'session-1',
          question: 'Question from the next page',
          status: AskTurnStatus.answered,
          mode: AskMode.vedic,
          createdAt: DateTime.utc(2026, 9, 14, 7),
        ),
      ],
      hasNextPage: false,
    );
  }

  @override
  Future<AskTurnEntity> openTurn(String turnId) => throw UnimplementedError();

  @override
  Future<AskTurnEntity> submitTurn(String question) =>
      throw UnimplementedError();
}

final class _DeferredNextPageRepository implements IAskRepository {
  final _nextPage = Completer<AskTurnPageEntity>();
  final requestedPages = <int>[];

  @override
  Future<AskTurnPageEntity> getTurns({int page = 1, int limit = 20}) {
    requestedPages.add(page);
    if (page == 2) return _nextPage.future;

    return Future.value(
      AskTurnPageEntity(
        turns: List.generate(
          5,
          (index) => AskTurnEntity(
            id: 'deferred-page-1-$index',
            sessionId: 'session-1',
            question: 'Question $index',
            status: AskTurnStatus.answered,
            mode: AskMode.vedic,
            createdAt: DateTime.utc(2026, 9, 14, 8 - index),
          ),
        ),
        hasNextPage: true,
      ),
    );
  }

  void completeNextPage() {
    if (_nextPage.isCompleted) return;

    _nextPage.complete(
      AskTurnPageEntity(
        turns: [
          AskTurnEntity(
            id: 'deferred-page-2',
            sessionId: 'session-1',
            question: 'Question from the next page',
            status: AskTurnStatus.answered,
            mode: AskMode.vedic,
            createdAt: DateTime.utc(2026, 9, 13, 8),
          ),
        ],
        hasNextPage: false,
      ),
    );
  }

  @override
  Future<AskTurnEntity> openTurn(String turnId) => throw UnimplementedError();

  @override
  Future<AskTurnEntity> submitTurn(String question) =>
      throw UnimplementedError();
}

final _sealedTurn = AskTurnEntity(
  id: 'turn-sealed',
  sessionId: 'session-1',
  question: 'What should I focus on?',
  status: AskTurnStatus.answered,
  mode: AskMode.vedic,
  createdAt: DateTime.utc(2026, 9, 14, 8),
);

final _openedTurn = AskTurnEntity(
  id: 'turn-opened',
  sessionId: 'session-1',
  question: 'How can I steady my work?',
  answer: 'Focus on steady work.',
  status: AskTurnStatus.answered,
  mode: AskMode.vedic,
  envelopeOpenedAt: DateTime.utc(2026, 9, 14, 9),
  createdAt: DateTime.utc(2026, 9, 14, 8, 30),
);
