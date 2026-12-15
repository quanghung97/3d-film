import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/router/app_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/common/widgets/keys/app_toast_key.dart';
import 'package:astara/core/analytics/noop_analytics_service.dart';
import 'package:astara/core/bloc/app_bloc_status.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/rectification/entities/rectification_recommendation.dart';
import 'package:astara/domain/rectification/entities/rectification_session.dart';
import 'package:astara/domain/rectification/entities/rectification_turn_event.dart';
import 'package:astara/domain/rectification/entities/time_window.dart';
import 'package:astara/domain/rectification/i_rectification_repository.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/shared/utils/app_utils.dart';
import '../../../support/test_auth_bloc.dart';
import 'package:astara/presentation/rectification/bloc/rectification_swap_bloc/rectification_swap_bloc.dart';
import 'package:astara/presentation/rectification/keys/rectification_key.dart';
import 'package:astara/presentation/rectification/swap/rectification_swap_screen.dart';

import '../../../support/fake_rectification_repository.dart';

void main() {
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.devicePixelRatio = 1;
    view.physicalSize = const Size(390, 844);
    addTearDown(() {
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
    });
  });

  /// Runs the fake repository's fixed four-answer script to a terminal
  /// result, then applies `proposal-1` so the recommendation endpoint has an
  /// Applied session to return.
  Future<String> startAppliedSession(
    FakeRectificationRepository repository,
  ) async {
    String? sessionId;
    await for (final event in repository.startSession(
      estimatedWindow: const TimeWindow(start: '10:00', end: '14:00'),
    )) {
      if (event is RectificationSessionStartedTurnEvent) {
        sessionId = event.sessionId;
      }
    }
    for (final answer in ['a', 'b', 'c', 'd']) {
      await for (final _ in repository.sendAnswer(
        sessionId: sessionId!,
        message: answer,
      )) {}
    }
    final session = await repository.apply(
      sessionId: sessionId!,
      proposedTimeId: 'proposal-1',
    );
    return session.id;
  }

  testWidgets('renders one row per proposal, the applied one selected, and the '
      'localized time remaining', (tester) async {
    final repository = FakeRectificationRepository();
    // Anchor the fake repository's `apply()` to a captured real-time
    // snapshot (rather than `DateTime.now()` re-evaluated per call), so
    // `freeSwapDaysRemaining` — computed by the screen from a fresh
    // `DateTime.now()` at build time — lands in the same day bucket.
    final anchor = DateTime.now();
    repository.clock = () => anchor;
    await startAppliedSession(repository);
    final bloc = RectificationSwapBloc(
      repository,
      const NoopAnalyticsService(),
    );
    await tester.pumpWidget(_harness(bloc: bloc));
    bloc.add(const RectificationSwapEvent.started());
    await tester.pumpAndSettle();

    for (final id in ['proposal-1', 'proposal-2', 'proposal-3']) {
      expect(find.byKey(RectificationKey.swapTimeOption(id)), findsOneWidget);
    }
    final expectedDays = bloc.state.recommendation!.freeSwapRemaining(
      DateTime.now(),
    )!;
    expect(
      tester.widget<Text>(find.byKey(RectificationKey.swapCountdown)).data,
      AppUtils.formatFreeSwapRemaining(
        expectedDays,
        AppLocalizations.of(
          tester.element(find.byKey(RectificationKey.swapCountdown)),
        )!,
      ),
    );

    bloc.close();
  });

  testWidgets('Apply new option uses the same screen inset as the intro CTA', (
    tester,
  ) async {
    final repository = FakeRectificationRepository();
    await startAppliedSession(repository);
    final bloc = RectificationSwapBloc(
      repository,
      const NoopAnalyticsService(),
    );
    addTearDown(bloc.close);
    await tester.pumpWidget(_harness(bloc: bloc));
    bloc.add(const RectificationSwapEvent.started());
    await tester.pumpAndSettle();

    for (final width in [320.0, 390.0, 430.0]) {
      tester.view.physicalSize = Size(width, 844);
      await tester.pumpAndSettle();
      final button = tester.getRect(
        find.byKey(RectificationKey.swapApplyNewOptionButton),
      );
      expect(button.left, closeTo(32.r, 0.01));
      expect(button.width, closeTo(width - 64.r, 0.01));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('tapping a row changes the local selection', (tester) async {
    final repository = FakeRectificationRepository();
    await startAppliedSession(repository);
    final bloc = RectificationSwapBloc(
      repository,
      const NoopAnalyticsService(),
    );
    await tester.pumpWidget(_harness(bloc: bloc));
    bloc.add(const RectificationSwapEvent.started());
    await tester.pumpAndSettle();

    expect(bloc.state.selectedTimeId, 'proposal-1');

    await tester.tap(find.byKey(RectificationKey.swapTimeOption('proposal-2')));
    await tester.pumpAndSettle();

    expect(bloc.state.selectedTimeId, 'proposal-2');
    // No network call yet — only applyRequested commits it.
    expect(bloc.state.applyStatus, AppBlocStatus.initial);

    bloc.close();
  });

  testWidgets(
    'applying a newly selected option inside the free-swap window succeeds '
    '(REQ-RECT-003)',
    (tester) async {
      final repository = FakeRectificationRepository();
      await startAppliedSession(repository);
      final bloc = RectificationSwapBloc(
        repository,
        const NoopAnalyticsService(),
      );
      await tester.pumpWidget(_harness(bloc: bloc));
      bloc.add(const RectificationSwapEvent.started());
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(RectificationKey.swapTimeOption('proposal-2')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(RectificationKey.swapApplyNewOptionButton));
      await tester.pumpAndSettle();

      expect(bloc.state.applyStatus, AppBlocStatus.success);
      expect(bloc.state.selectedTimeId, 'proposal-2');
      await tester.pump();
      expect(find.byKey(AppToastKey.message), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));

      bloc.close();
    },
  );

  testWidgets('does not render swap options outside the free-swap window', (
    tester,
  ) async {
    final repository = FakeRectificationRepository();
    await startAppliedSession(repository);
    repository.clock = () => DateTime(2100);
    final bloc = RectificationSwapBloc(
      repository,
      const NoopAnalyticsService(),
    );
    await tester.pumpWidget(_harness(bloc: bloc));
    bloc.add(const RectificationSwapEvent.started());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(bloc.state.status, AppBlocStatus.failure);
    expect(
      find.byKey(RectificationKey.swapTimeOption('proposal-2')),
      findsNothing,
    );
    expect(find.byKey(AppToastKey.card), findsNothing);

    bloc.close();
  });

  testWidgets('rapid double apply applies once', (tester) async {
    final repository = FakeRectificationRepository();
    await startAppliedSession(repository);
    final gate = Completer<void>();
    final gatedRepository = _GatedSwapRepository(repository, gate.future);
    final bloc = RectificationSwapBloc(
      gatedRepository,
      const NoopAnalyticsService(),
    );
    await tester.pumpWidget(_harness(bloc: bloc));
    bloc.add(const RectificationSwapEvent.started());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(RectificationKey.swapTimeOption('proposal-2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(RectificationKey.swapApplyNewOptionButton));
    await tester.tap(find.byKey(RectificationKey.swapApplyNewOptionButton));
    await tester.pump();

    expect(gatedRepository.swapCallCount, 1);

    gate.complete();
    await tester.pumpAndSettle();

    expect(bloc.state.applyStatus, AppBlocStatus.success);
    expect(gatedRepository.swapCallCount, 1);
    await tester.pump(const Duration(seconds: 4));

    bloc.close();
  });

  testWidgets('Rectify lại navigates to a new session (intro screen)', (
    tester,
  ) async {
    final repository = FakeRectificationRepository();
    await startAppliedSession(repository);
    final bloc = RectificationSwapBloc(
      repository,
      const NoopAnalyticsService(),
    );
    await tester.pumpWidget(_routerHarness(bloc: bloc));
    bloc.add(const RectificationSwapEvent.started());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(RectificationKey.swapRectifyAgainLink));
    await tester.pumpAndSettle();

    expect(find.text('intro'), findsOneWidget);
  });
}

Widget _harness({required RectificationSwapBloc bloc}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    navigatorKey: rootNavigatorKey,
    theme: AppTheme.western,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(create: (_) => TestAuthBloc()),
        BlocProvider.value(value: bloc),
      ],
      child: const RectificationSwapScreen(),
    ),
  ),
);

