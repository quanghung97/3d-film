import 'dart:ui' show SemanticsAction;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/router/app_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/common/scaffold/home_scaffold.dart';
import 'package:astara/common/widgets/bottom_nav/app_bottom_nav.dart';
import 'package:astara/core/analytics/noop_analytics_service.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/auth/entities/access_mode.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/interpretation/entities/interpretation.dart';
import 'package:astara/domain/interpretation/entities/interpretation_stream_event.dart';
import 'package:astara/domain/interpretation/i_interpretation_repository.dart';
import 'package:astara/domain/onboarding/entities/onboarding_options.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:astara/domain/rectification/i_rectification_repository.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/presentation/nav_chart/chart_screen.dart';
import 'package:astara/presentation/nav_chart/chart_screen/widgets/chart_birth_time_required.dart';
import 'package:astara/presentation/nav_chart/keys/chart_key.dart';
import 'package:astara/presentation/nav_home/bloc/interpretation_deep_dive/interpretation_deep_dive_bloc.dart';
import 'package:astara/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';
import 'package:astara/presentation/rectification/bloc/rectification_entry_cubit/rectification_entry_cubit.dart';

import '../../support/fake_lifemap_chart_repository.dart';
import '../../support/fake_rectification_repository.dart';
import '../../support/test_auth_bloc.dart';
import '../../visual/ui_evidence_capture.dart';

