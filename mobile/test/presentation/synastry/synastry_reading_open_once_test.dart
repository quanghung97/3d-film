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

/// F-06 → F-07 runs on one shared [SynastryReadingFlowBloc], so the open that
/// drives the handoff must settle once. F-07 re-requesting the open on mount
/// re-emits the success the envelope is still listening for, and the envelope
/// replaces the route again — an endless open/replace loop the reader sees as
/// the reading being pushed over and over.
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
      observer.readingPushes,
      1,
      reason: 'the reading is pushed once, not re-pushed on every frame',
    );
    expect(
      repository.openCalls,
      1,
      reason: 'the shared bloc opens the turn once for the whole flow',
    );

    await repository.close();
  });
}

/// Mounts the app's reading `ShellRoute` shape: one [SynastryReadingFlowBloc]
/// above both routes, F-06 replacing itself with the real F-07.
Future<void> _pumpFlow(
  WidgetTester tester,
  _Repository repository,
  _PushObserver observer,
) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final router = GoRouter(
    initialLocation: '/synastry/letters/t1',
    observers: [observer],
    routes: [
      GoRoute(
        path: Routes.synastryLetters,
        builder: (_, _) => const Scaffold(body: SizedBox.shrink()),
      ),
      ShellRoute(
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
              onOpened: (turn) => context.pushReplacement(
                Routes.synastryReading,
                extra: SynastryReadingArgs(turn: turn),
              ),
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
  addTearDown(router.dispose);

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
}

/// Counts pushes of the reading route, which is what a loop multiplies.
class _PushObserver extends NavigatorObserver {
  int readingPushes = 0;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route.settings.name == Routes.synastryReading) readingPushes++;
  }
}

final class _Repository implements ISynastryRepository {
  final _controller = StreamController<SynastryStreamEvent>.broadcast();
  int openCalls = 0;

  Future<void> close() => _controller.close();

  @override
  Future<SynastryTurn> openTurn(String turnId) async {
    openCalls++;
    return SynastryTurn(
      id: 't1',
      profileId: 'p1',
      relationshipIntent: SynastryRelationshipIntent.love,
      astrologyMode: AstrologyMode.western,
      dashaWindowPreset: SynastryWindowPreset.threeYears,
      status: SynastryTurnStatus.answeredOpened,
      createdAt: DateTime.utc(2026, 9, 23),
      contentAccess: SynastryContentAccess.full,
      resultText: 'the settled reading',
    );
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
