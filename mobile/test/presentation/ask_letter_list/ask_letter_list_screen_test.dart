import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_entity.dart';
import 'package:lifelight/domain/ask/i_ask_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/ask_letter_list/ask_letter_list_screen.dart';
import 'package:lifelight/presentation/ask_letter_list/bloc/ask_letter_list_bloc.dart';
import 'package:lifelight/presentation/ask_letter_list/keys/ask_letter_list_key.dart';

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
        BlocProvider.value(value: bloc, child: const AskLetterListScreen()),
      ),
    );

    expect(find.byKey(AskLetterListKey.screen), findsOneWidget);
    expect(find.byKey(AskLetterListKey.shimmer), findsOneWidget);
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
        BlocProvider.value(value: bloc, child: const AskLetterListScreen()),
      ),
    );

    expect(
      find.byKey(AskLetterListKey.sealedTurnItem(_sealedTurn.id)),
      findsOneWidget,
    );
    expect(
      find.byKey(AskLetterListKey.openedTurnItem(_openedTurn.id)),
      findsOneWidget,
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(AskLetterListKey.answerPreview(_openedTurn.id)),
          )
          .data,
      'Focus on steady work.',
    );
  });

  testWidgets('keeps the inbox chrome and presents a failure as a toast', (
    tester,
  ) async {
    _setFigmaViewport(tester);
    final bloc = AskLetterListBloc(_FailingAskRepository());
    addTearDown(bloc.close);
    await tester.pumpWidget(
      _harness(
        BlocProvider.value(value: bloc, child: const AskLetterListScreen()),
      ),
    );

    bloc.add(const AskLetterListEvent.started());
    await tester.pump();
    await tester.pump();

    expect(find.byKey(AskLetterListKey.screen), findsOneWidget);
    expect(find.byKey(AskLetterListKey.composeButton), findsOneWidget);
    expect(find.byKey(AskLetterListKey.errorMessage), findsOneWidget);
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
        BlocProvider.value(value: bloc, child: const AskLetterListScreen()),
      ),
    );

    expect(
      find.byKey(AskLetterListKey.dateGroup(today.toLocal())),
      findsOneWidget,
    );
    expect(
      find.byKey(AskLetterListKey.dateGroup(yesterday.toLocal())),
      findsOneWidget,
    );
  });
}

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
  final _completer = Completer<List<AskTurnEntity>>();

  @override
  Future<List<AskTurnEntity>> getTurns() => _completer.future;

  void complete() {
    if (!_completer.isCompleted) _completer.complete(<AskTurnEntity>[]);
  }

  @override
  Future<AskTurnEntity> submitTurn(String question) =>
      throw UnimplementedError();
}

final class _LoadedAskRepository implements IAskRepository {
  @override
  Future<List<AskTurnEntity>> getTurns() async => [_sealedTurn, _openedTurn];

  @override
  Future<AskTurnEntity> submitTurn(String question) =>
      throw UnimplementedError();
}

final class _FailingAskRepository implements IAskRepository {
  @override
  Future<List<AskTurnEntity>> getTurns() async {
    throw ApiException.customError(errorMessage: 'offline');
  }

  @override
  Future<AskTurnEntity> submitTurn(String question) =>
      throw UnimplementedError();
}

final class _DatedAskRepository implements IAskRepository {
  _DatedAskRepository(this.today, this.yesterday);

  final DateTime today;
  final DateTime yesterday;

  @override
  Future<List<AskTurnEntity>> getTurns() async => [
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
  ];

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
