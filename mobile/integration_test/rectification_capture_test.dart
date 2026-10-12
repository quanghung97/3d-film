import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/core/theme/app_theme_assets.dart';
import 'package:lifelight/domain/rectification/entities/rectification_turn_event.dart';
import 'package:lifelight/domain/rectification/entities/time_window.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/rectification/bloc/rectification_qa_bloc/rectification_qa_bloc.dart';
import 'package:lifelight/presentation/rectification/bloc/rectification_screening_bloc/rectification_screening_bloc.dart';
import 'package:lifelight/presentation/rectification/bloc/rectification_swap_bloc/rectification_swap_bloc.dart';
import 'package:lifelight/presentation/rectification/intro/rectification_intro_screen.dart';
import 'package:lifelight/presentation/rectification/keys/rectification_key.dart';
import 'package:lifelight/presentation/rectification/qa/rectification_qa_screen.dart';
import 'package:lifelight/presentation/rectification/qa/rectification_qa_start_args.dart';
import 'package:lifelight/presentation/rectification/screening/rectification_screening_screen.dart';
import 'package:lifelight/presentation/rectification/swap/rectification_swap_screen.dart';
import 'package:lifelight/core/analytics/noop_analytics_service.dart';

import '../test/support/fake_rectification_repository.dart';

/// Holds each rectification screen on a real device long enough for an
/// out-of-process `xcrun simctl io booted screenshot` to capture it, so the
/// Figma `2174:24149` restyle can be diffed against the cached references.
///
/// Every value is a fixed fixture: no network, no clock-dependent copy, and
/// no animation left running when a state is held.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const hold = Duration(seconds: 4);

  testWidgets('holds E1 intro', (tester) async {
    await _pump(tester, const RectificationIntroScreen());
    await _captureCta(binding, tester, 'rectification-intro');
    await tester.pump(hold);
  });

  testWidgets('holds E2 screening with a range and note', (tester) async {
    final bloc = RectificationScreeningBloc();
    addTearDown(bloc.close);

    await _pump(
      tester,
      BlocProvider.value(
        value: bloc,
        child: const RectificationScreeningScreen(),
      ),
    );

    bloc
      ..add(
        const RectificationScreeningEvent.rangeStartChanged(
          TimeOfDay(hour: 6, minute: 0),
        ),
      )
      ..add(
        const RectificationScreeningEvent.rangeEndChanged(
          TimeOfDay(hour: 9, minute: 0),
        ),
      )
      ..add(const RectificationScreeningEvent.noteToggled());
    await tester.pumpAndSettle();
    await tester.pump(hold);
  });

  testWidgets('holds E4 Q&A, E6 result and E7 apply sheet', (tester) async {
    final repository = FakeRectificationRepository();
    final bloc = RectificationQaBloc(repository, const NoopAnalyticsService());
    addTearDown(bloc.close);

    await _pump(
      tester,
      BlocProvider.value(value: bloc, child: const RectificationQaScreen()),
    );

    bloc.add(
      const RectificationQaEvent.sessionRequested(
        RectificationQaStartArgs(
          summary: 'Only know approximate time · Morning',
          estimatedWindow: TimeWindow(start: '06:00', end: '11:00'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pump(hold);

    // Drive the scripted fake to its terminal proposed-times turn.
    for (var turn = 0; turn < 4; turn++) {
      bloc.add(const RectificationQaEvent.answerSubmitted('Nhóm D'));
      await tester.pumpAndSettle();
    }
    await tester.pump(hold);

    // E7: the apply confirm sheet over that result.
    await tester.tap(find.byKey(RectificationKey.qaResultCardApplyButton));
    await tester.pumpAndSettle();
    await tester.pump(hold);
  });

  testWidgets('holds E8 swap list', (tester) async {
    final repository = FakeRectificationRepository();
    // Anchor `apply()` to one captured snapshot so the free-swap window the
    // screen reads at build time is still open.
    final anchor = DateTime.now();
    repository.clock = () => anchor;
    await _startAppliedSession(repository);
    final bloc = RectificationSwapBloc(
      repository,
      const NoopAnalyticsService(),
    );
    addTearDown(bloc.close);

    // Dispatch `started` before the first settle: until the recommendation
    // lands this screen draws an indefinite `AppCircularProgress`, and
    // `pumpAndSettle` never returns while that animation is running.
    await _pump(
      tester,
      BlocProvider.value(value: bloc, child: const RectificationSwapScreen()),
      afterMount: () => bloc.add(const RectificationSwapEvent.started()),
    );
    expect(find.byKey(RectificationKey.swapCountdown), findsOneWidget);
    await _captureCta(binding, tester, 'rectification-swap');
    await tester.pump(hold);
  });
}

Future<void> _captureCta(
  IntegrationTestWidgetsFlutterBinding binding,
  WidgetTester tester,
  String screen,
) async {
  const phase = String.fromEnvironment('RECTIFICATION_CAPTURE_PHASE');
  if (phase.isEmpty) return;
  final context = tester.element(
    find.byKey(
      screen == 'rectification-intro'
          ? RectificationKey.introScreen
          : RectificationKey.swapScreen,
    ),
  );
  final viewport = MediaQuery.sizeOf(context);
  final timestamp = DateTime.now()
      .toIso8601String()
      .substring(0, 19)
      .replaceAll('-', '')
      .replaceAll(':', '')
      .replaceAll('T', '-');
  await binding.takeScreenshot(
    '$screen--$phase-cta--iphone-14-pro-max-${viewport.width.round()}x${viewport.height.round()}--vi--western--$timestamp',
  );
}

/// Drives the scripted fake to an applied session, so Screen E8 has a
/// recommendation and a live free-swap window to render.
Future<void> _startAppliedSession(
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
  await repository.apply(sessionId: sessionId!, proposedTimeId: 'proposal-1');
}

Future<void> _pump(
  WidgetTester tester,
  Widget screen, {

  /// Run between mounting the tree and the first settle, for a screen whose
  /// initial frame holds an indefinite animation until an event resolves it.
  VoidCallback? afterMount,
}) async {
  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (_, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.western,
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: screen,
      ),
    ),
  );
  afterMount?.call();
  await tester.pumpAndSettle();
  // `pumpAndSettle` returns before asset images decode, so the first capture
  // would otherwise miss the background and illustration entirely.
  await _precache(tester);
}

Future<void> _precache(WidgetTester tester) async {
  // Resolve the providers from a context *below* MaterialApp so the theme
  // extensions are in scope, and skip the screen-specific illustration when
  // the current screen does not draw one.
  final context = tester.element(find.byType(Scaffold).first);
  await tester.runAsync(() async {
    for (final image in <ImageProvider<Object>>[
      context.appThemeAssets.backgroundImage.provider(),
      Assets.images.rectification.rectificationDecorationGate.provider(),
    ]) {
      await precacheImage(image, context);
    }
  });
  await tester.pumpAndSettle();
}
