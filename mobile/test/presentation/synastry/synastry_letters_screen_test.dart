import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/synastry/entities/synastry_profile.dart';
import 'package:lifelight/domain/synastry/entities/synastry_stream_event.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn_page.dart';
import 'package:lifelight/domain/synastry/entities/synastry_wallet.dart';
import 'package:lifelight/domain/synastry/i_synastry_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/bloc/synastry_letters_bloc.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/synastry_letters_screen.dart';

/// S-10-02 slice 1: the letters inbox lists only turns with a result and
/// never renders reading content, regardless of what the backend supplies.
void main() {
  testWidgets('lists only turns that have a result; pending never appears', (
    tester,
  ) async {
    await _mount(
      tester,
      _Repository(
        pages: [
          _page([
            _turn('sealed', SynastryTurnStatus.answeredSealed),
            _turn('pending', SynastryTurnStatus.pending),
            _turn('opened', SynastryTurnStatus.answeredOpened),
            _turn('locked', SynastryTurnStatus.answeredLocked),
          ]),
        ],
      ),
    );

    expect(find.byKey(SynastryKey.letter('sealed')), findsOneWidget);
    expect(find.byKey(SynastryKey.letter('opened')), findsOneWidget);
    expect(find.byKey(SynastryKey.letter('locked')), findsOneWidget);
    expect(find.byKey(SynastryKey.letter('pending')), findsNothing);
  });

  testWidgets(
    'a sealed row renders no reading content even when the repository '
    'supplies resultText',
    (tester) async {
      await _mount(
        tester,
        _Repository(
          pages: [
            _page([
              _turn(
                'sealed',
                SynastryTurnStatus.answeredSealed,
                resultText: 'SECRET REVEAL: 87% compatible',
              ),
            ]),
          ],
        ),
      );

      expect(find.byKey(SynastryKey.letter('sealed')), findsOneWidget);
      expect(
        find.text('SECRET REVEAL: 87% compatible'),
        findsNothing,
        reason: 'the row never renders resultText, sealed or otherwise',
      );
      final state = tester
          .widget<Text>(find.byKey(SynastryKey.letterState('sealed')))
          .data;
      expect(state, isNot(contains('SECRET')));
    },
  );

  testWidgets('renders the loading state before the first page resolves', (
    tester,
  ) async {
    final gate = Completer<SynastryTurnPage>();
    await _mount(
      tester,
      _Repository(pages: const [], gate: gate),
      settle: false,
    );

    expect(find.byKey(SynastryKey.lettersLoading), findsOneWidget);

    gate.complete(const SynastryTurnPage(turns: [], hasNextPage: false));
    await tester.pumpAndSettle();
  });

  testWidgets('renders the empty state when there are no letters', (
    tester,
  ) async {
    await _mount(tester, _Repository(pages: [_page(const [])]));

    expect(find.byKey(SynastryKey.lettersEmpty), findsOneWidget);
  });

  testWidgets('renders error and retry state, and retry reloads the list', (
    tester,
  ) async {
    final repository = _Repository.error();
    await _mount(tester, repository);

    expect(find.byKey(SynastryKey.lettersError), findsOneWidget);
    expect(find.byKey(SynastryKey.lettersRetryButton), findsOneWidget);

    repository.stopFailing([
      _page([_turn('sealed', SynastryTurnStatus.answeredSealed)]),
    ]);
    await tester.tap(find.byKey(SynastryKey.lettersRetryButton));
    await tester.pumpAndSettle();

    expect(find.byKey(SynastryKey.lettersError), findsNothing);
    expect(find.byKey(SynastryKey.letter('sealed')), findsOneWidget);
  });

  testWidgets('a second page loads and appends without duplicating rows', (
    tester,
  ) async {
    final repository = _Repository(
      pages: [
        _page([
          _turn('t1', SynastryTurnStatus.answeredSealed),
        ], hasNextPage: true),
        _page([
          _turn('t1', SynastryTurnStatus.answeredSealed),
          _turn('t2', SynastryTurnStatus.answeredOpened),
        ]),
      ],
    );
    final bloc = await _mount(tester, repository);

    bloc.add(const SynastryLettersEvent.loadMoreRequested());
    await tester.pumpAndSettle();

    expect(find.byKey(SynastryKey.letter('t1')), findsOneWidget);
    expect(find.byKey(SynastryKey.letter('t2')), findsOneWidget);
    expect(repository.requestedPages, [1, 2]);
  });

  testWidgets(
    'a focused turnId on page 2 is found, scrolled into view, highlighted, '
    'and stays sealed',
    (tester) async {
      final repository = _Repository(
        pages: [
          _page([
            for (var i = 0; i < 30; i++)
              _turn('page1-$i', SynastryTurnStatus.answeredOpened),
          ], hasNextPage: true),
          _page([_turn('focused', SynastryTurnStatus.answeredSealed)]),
        ],
      );
      await _mount(tester, repository, turnId: 'focused');

      expect(find.byKey(SynastryKey.letter('focused')), findsOneWidget);
      final rect = tester.getRect(find.byKey(SynastryKey.letter('focused')));
      final screenHeight =
          tester.view.physicalSize.height / tester.view.devicePixelRatio;
      expect(
        rect.top,
        inInclusiveRange(0, screenHeight),
        reason: 'the focused row must have been scrolled into view',
      );

      final container = tester.widget<Container>(
        find.byKey(SynastryKey.letter('focused')),
      );
      final decoration = container.decoration! as BoxDecoration;
      expect(
        decoration.border,
        isNotNull,
        reason: 'the focused row must be visually highlighted',
      );

      final stateLabel = tester
          .widget<Text>(find.byKey(SynastryKey.letterState('focused')))
          .data;
      expect(stateLabel, isNot(contains('Opened')));
    },
  );

  testWidgets(
    'a focused turn in a far-off date group is still built and highlighted',
    (tester) async {
      // One letter per day puts the focused turn in its own group, far
      // outside the viewport, so the lazy builder has not reached it when
      // the focus effect first runs.
      //
      // This asserts the row is built and marked, not its exact offset:
      // `ScrollToItemController` defers the scroll off the frame pipeline
      // (see its own tests for the positioning contract), and driving that
      // to completion here trips a framework semantics assertion unrelated
      // to this screen.
      await _mount(
        tester,
        _Repository(
          pages: [
            _page([
              for (var i = 0; i < 40; i++)
                _turn(
                  'day-$i',
                  SynastryTurnStatus.answeredOpened,
                  createdAt: DateTime.utc(
                    2026,
                    9,
                    20,
                  ).subtract(Duration(days: i)),
                ),
              _turn(
                'focused',
                SynastryTurnStatus.answeredSealed,
                createdAt: DateTime.utc(
                  2026,
                  9,
                  20,
                ).subtract(const Duration(days: 41)),
              ),
            ]),
          ],
        ),
        turnId: 'focused',
      );

      expect(
        find.byKey(SynastryKey.letter('focused')),
        findsOneWidget,
        reason: 'the focused row must be built even from a far-off group',
      );
      final container = tester.widget<Container>(
        find.byKey(SynastryKey.letter('focused')),
      );
      expect((container.decoration! as BoxDecoration).border, isNotNull);
    },
  );

  testWidgets('rows far below the fold are not built until scrolled to', (
    tester,
  ) async {
    // One letter per day so each becomes its own group, well past the
    // 844pt viewport. A lazy list must leave the far ones unbuilt.
    await _mount(
      tester,
      _Repository(
        pages: [
          _page([
            for (var i = 0; i < 40; i++)
              _turn(
                'day-$i',
                SynastryTurnStatus.answeredOpened,
                createdAt: DateTime.utc(
                  2026,
                  9,
                  20,
                ).subtract(Duration(days: i)),
              ),
          ]),
        ],
      ),
    );

    expect(find.byKey(SynastryKey.letter('day-0')), findsOneWidget);
    expect(
      find.byKey(SynastryKey.letter('day-39')),
      findsNothing,
      reason: 'a lazy list must not build rows far outside the viewport',
    );

    await tester.dragUntilVisible(
      find.byKey(SynastryKey.letter('day-39')),
      find.byKey(SynastryKey.lettersList),
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(SynastryKey.letter('day-39')),
      findsOneWidget,
      reason: 'scrolling to it must build it',
    );
  });

  testWidgets('an unknown turnId leaves the list usable with nothing focused', (
    tester,
  ) async {
    await _mount(
      tester,
      _Repository(
        pages: [
          _page([_turn('t1', SynastryTurnStatus.answeredSealed)]),
        ],
      ),
      turnId: 'not-a-real-turn',
    );

    expect(find.byKey(SynastryKey.lettersList), findsOneWidget);
    expect(find.byKey(SynastryKey.letter('t1')), findsOneWidget);
    final container = tester.widget<Container>(
      find.byKey(SynastryKey.letter('t1')),
    );
    final decoration = container.decoration! as BoxDecoration;
    expect(decoration.border, isNull);
  });
}