void main() {
  late AppLocalizations en;

  setUpAll(() async {
    en = await AppLocalizations.delegate.load(const Locale('en'));
    await loadUiEvidenceFonts();
  });

  group('Life Map access', () {
    testWidgets(
      'shows life cycles and the life-map action instead of the house table',
      (tester) async {
        _setViewport(tester);
        await tester.pumpWidget(_harness(user: _lifeMapUser));
        await tester.pumpAndSettle();
        await _captureHeader(tester, 'en');

        expect(
          tester.widget<Text>(find.byKey(ChartKey.headerTitle)).data,
          'Life Cycles',
        );
        expect(
          tester.widget<Text>(find.byKey(ChartKey.headerSubtitle)).data,
          'Explore Your Life Chart',
        );
        final action = tester.widget<IconButton>(
          find.byKey(ChartKey.lifeMapAction),
        );
        final icon = action.icon as SvgPicture;
        expect(
          (icon.bytesLoader as SvgAssetLoader).assetName,
          'assets/icons/icon_life_map.svg',
        );
        expect(icon.width, 32);
        expect(icon.height, 32);
        expect(icon.colorFilter, isNull);
        expect(action.tooltip, en.lifeMap);
        expect(action.onPressed, isNotNull);
        expect(en.bottomNavChart, 'Cycles');
        expect(find.byKey(ChartKey.cyclesSection), findsOneWidget);
        expect(find.byKey(ChartKey.lifeMapTable), findsNothing);
        expect(find.byKey(ChartKey.lifeMapHouse(1)), findsNothing);
        expect(
          tester.widget<Text>(find.byKey(ChartKey.rectificationHint)).data,
          en.chartRectificationHint,
        );

        await _scrollTo(tester, ChartKey.lifeAspectsTitle);
        expect(
          tester.widget<Text>(find.byKey(ChartKey.rectificationCardTitle)).data,
          en.homeRectificationCtaTitle,
        );
        expect(
          tester.widget<Text>(find.byKey(ChartKey.synastryCardTitle)).data,
          en.chartSynastryTitle,
        );
        expect(
          tester.widget<Text>(find.byKey(ChartKey.synastryCardSubtitle)).data,
          en.chartSynastrySubtitle,
        );
        expect(find.byKey(ChartKey.ornament), findsOneWidget);
        expect(
          tester.widget<Text>(find.byKey(ChartKey.lifeAspectsTitle)).data,
          en.chartLifeAspectsTitle,
        );
        expect(
          find.byKey(ChartKey.lifeAspectTab(InterpretationDomain.summary.name)),
          findsOneWidget,
        );
        expect(find.byKey(ChartKey.lifeAspectContent), findsOneWidget);
        final reading = tester.getRect(find.byKey(ChartKey.lifeAspectContent));
        final scroll = tester.getRect(find.byKey(ChartKey.screen));
        expect(reading.left, closeTo(scroll.left, 0.001));
        expect(reading.right, closeTo(scroll.right, 0.001));
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('Journal access', () {
    testWidgets('asks for a birth time instead of showing the Life Map', (
      tester,
    ) async {
      _setViewport(tester);
      final chartRepository = FakeLifeMapChartRepository();
      await tester.pumpWidget(
        _harness(user: _journalUser, chartRepository: chartRepository),
      );
      await tester.pump();

      expect(
        tester.widget<Text>(find.byKey(ChartKey.rectificationHint)).data,
        en.chartRectificationRequiredHint,
      );
      expect(find.byKey(ChartKey.rectificationCard), findsOneWidget);
      expect(find.byKey(ChartKey.synastryCard), findsOneWidget);
      expect(find.byKey(ChartKey.ornament), findsOneWidget);
      expect(find.byKey(ChartKey.cyclesSection), findsNothing);
      expect(find.byKey(ChartKey.lifeAspectsTitle), findsOneWidget);
      expect(find.byKey(ChartKey.lifeAspectContent), findsNothing);
      expect(find.byKey(ChartKey.birthTimeRectificationAction), findsOneWidget);
      expect(
        chartRepository.loadCallCount,
        0,
        reason: 'a reader without a Life Map has no chart to load',
      );
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets(
    'unknown-time topic selection opens rectification without reading or paywall',
    (tester) async {
      _setViewport(tester);
      final router = _rectificationRouter(FakeRectificationRepository());
      addTearDown(router.dispose);
      await tester.pumpWidget(_routedHarness(router));
      await tester.pumpAndSettle();
      await _scrollTo(
        tester,
        ChartKey.lifeAspectTab(InterpretationDomain.career.name),
      );
      await tester.tap(
        find.byKey(ChartKey.lifeAspectTab(InterpretationDomain.career.name)),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(_paywallKey), findsNothing);
      await _scrollTo(tester, ChartKey.birthTimeRectificationAction);
      await tester.tap(find.byKey(ChartKey.birthTimeRectificationAction));
      await tester.pumpAndSettle();
      expect(find.byKey(_rectificationIntroKey), findsOneWidget);
      expect(router.state.uri.path, Routes.rectification);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('reloads the cycles when mode or birth inputs change', (
    tester,
  ) async {
    _setViewport(tester);
    final repository = FakeLifeMapChartRepository();
    final auth = TestAuthBloc(user: _lifeMapUser);
    addTearDown(auth.close);
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          theme: AppTheme.western,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider<AuthBloc>.value(
            value: auth,
            child: Scaffold(body: _chartScreen(chartRepository: repository)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(repository.loadCallCount, 1);
    auth.emit(
      AuthState.authenticated(_lifeMapUser.copyWith(mode: AstrologyMode.vedic)),
    );
    await tester.pumpAndSettle();
    expect(repository.loadCallCount, 2);
    auth.emit(
      AuthState.authenticated(
        _lifeMapUser.copyWith(mode: AstrologyMode.vedic, birthHour: 8),
      ),
    );
    await tester.pumpAndSettle();
    expect(repository.loadCallCount, 3);
    expect(find.byKey(ChartKey.cyclesSection), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('the Synastry card asks the shell to open Synastry', (
    tester,
  ) async {
    _setViewport(tester);
    var opens = 0;
    await tester.pumpWidget(
      _harness(user: _journalUser, onSynastryTap: () => opens++),
    );
    await tester.pump();

    await tester.tap(find.byKey(ChartKey.synastryCard));
    await tester.pump();

    expect(opens, 1);
  });

  testWidgets('localizes the access-mode hint in Vietnamese', (tester) async {
    _setViewport(tester);
    await tester.pumpWidget(
      _harness(user: _journalUser, locale: const Locale('vi')),
    );
    await tester.pumpAndSettle();
    await _captureHeader(tester, 'vi');

    expect(
      tester.widget<Text>(find.byKey(ChartKey.rectificationHint)).data,
      'Cập nhật giờ sinh để xem Life Map, Life Aspects',
    );
    expect(
      tester.widget<Text>(find.byKey(ChartKey.headerTitle)).data,
      'Chu kỳ cuộc đời',
    );
    expect(
      tester.widget<Text>(find.byKey(ChartKey.headerSubtitle)).data,
      'Khám phá lá số cuộc đời của bạn',
    );
    final vi = AppLocalizations.of(
      tester.element(find.byKey(ChartKey.headerTitle)),
    )!;
    expect(vi.bottomNavChart, 'Chu kỳ');
  });

  testWidgets('a narrow screen with large text does not overflow', (
    tester,
  ) async {
    _setViewport(tester, size: const Size(320, 640));
    await tester.pumpWidget(
      _harness(user: _lifeMapUser, textScaler: const TextScaler.linear(1.5)),
    );
    await tester.pump();

    await _scrollTo(tester, ChartKey.lifeAspectContent);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'shows the Vietnamese birth-time action on a narrow Cycles page',
    (tester) async {
      _setViewport(tester, size: const Size(320, 640));
      final chartRepository = FakeLifeMapChartRepository();
      await tester.pumpWidget(
        _harness(
          user: _journalUser,
          locale: const Locale('vi'),
          textScaler: const TextScaler.linear(1.5),
          chartRepository: chartRepository,
        ),
      );
      await tester.pumpAndSettle();
      await _scrollTo(tester, ChartKey.birthTimeRectificationAction);
      await _captureHeader(tester, 'vi');
      expect(find.byKey(ChartKey.birthTimeRectificationAction), findsOneWidget);
      expect(find.byKey(ChartKey.lifeAspectContent), findsNothing);
      expect(chartRepository.loadCallCount, 0);
      expect(tester.takeException(), isNull);
    },
  );

  for (final locale in const [Locale('en'), Locale('vi'), Locale('fr')]) {
    testWidgets(
      'unknown-time action stays accessible after mounted resize in ${locale.languageCode}',
      (tester) async {
        _setViewport(tester);
        final semantics = tester.ensureSemantics();
        try {
          await tester.pumpWidget(
            _birthTimeActionHarness(
              locale: locale,
              textScaler: const TextScaler.linear(1.8),
            ),
          );
          await tester.pumpAndSettle();
          final localized = await AppLocalizations.delegate.load(locale);
          final action = find.byKey(ChartKey.birthTimeRectificationAction);
          final mountedSection = tester.element(
            find.byKey(ChartKey.birthTimeRequired),
          );

          for (final size in const [
            Size(320, 640),
            Size(390, 844),
            Size(844, 390),
            Size(600, 900),
          ]) {
            tester.view.physicalSize = size;
            await tester.pumpAndSettle();
            expect(action, findsOneWidget);
            expect(
              tester.element(find.byKey(ChartKey.birthTimeRequired)),
              same(mountedSection),
            );
            final actionSemantics = tester.getSemantics(action);
            expect(actionSemantics.label, localized.chartFindBirthTimeAction);
            expect(
              actionSemantics.getSemanticsData().hasAction(SemanticsAction.tap),
              isTrue,
            );
            final bounds = tester.getRect(action);
            expect(bounds.left, greaterThanOrEqualTo(0));
            expect(bounds.right, lessThanOrEqualTo(size.width));
            expect(bounds.bottom, lessThanOrEqualTo(size.height));
            expect(tester.takeException(), isNull);
          }
        } finally {
          semantics.dispose();
        }
      },
    );
  }

  group('rectification card', () {
    late FakeRectificationRepository rectificationRepository;

    setUp(() => rectificationRepository = FakeRectificationRepository());

    /// Taps the card and settles, after scrolling it into view.
    Future<void> tapRectificationCard(WidgetTester tester) async {
      final card = find.byKey(ChartKey.rectificationCard);
      await tester.ensureVisible(card);
      await tester.tap(card);
      await tester.pumpAndSettle();
    }

    testWidgets('opens the rectification intro when an allowance remains', (
      tester,
    ) async {
      _setViewport(tester);
      final router = _rectificationRouter(rectificationRepository);
      addTearDown(router.dispose);

      await tester.pumpWidget(_routedHarness(router));
      await tester.pumpAndSettle();
      await tapRectificationCard(tester);

      expect(find.byKey(_rectificationIntroKey), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('opens the swap screen while the free-swap window is open, '
        'rather than spending an allowance on a change that is free', (
      tester,
    ) async {
      _setViewport(tester);
      // Drive the fake to an applied session, which opens its swap window.
      await rectificationRepository.applyFirstProposal();
      final router = _rectificationRouter(rectificationRepository);
      addTearDown(router.dispose);

      await tester.pumpWidget(_routedHarness(router));
      await tester.pumpAndSettle();
      await tapRectificationCard(tester);

      expect(find.byKey(_rectificationSwapKey), findsOneWidget);
      expect(
        router.state.uri.toString(),
        Routes.rectificationSwap,
        reason:
            'the swap screen hydrates the applied session from recommendation',
      );
    });

    testWidgets('opens the paywall for a spent free tier, since only '
        'subscribing unblocks it', (tester) async {
      _setViewport(tester);
      rectificationRepository.plan = PaymentPlan.free;
      // Burn the always-free first session so quota starts to apply.
      await rectificationRepository.startSession(knownTime: '14:00').toList();
      final router = _rectificationRouter(rectificationRepository);
      addTearDown(router.dispose);

      await tester.pumpWidget(_routedHarness(router, plan: PaymentPlan.free));
      await tester.pumpAndSettle();
      await tapRectificationCard(tester);

      expect(find.byKey(_paywallKey), findsOneWidget);
    });

    testWidgets('keeps a spent subscriber on Chart and names the refill '
        'date, since the paywall has nothing to sell them', (tester) async {
      _setViewport(tester);
      rectificationRepository.quotaRemaining = 0;
      await rectificationRepository.startSession(knownTime: '14:00').toList();
      final router = _rectificationRouter(rectificationRepository);
      addTearDown(router.dispose);

      await tester.pumpWidget(_routedHarness(router));
      await tester.pumpAndSettle();
      await tapRectificationCard(tester);

      final message = find.byKey(ChartKey.rectificationQuotaToastMessage);
      expect(message, findsOneWidget);
      expect(find.byKey(_rectificationIntroKey), findsNothing);
      expect(find.byKey(_paywallKey), findsNothing);
      expect(
        tester.widget<Text>(message).data,
        contains('09:30 01/10/2026'),
        reason:
            'the toast must say when the allowance comes back, to the '
            'minute — a bare date cannot name a refill hours away',
      );

      // The toast self-dismisses; drain its timer so the test ends clean.
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(message, findsNothing);
    });

    testWidgets('re-reads the verdict on every tap, so a policy change takes '
        'effect immediately instead of replaying a stale refusal', (
      tester,
    ) async {
      _setViewport(tester);
      rectificationRepository.quotaRemaining = 0;
      await rectificationRepository.startSession(knownTime: '14:00').toList();
      final before = rectificationRepository.recommendationCallCount;
      final router = _rectificationRouter(rectificationRepository);
      addTearDown(router.dispose);

      await tester.pumpWidget(_routedHarness(router));
      await tester.pumpAndSettle();
      await tapRectificationCard(tester);
      // Let the first toast go before asking for a second one.
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      await tapRectificationCard(tester);

      expect(
        find.byKey(ChartKey.rectificationQuotaToastMessage),
        findsOneWidget,
      );
      expect(
        rectificationRepository.recommendationCallCount - before,
        2,
        reason: 'each tap asks the server again (see RectificationEntryCubit)',
      );

      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    });

    testWidgets('re-reads after returning from the intro, since the '
        'allowance it was about may have been spent while away', (
      tester,
    ) async {
      _setViewport(tester);
      final before = rectificationRepository.recommendationCallCount;
      final router = _rectificationRouter(rectificationRepository);
      addTearDown(router.dispose);

      await tester.pumpWidget(_routedHarness(router));
      await tester.pumpAndSettle();
      await tapRectificationCard(tester);
      expect(find.byKey(_rectificationIntroKey), findsOneWidget);

      router.pop();
      await tester.pumpAndSettle();
      await tapRectificationCard(tester);

      expect(
        rectificationRepository.recommendationCallCount - before,
        2,
        reason: 'a destination is never replayed from cache',
      );
    });
  });
}

/// A reader in Life Map access mode, who gets the Life Map sections.
const _lifeMapUser = UserEntity(
  id: 'life-map-user',
  isNewUser: false,
  hasCompletedOnboarding: true,
  language: 'en',
  accessMode: AccessMode.lifeMap,
  birthHour: 9,
  birthMinute: 30,
  mode: AstrologyMode.western,
);

/// A reader without a birth time yet, who only gets the entry cards.
const _journalUser = UserEntity(
  id: 'journal-user',
  isNewUser: false,
  hasCompletedOnboarding: true,
  language: 'en',
  accessMode: AccessMode.journal,
);

const _rectificationIntroKey = ValueKey<String>('test.rectificationIntro');
const _rectificationSwapKey = ValueKey<String>('test.rectificationSwap');
const _paywallKey = ValueKey<String>('test.paywall');

/// Scrolls the Chart body until [key] is built and visible.
Future<void> _scrollTo(WidgetTester tester, Key key) async {
  await tester.dragUntilVisible(
    find.byKey(key),
    find.byKey(ChartKey.screen),
    const Offset(0, -200),
  );
  await tester.pump();
}

Future<void> _captureHeader(WidgetTester tester, String locale) async {
  if (const bool.fromEnvironment('CAPTURE_UI_EVIDENCE')) {
    await tester.runAsync(() async {
      final context = tester.element(find.byKey(ChartKey.header));
      await Future.wait([
        precacheImage(
          Assets.images.transitOrbit.backgroundMoon.provider(),
          context,
        ),
        precacheImage(
          Assets.images.chart.imageChartOrnament.provider(),
          context,
        ),
      ]);
    });
    await tester.pumpAndSettle();
  }
  await tester.runAsync(
    () => captureUiEvidence(
      tester,
      ChartKey.headerEvidenceBoundary,
      screen: 'cycles-page',
      state: const String.fromEnvironment(
        'UI_EVIDENCE_STATE',
        defaultValue: 'after-header-update',
      ),
      locale: locale,
      theme: 'western',
    ),
  );
}

void _setViewport(WidgetTester tester, {Size size = const Size(390, 844)}) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Widget _chartScreen({
  IRectificationRepository? rectificationRepository,
  FakeLifeMapChartRepository? chartRepository,
  VoidCallback? onSynastryTap,
}) {
  final interpretationRepository = _NoReadingInterpretationRepository();
  return ChartScreen(
    deepDiveBlocs: {
      for (final domain in InterpretationDomain.values)
        domain: InterpretationDeepDiveBloc(
          interpretationRepository,
          domain,
          const NoopAnalyticsService(),
        ),
    },
    currentDomainNotifier: ValueNotifier(InterpretationDomain.summary),
    createRectificationEntry: () => RectificationEntryCubit(
      rectificationRepository ?? FakeRectificationRepository(),
    ),
    createLifeMapChart: () =>
        LifeMapChartBloc(chartRepository ?? FakeLifeMapChartRepository()),
    onSynastryTap: onSynastryTap ?? () {},
  );
}

Widget _harness({
  required UserEntity user,
  Locale locale = const Locale('en'),
  TextScaler textScaler = TextScaler.noScaling,
  FakeLifeMapChartRepository? chartRepository,
  VoidCallback? onSynastryTap,
}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: textScaler),
      child: BlocProvider<AuthBloc>(
        create: (_) => TestAuthBloc(user: user),
        child: RepaintBoundary(
          key: ChartKey.headerEvidenceBoundary,
          child: HomeScaffold(
            selectedIndex: AppBottomNavDestination.chart.index,
            onNavigationTap: (_) {},
            body: _chartScreen(
              chartRepository: chartRepository,
              onSynastryTap: onSynastryTap,
            ),
          ),
        ),
      ),
    ),
  ),
);

Widget _birthTimeActionHarness({
  required Locale locale,
  required TextScaler textScaler,
}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (_, _) => MaterialApp(
    theme: AppTheme.western,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: textScaler),
      child: child!,
    ),
    home: const Scaffold(body: ChartBirthTimeRequired()),
  ),
);

/// Chart plus every destination the rectification card can reach.
GoRouter _rectificationRouter(
  IRectificationRepository rectificationRepository,
) => GoRouter(
  // The quota refusal surfaces as a toast, which inserts into the root
  // navigator's overlay — so this router has to own that key.
  navigatorKey: rootNavigatorKey,
  initialLocation: '/chart',
  routes: [
    GoRoute(
      path: '/chart',
      builder: (context, state) => Scaffold(
        body: _chartScreen(rectificationRepository: rectificationRepository),
      ),
    ),
    GoRoute(
      path: Routes.rectification,
      builder: (context, state) => const Scaffold(key: _rectificationIntroKey),
    ),
    GoRoute(
      path: Routes.rectificationSwap,
      builder: (context, state) => const Scaffold(key: _rectificationSwapKey),
    ),
    GoRoute(
      path: Routes.paywall,
      builder: (context, state) => const Scaffold(key: _paywallKey),
    ),
  ],
);

/// Routed variant of [_harness] for the card's navigation.
Widget _routedHarness(GoRouter router, {PaymentPlan plan = PaymentPlan.pro}) =>
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp.router(
        theme: AppTheme.western,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
        // The card compares the plan the app believes in against the one
        // baked into a cached recommendation, so this harness has to state it.
        builder: (context, child) => BlocProvider<AuthBloc>(
          create: (_) => TestAuthBloc(
            user: _journalUser,
            paymentState: PaymentStateSnapshotEntity(
              entitlement: PaymentEntitlementEntity(plan: plan),
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );

final class _NoReadingInterpretationRepository
    implements IInterpretationRepository {
  @override
  Future<Interpretation> getDeepDive({
    required InterpretationDomain domain,
    required UserEntity user,
  }) => throw UnimplementedError();

  @override
  Stream<InterpretationStreamEvent> streamDeepDive({
    required InterpretationDomain domain,
    required UserEntity user,
  }) => const Stream<InterpretationStreamEvent>.empty();
}