/// A minimal `GoRouter` proving the `Rectify lại` real navigation to the
/// intro screen, without depending on the full app router's DI/auth wiring —
/// mirrors `rectification_qa_screen_test.dart`'s `_routerHarness`.
Widget _routerHarness({required RectificationSwapBloc bloc}) =>
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp.router(
        theme: AppTheme.western,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: GoRouter(
          navigatorKey: rootNavigatorKey,
          initialLocation: Routes.rectificationSwap,
          routes: [
            GoRoute(
              path: Routes.rectificationSwap,
              builder: (context, state) => BlocProvider.value(
                value: bloc,
                child: const RectificationSwapScreen(),
              ),
            ),
            GoRoute(
              path: Routes.rectification,
              builder: (context, state) => const Text('intro'),
            ),
          ],
        ),
      ),
    );

/// Delays the repository's `swap` until [gate] completes and counts calls,
/// proving a rapid double tap on `Áp dụng phương án mới` applies once —
/// widget-level counterpart to `rectification_swap_bloc_test.dart`'s gated
/// repository.
final class _GatedSwapRepository implements IRectificationRepository {
  @override
  Future<RectificationRecommendation> loadRecommendation() =>
      _delegate.loadRecommendation();

  _GatedSwapRepository(this._delegate, this._gate);

  final IRectificationRepository _delegate;
  final Future<void> _gate;
  int swapCallCount = 0;

  @override
  Future<RectificationSession> swap({
    required String sessionId,
    required String proposedTimeId,
  }) async {
    swapCallCount++;
    await _gate;
    return _delegate.swap(sessionId: sessionId, proposedTimeId: proposedTimeId);
  }

  @override
  Stream<RectificationTurnEvent> startSession({
    String? knownTime,
    TimeWindow? estimatedWindow,
  }) => _delegate.startSession(
    knownTime: knownTime,
    estimatedWindow: estimatedWindow,
  );

  @override
  Stream<RectificationTurnEvent> sendAnswer({
    required String sessionId,
    required String message,
  }) => _delegate.sendAnswer(sessionId: sessionId, message: message);

  @override
  Future<RectificationSession> apply({
    required String sessionId,
    required String proposedTimeId,
  }) => _delegate.apply(sessionId: sessionId, proposedTimeId: proposedTimeId);

  @override
  Future<RectificationSession?> loadCurrentSession() =>
      _delegate.loadCurrentSession();
}