Future<SynastryLettersBloc> _mount(
  WidgetTester tester,
  _Repository repository, {
  String? turnId,
  bool settle = true,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final bloc = SynastryLettersBloc(repository);
  addTearDown(bloc.close);

  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (_, _) => MaterialApp(
        theme: AppTheme.western,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider.value(
          value: bloc,
          child: const SynastryLettersScreen(),
        ),
      ),
    ),
  );
  bloc.add(SynastryLettersEvent.started(turnId: turnId));
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
  return bloc;
}

SynastryTurnPage _page(List<SynastryTurn> turns, {bool hasNextPage = false}) =>
    SynastryTurnPage(turns: turns, hasNextPage: hasNextPage);

SynastryTurn _turn(
  String id,
  SynastryTurnStatus status, {
  String? resultText,
  DateTime? createdAt,
}) => SynastryTurn(
  id: id,
  profileId: 'p1',
  relationshipIntent: SynastryRelationshipIntent.love,
  astrologyMode: AstrologyMode.western,
  dashaWindowPreset: SynastryWindowPreset.threeYears,
  status: status,
  createdAt: createdAt ?? DateTime.utc(2026, 9, 20),
  resultText: resultText,
);

final class _Repository implements ISynastryRepository {
  _Repository({required this.pages, this.gate}) : _error = null;
  _Repository.error()
    : pages = const [],
      gate = null,
      _error = const AppFailure(AppFailureReason.network);

