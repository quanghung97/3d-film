import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/synastry/entities/synastry_profile.dart';
import 'package:lifelight/domain/synastry/entities/synastry_stream_event.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn_page.dart';
import 'package:lifelight/domain/synastry/entities/synastry_wallet.dart';
import 'package:lifelight/domain/synastry/i_synastry_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/bloc/synastry_reading_flow_bloc.dart';
import 'package:lifelight/presentation/synastry/cubit/synastry_reading_tab_cubit.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/synastry_reading_screen.dart';
import 'package:lifelight/presentation/synastry/synastry_sealed_envelope_screen.dart';

import 'support/synastry_auth_bloc.dart';

/// The reading shell shares its flow across retained routes. Only the current
/// envelope owns the handoff, even when another envelope remains mounted.
void main() {
  testWidgets('opening a sealed letter reaches the reading exactly once', (
    tester,
  ) async {
    final repository = _Repository();
    final observer = _PushObserver();
    await _pumpFlow(tester, repository, observer);

    // Open the envelope the way its tap does; the artwork overflows the test
    // viewport, so the gesture itself cannot be hit-tested here.
    tester
        .element(find.byKey(SynastryKey.sealedScreen))
        .read<SynastryReadingFlowBloc>()
        .add(const SynastryReadingFlowEvent.openRequested('t1'));
    // Bounded: a loop re-pushes on every frame, so a stable stack after this
    // many frames is the assertion, not a timeout.
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(find.byKey(SynastryKey.readingScreen), findsOneWidget);
    expect(
      observer.readingTransitions,
      1,
      reason: 'the reading is pushed once, not re-pushed on every frame',
    );
    expect(
      repository.openCalls,
      1,
      reason: 'the shared bloc opens the turn once for the whole flow',
    );

    repository.emit(
      const SynastryTextDeltaStreamEvent(
        sequence: 1,
        turnId: 't1',
        content: 'streamed narrative',
      ),
    );
    repository.emit(const SynastryDoneStreamEvent(sequence: 2, turnId: 't1'));
    await tester.pumpAndSettle();
    expect(observer.readingTransitions, 1);
    expect(repository.openCalls, 1);
    expect(tester.takeException(), isNull);
  });

  for (final nextTurnId in ['t2', 't1']) {
    testWidgets(
      'only the current retained envelope hands off $nextTurnId once',
      (tester) async {
        final gate = Completer<SynastryTurn>();
        final repository = _Repository(gate: gate);
        final observer = _PushObserver();
        final handoffs = <String>[];
        final router = await _pumpFlow(
          tester,
          repository,
          observer,
          onOpened: handoffs.add,
        );
        unawaited(router.push(Routes.synastryResultPath(nextTurnId)));
        await tester.pumpAndSettle();
        expect(
          find.byKey(SynastryKey.sealedScreen, skipOffstage: false),
          findsNWidgets(2),
        );
        final flow = tester
            .element(find.byKey(SynastryKey.sealedScreen))
            .read<SynastryReadingFlowBloc>();

        final open = tester
            .widget<GestureDetector>(find.byKey(SynastryKey.sealedEnvelope))
            .onTap!;
        open();
        open();
        await tester.pump();
        expect(repository.openCalls, 1);
        expect(handoffs, isEmpty);

        gate.complete(_openedTurn(nextTurnId));
        await _pumpHandoff(tester);

        expect(observer.readingTransitions, 1);
        expect(handoffs, [
          nextTurnId,
        ], reason: 'the offstage envelope must not consume the shared success');
        expect(find.byKey(SynastryKey.readingScreen), findsOneWidget);
        expect(repository.openCalls, 1);

        // A later successful reopen is valid for the flow, but must not let
        // the retained envelope replace the reading that now covers it.
        flow.add(SynastryReadingFlowEvent.openRequested(nextTurnId));
        await _pumpHandoff(tester);
        expect(handoffs, [nextTurnId]);
        expect(observer.readingTransitions, 1);

        router.pop();
        await tester.pumpAndSettle();
        expect(find.byKey(SynastryKey.readingScreen), findsNothing);
        expect(find.byKey(SynastryKey.sealedScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('an envelope ignores a successful response for another turn', (
    tester,
  ) async {
    final gate = Completer<SynastryTurn>();
    final repository = _Repository(gate: gate);
    final observer = _PushObserver();
    final handoffs = <String>[];
    await _pumpFlow(tester, repository, observer, onOpened: handoffs.add);
    tester
        .widget<GestureDetector>(find.byKey(SynastryKey.sealedEnvelope))
        .onTap!();
    await tester.pump();
    gate.complete(_openedTurn('t2'));
    await _pumpHandoff(tester);

    expect(handoffs, isEmpty);
    expect(observer.readingTransitions, 0);
    expect(find.byKey(SynastryKey.sealedScreen), findsOneWidget);
    expect(repository.openCalls, 1);
  });

  testWidgets('back before opening completes cannot navigate from disposal', (
    tester,
  ) async {
    final gate = Completer<SynastryTurn>();
    final repository = _Repository(gate: gate);
    final observer = _PushObserver();
    final handoffs = <String>[];
    final router = await _pumpFlow(
      tester,
      repository,
      observer,
      onOpened: handoffs.add,
    );
    unawaited(router.push(Routes.synastryResultPath('t2')));
    await tester.pumpAndSettle();
    tester
        .widget<GestureDetector>(find.byKey(SynastryKey.sealedEnvelope))
        .onTap!();
    await tester.pump();
    router.pop();
    await _pumpHandoff(tester);
    gate.complete(_openedTurn('t2'));
    await _pumpHandoff(tester);

    expect(handoffs, isEmpty);
    expect(observer.readingTransitions, 0);
    expect(find.byKey(SynastryKey.sealedScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpHandoff(WidgetTester tester) async {
  // Streaming reading animations need not settle to observe route effects.
  for (var frame = 0; frame < 12; frame++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// Mounts the app's reading `ShellRoute` shape: one [SynastryReadingFlowBloc]
/// above both routes, F-06 replacing itself with the real F-07.
Future<GoRouter> _pumpFlow(
  WidgetTester tester,
  _Repository repository,
  _PushObserver observer, {
  ValueChanged<String>? onOpened,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final router = GoRouter(
    initialLocation: '/synastry/letters/t1',
    routes: [
      GoRoute(
        path: Routes.synastryLetters,
        builder: (_, _) => const Scaffold(body: SizedBox.shrink()),
      ),
      ShellRoute(
        observers: [observer],
        builder: (_, _, child) => MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>(create: (_) => SynastryAuthBloc()),
            BlocProvider<SynastryReadingFlowBloc>(
              create: (_) => SynastryReadingFlowBloc(repository),
            ),
          ],
          child: child,
        ),
        routes: [
          GoRoute(
            path: Routes.synastryResult,
            builder: (context, state) => SynastrySealedEnvelopeScreen(
              turnId: state.pathParameters['turnId']!,
              onOpened: (turn) {
                onOpened?.call(state.pathParameters['turnId']!);
                context.pushReplacement(
                  Routes.synastryReading,
                  extra: SynastryReadingArgs(turn: turn),
                );
              },
            ),
          ),
          GoRoute(
            path: Routes.synastryReading,
            builder: (context, state) => BlocProvider<SynastryReadingTabCubit>(
              create: (_) => SynastryReadingTabCubit(),
              child: SynastryReadingScreen(
                turn: (state.extra! as SynastryReadingArgs).turn,
              ),
            ),
          ),
        ],
      ),
    ],
  );
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    router.dispose();
    await repository.close();
  });

  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (_, _) => MaterialApp.router(
        theme: AppTheme.western,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

/// Observes the shell navigator, where both pushes and replacements happen.
class _PushObserver extends NavigatorObserver {
  int readingTransitions = 0;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route.settings.name == Routes.synastryReading) readingTransitions++;
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (newRoute?.settings.name == Routes.synastryReading) readingTransitions++;
  }
}

SynastryTurn _openedTurn(String id) => SynastryTurn(
  id: id,
  profileId: 'p1',
  relationshipIntent: SynastryRelationshipIntent.love,
  astrologyMode: AstrologyMode.western,
  dashaWindowPreset: SynastryWindowPreset.threeYears,
  status: SynastryTurnStatus.answeredOpened,
  createdAt: DateTime.utc(2026, 9, 23),
  contentAccess: SynastryContentAccess.full,
  resultText: 'the settled reading',
);

final class _Repository implements ISynastryRepository {
  _Repository({this.gate});

  final Completer<SynastryTurn>? gate;
  final _controller = StreamController<SynastryStreamEvent>.broadcast();
  int openCalls = 0;

  Future<void> close() => _controller.close();

  void emit(SynastryStreamEvent event) => _controller.add(event);

  @override
  Future<SynastryTurn> openTurn(String turnId) async {
    openCalls++;
    return gate == null ? _openedTurn(turnId) : gate!.future;
  }

  @override
  Stream<SynastryStreamEvent> streamTurn(String turnId, {int after = 0}) =>
      _controller.stream;

  @override
  Future<List<SynastryProfile>> getProfiles() async => const [];
  @override
  Future<SynastryProfile> createProfile(CreateSynastryProfile input) =>
      throw UnimplementedError();
  @override
  Future<SynastryWallet> getWallet() => throw UnimplementedError();
  @override
  Future<SynastryTurnPage> getTurns({int page = 1, int limit = 20}) =>
      throw UnimplementedError();
  @override
  Future<SynastryTurn> getTurn(String turnId) => throw UnimplementedError();
  @override
  Future<SynastryTurn> submitTurn({
    required String profileId,
    required SynastryRelationshipIntent relationshipIntent,
    AstrologyMode astrologyMode = AstrologyMode.western,
    SynastryWindowPreset windowPreset = SynastryWindowPreset.threeYears,
  }) => throw UnimplementedError();
}