  List<SynastryTurnPage> pages;
  final Completer<SynastryTurnPage>? gate;
  AppFailure? _error;
  final requestedPages = <int>[];

  void stopFailing(List<SynastryTurnPage> newPages) {
    _error = null;
    pages = newPages;
  }

  @override
  Future<List<SynastryProfile>> getProfiles() async => const [];

  @override
  Future<SynastryProfile> createProfile(CreateSynastryProfile input) =>
      throw UnimplementedError();

  @override
  Future<SynastryWallet> getWallet() => throw UnimplementedError();

  @override
  Future<SynastryTurnPage> getTurns({int page = 1, int limit = 20}) async {
    if (_error case final error?) throw error;
    requestedPages.add(page);
    final gateFuture = gate;
    if (gateFuture != null && page == 1) return gateFuture.future;
    return pages[page - 1];
  }

  @override
  Future<SynastryTurn> submitTurn({
    required String profileId,
    required SynastryRelationshipIntent relationshipIntent,
    AstrologyMode astrologyMode = AstrologyMode.western,
    SynastryWindowPreset windowPreset = SynastryWindowPreset.threeYears,
  }) => throw UnimplementedError();

  @override
  Stream<SynastryStreamEvent> streamTurn(String turnId, {int after = 0}) =>
      throw UnimplementedError();

  @override
  Future<SynastryTurn> getTurn(String turnId) => throw UnimplementedError();

  @override
  Future<SynastryTurn> openTurn(String turnId) => throw UnimplementedError();
}
