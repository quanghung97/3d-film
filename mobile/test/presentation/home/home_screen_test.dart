import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/di/injection.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/bottom_nav/app_bottom_nav.dart';
import 'package:lifelight/common/widgets/keys/app_bottom_nav_key.dart';
import 'package:lifelight/core/auth/i_social_auth_service.dart';
import 'package:lifelight/core/bloc/app_language/app_language_bloc.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/core/bloc/user_profile/user_profile_bloc.dart';
import 'package:lifelight/domain/auth/entities/access_mode.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/journal/entities/journal_pin_status.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation_stream_event.dart';
import 'package:lifelight/domain/interpretation/i_interpretation_repository.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';
import 'package:lifelight/domain/user/i_user_repository.dart';
import 'package:lifelight/domain/conversation/entities/conversation_accepted_seed.dart';
import 'package:lifelight/domain/conversation/entities/conversation_cache_entry.dart';
import 'package:lifelight/domain/conversation/entities/conversation_page.dart';
import 'package:lifelight/domain/conversation/entities/conversation_summary.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';
import 'package:lifelight/domain/conversation/entities/send_message_result.dart';
import 'package:lifelight/domain/conversation/i_conversation_cache.dart';
import 'package:lifelight/domain/conversation/i_conversation_repository.dart';
import 'package:lifelight/domain/journal/entities/journal_calendar_day.dart';
import 'package:lifelight/domain/journal/entities/journal_entry.dart';
import 'package:lifelight/domain/journal/entities/journal_entry_page.dart';
import 'package:lifelight/domain/journal/i_journal_repository.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/domain/notification/entities/notification_page_entity.dart';
import 'package:lifelight/domain/notification/i_notification_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/bloc/conversation_list_bloc.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/keys/conversation_list_key.dart';
import 'package:lifelight/presentation/home_page_view.dart';
import 'package:lifelight/presentation/nav_home/bloc/home_transit_bloc/home_transit_bloc.dart';
import 'package:lifelight/presentation/nav_home/bloc/interpretation_deep_dive/interpretation_deep_dive_bloc.dart';
import 'package:lifelight/presentation/nav_home/home_screen.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/nav_journal/bloc/journal_gate_bloc.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/bloc/journal_list_bloc.dart';
import 'package:lifelight/presentation/notification/cubit/notification_badge_cubit.dart';
import 'package:lifelight/presentation/rectification/bloc/rectification_entry_cubit/rectification_entry_cubit.dart';

import '../../support/test_auth_bloc.dart';
import '../../support/conversation_repository_test_stubs.dart';
import '../../support/fake_rectification_repository.dart';
import '../../support/fake_transit_repository.dart';
import '../../support/notification_repository_test_stubs.dart';
import '../../core/analytics/fake_analytics_service.dart';

void main() {
  /// The rectification CTA resolves its destination through a cubit it pulls
  /// from the container, so every Home test needs one registered. Each test
  /// that cares about routing overrides [rectificationRepository] first.
  late FakeRectificationRepository rectificationRepository;

  /// The transit overview reads its feed through a bloc Home pulls from the
  /// container, the same way the rectification CTA does.
  late FakeTransitRepository transitRepository;

  setUp(() {
    rectificationRepository = FakeRectificationRepository();
    transitRepository = FakeTransitRepository();
    sl.registerFactory<RectificationEntryCubit>(
      () => RectificationEntryCubit(rectificationRepository),
    );
    sl.registerFactory<HomeTransitBloc>(
      () => HomeTransitBloc(transitRepository),
    );
    // The journal tab's in-tab shell resolves its list BLoC from the
    // container once `JournalGateBloc` (provided above) reaches unlocked.
    sl.registerFactory<JournalListBloc>(
      () => JournalListBloc(_UnlockedJournalRepository()),
    );
    // The profile tab's PreferencesSection resolves this from the container
    // directly (not from an ancestor provider), so selecting that tab needs it
    // registered even though this suite asserts nothing about its contents.
    sl.registerFactory<UserProfileBloc>(
      () => UserProfileBloc(_UnusedUserRepository()),
    );
  });

  tearDown(sl.reset);

  testWidgets('renders the background, five tabs, and the home page', (
    tester,
  ) async {
    _setViewport(tester);
    await tester.pumpWidget(_harness(const HomePageView()));
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.screen), findsOneWidget);
    expect(find.byKey(HomeKey.background), findsOneWidget);
    expect(find.byKey(HomeKey.content), findsOneWidget);
    expect(find.byKey(HomeKey.notificationButton), findsOneWidget);
    for (final destination in AppBottomNavDestination.values) {
      expect(find.byKey(AppBottomNavKey.tab(destination.name)), findsOneWidget);
    }
    expect(
      find.byKey(
        HomeKey.tabBody(AppBottomNavDestination.home.name),
        skipOffstage: false,
      ),
      findsOneWidget,
    );
    expect(
      tester.widget<PageView>(find.byKey(HomeKey.content)).controller!.page,
      closeTo(AppBottomNavDestination.home.index, 0.01),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Life Map CTA opens the chart-house table and close returns Home',
    (tester) async {
      _setViewport(tester);
      await tester.pumpWidget(
        _harness(
          const HomePageView(),
          interpretationRepository: _NoReadingInterpretationRepository(),
          user: const UserEntity(
            id: 'life-map-user',
            isNewUser: false,
            hasCompletedOnboarding: true,
            language: 'en',
            accessMode: AccessMode.lifeMap,
            mode: AstrologyMode.western,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      final cta = find.byKey(HomeKey.lifeMapCta);
      expect(cta, findsOneWidget);
      await tester.ensureVisible(cta);
      await tester.tap(cta);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byKey(HomeKey.lifeMapTableSheet), findsOneWidget);
      expect(find.byKey(HomeKey.lifeMapTableBanner), findsOneWidget);
      expect(find.byKey(HomeKey.lifeMapHouse(1)), findsOneWidget);
      await tester.tap(find.byKey(HomeKey.lifeMapTableClose));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(HomeKey.lifeMapTableSheet), findsNothing);
      expect(cta, findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('renders the transit overview and the rectification CTA', (
    tester,
  ) async {
    _setViewport(tester);
    await tester.pumpWidget(_harness(const HomePageView()));
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.transitOverviewBanner), findsOneWidget);
    for (final event in FakeTransitRepository.defaultEvents) {
      expect(find.byKey(HomeKey.transitCard(event.id)), findsOneWidget);
    }
    expect(find.byKey(HomeKey.rectificationCta), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  /// Taps the CTA and settles, after scrolling it into view.
  Future<void> tapRectificationCta(WidgetTester tester) async {
    final cta = find.byKey(HomeKey.rectificationCta);
    await tester.ensureVisible(cta);
    await tester.tap(cta);
    await tester.pumpAndSettle();
  }

  testWidgets('opens the rectification intro when an allowance remains', (
    tester,
  ) async {
    _setViewport(tester);
    final router = _rectificationRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(_routedHarness(router));
    await tester.pumpAndSettle();
    await tapRectificationCta(tester);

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
    final router = _rectificationRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(_routedHarness(router));
    await tester.pumpAndSettle();
    await tapRectificationCta(tester);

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
    final router = _rectificationRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(_routedHarness(router, plan: PaymentPlan.free));
    await tester.pumpAndSettle();
    await tapRectificationCta(tester);

    expect(find.byKey(_paywallKey), findsOneWidget);
  });

  testWidgets('keeps a spent subscriber on Home and names the refill date, '
      'since the paywall has nothing to sell them', (tester) async {
    _setViewport(tester);
    rectificationRepository.quotaRemaining = 0;
    await rectificationRepository.startSession(knownTime: '14:00').toList();
    final router = _rectificationRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(_routedHarness(router));
    await tester.pumpAndSettle();
    await tapRectificationCta(tester);

    final message = find.byKey(HomeKey.rectificationQuotaToastMessage);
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

  testWidgets('repeats a quota refusal without asking the server again, '
      'since a refusal leads nowhere and the plan has not moved', (
    tester,
  ) async {
    _setViewport(tester);
    rectificationRepository.quotaRemaining = 0;
    await rectificationRepository.startSession(knownTime: '14:00').toList();
    final before = rectificationRepository.recommendationCallCount;
    final router = _rectificationRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(_routedHarness(router));
    await tester.pumpAndSettle();
    await tapRectificationCta(tester);
    // Let the first toast go before asking for a second one.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tapRectificationCta(tester);

    expect(find.byKey(HomeKey.rectificationQuotaToastMessage), findsOneWidget);
    expect(
      rectificationRepository.recommendationCallCount - before,
      1,
      reason: 'the second tap is answered from the cached refusal',
    );

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('re-reads after returning from the intro, since the allowance '
      'it was about may have been spent while away', (tester) async {
    _setViewport(tester);
    final before = rectificationRepository.recommendationCallCount;
    final router = _rectificationRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(_routedHarness(router));
    await tester.pumpAndSettle();
    await tapRectificationCta(tester);
    expect(find.byKey(_rectificationIntroKey), findsOneWidget);

    router.pop();
    await tester.pumpAndSettle();
    await tapRectificationCta(tester);

    expect(
      rectificationRepository.recommendationCallCount - before,
      2,
      reason: 'a destination is never replayed from cache',
    );
  });

  testWidgets('renders the unread marker after a positive badge count', (
    tester,
  ) async {
    _setViewport(tester);
    await tester.pumpWidget(_harness(const HomePageView(), unreadCount: 1));
    await tester.pump();

    expect(find.byKey(HomeKey.notificationBadge), findsOneWidget);
  });

  for (final destination in AppBottomNavDestination.values.skip(1)) {
    testWidgets('selects the ${destination.name} tab', (tester) async {
      _setViewport(tester);
      await tester.pumpWidget(_harness(const HomePageView()));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(AppBottomNavKey.tab(destination.name)));
      await tester.pumpAndSettle();

      expect(
        tester.widget<PageView>(find.byKey(HomeKey.content)).controller!.page,
        closeTo(destination.index, 0.01),
      );
      expect(
        find.byKey(HomeKey.tabBody(destination.name), skipOffstage: false),
        findsOneWidget,
      );
      if (destination == AppBottomNavDestination.ask) {
        expect(find.byKey(ConversationListKey.screen), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Routes.journalTab opens Home on the Journal tab', (
    tester,
  ) async {
    // What a practice-reminder notification deep-links to. Journal is a tab,
    // not a screen, so the assertion is which page the shell lands on — a
    // route constant matching proves nothing on its own.
    _setViewport(tester);
    await tester.pumpWidget(
      _harness(
        HomePageView(initialIndex: AppBottomNavDestination.journal.index),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<PageView>(find.byKey(HomeKey.content)).controller!.page,
      closeTo(AppBottomNavDestination.journal.index, 0.01),
    );
    expect(
      find.byKey(
        HomeKey.tabBody(AppBottomNavDestination.journal.name),
        skipOffstage: false,
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('selects a distant tab without activating intermediate tabs', (
    tester,
  ) async {
    _setViewport(tester);
    await tester.pumpWidget(_harness(const HomePageView()));
    await tester.pumpAndSettle();

    const destination = AppBottomNavDestination.profile;
    await tester.tap(find.byKey(AppBottomNavKey.tab(destination.name)));
    await tester.pump();

    final targetOpacity = tester.widget<Opacity>(
      find.byKey(AppBottomNavKey.tabOpacity(destination.name)),
    );
    expect(targetOpacity.opacity, 1.0);
    for (final other in AppBottomNavDestination.values) {
      if (other == destination) continue;
      expect(
        tester
            .widget<Opacity>(find.byKey(AppBottomNavKey.tabOpacity(other.name)))
            .opacity,
        0.3,
      );
    }
    expect(
      tester.widget<PageView>(find.byKey(HomeKey.content)).controller!.page,
      closeTo(destination.index, 0.01),
    );
    expect(tester.takeException(), isNull);
  });
}

/// Device journey for opening the Life Map glossary from Home.
void lifeMapTableJourneyTests() {
  testWidgets('opens and dismisses the chart-house sheet from Home', (
    tester,
  ) async {
    sl.registerFactory<RectificationEntryCubit>(
      () => RectificationEntryCubit(FakeRectificationRepository()),
    );
    sl.registerFactory<HomeTransitBloc>(
      () => HomeTransitBloc(FakeTransitRepository()),
    );
    sl.registerFactory<JournalListBloc>(
      () => JournalListBloc(_UnlockedJournalRepository()),
    );
    sl.registerFactory<UserProfileBloc>(
      () => UserProfileBloc(_UnusedUserRepository()),
    );
    addTearDown(sl.reset);
    _setViewport(tester);
    await tester.pumpWidget(
      _harness(
        const HomePageView(),
        interpretationRepository: _NoReadingInterpretationRepository(),
        user: const UserEntity(
          id: 'life-map-user',
          isNewUser: false,
          hasCompletedOnboarding: true,
          language: 'en',
          accessMode: AccessMode.lifeMap,
          mode: AstrologyMode.western,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final cta = find.byKey(HomeKey.lifeMapCta);
    await tester.ensureVisible(cta);
    await tester.tap(cta);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(HomeKey.lifeMapTableSheet), findsOneWidget);
    expect(find.byKey(HomeKey.lifeMapHouse(1)), findsOneWidget);
    await tester.tap(find.byKey(HomeKey.lifeMapTableClose));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(HomeKey.lifeMapTableSheet), findsNothing);
  });
}

/// Matches the harness `designSize`; the 800x600 test default is shorter than
/// the phone layout and overflows the ask tab.
void _setViewport(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Widget _harness(
  Widget child, {
  int unreadCount = 0,
  UserEntity? user,
  IInterpretationRepository? interpretationRepository,
}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    // The profile tab reads strings through the global `l10n` getter, which
    // resolves off the root navigator's context.
    navigatorKey: rootNavigatorKey,
    theme: AppTheme.western,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: BlocProvider<ConversationListBloc>(
      create: (_) => ConversationListBloc(
        _EmptyConversationRepository(),
        _EmptyConversationListCache(),
        'test-user',
      )..add(const ConversationListEvent.started()),
      child: BlocProvider<AuthBloc>(
        create: (_) => user == null ? TestAuthBloc() : TestAuthBloc(user: user),
        // The profile tab listens to the language bloc, so every tab that the
        // page view can reach needs it in scope.
        child: BlocProvider<AppLanguageBloc>(
          create: (_) => testAppLanguageBloc(),
          child: BlocProvider<NotificationBadgeCubit>(
            create: (_) => NotificationBadgeCubit(
              _EmptyNotificationRepository(unreadCount),
            )..load(),
            // The journal tab's in-tab shell reads both of these from the same
            // ancestor position `HomePageView`'s ShellRoute provides them in
            // production (see `app_router.dart`); an always-unlocked probe
            // keeps this suite decoupled from Flow G's own gate tests.
            child: MultiBlocProvider(
              providers: [
                BlocProvider<JournalGateBloc>(
                  create: (_) => JournalGateBloc(
                    _UnlockedJournalRepository(),
                    _UnusedSocialAuthService(),
                    TestAuthBloc(),
                    FakeAnalyticsService(),
                  )..add(const JournalGateEvent.started()),
                ),
                BlocProvider<JournalListBloc>(
                  create: (_) => JournalListBloc(_UnlockedJournalRepository()),
                ),
              ],
              child: interpretationRepository == null
                  ? child
                  : BlocProvider<InterpretationDeepDiveBloc>(
                      create: (_) =>
                          InterpretationDeepDiveBloc(interpretationRepository),
                      child: child,
                    ),
            ),
          ),
        ),
      ),
    ),
  ),
);

/// Stand-ins for the CTA's four destinations, so each can be asserted
/// without composing that flow's blocs.
const _rectificationIntroKey = ValueKey<String>('test.rectificationIntro');
const _rectificationSwapKey = ValueKey<String>('test.rectificationSwap');
const _paywallKey = ValueKey<String>('test.paywall');

/// Home plus every destination the rectification CTA can reach.
GoRouter _rectificationRouter() => GoRouter(
  // The quota refusal surfaces as a toast, which inserts into the root
  // navigator's overlay — so this router has to own that key.
  navigatorKey: rootNavigatorKey,
  initialLocation: '/home',
  routes: [
    GoRoute(
      path: '/home',
      builder: (context, state) => const Scaffold(body: HomeScreen()),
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

/// Routed variant of [_harness] for the tabs that navigate away from Home.
Widget _routedHarness(GoRouter router, {PaymentPlan plan = PaymentPlan.pro}) =>
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp.router(
        theme: AppTheme.western,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
        // The CTA compares the plan the app believes in against the one baked
        // into a cached recommendation, so this harness has to state it.
        builder: (context, child) => BlocProvider<AuthBloc>(
          create: (_) => TestAuthBloc(
            paymentState: PaymentStateSnapshotEntity(
              entitlement: PaymentEntitlementEntity(plan: plan),
            ),
          ),
          child: BlocProvider<HomeTransitBloc>(
            create: (_) =>
                sl<HomeTransitBloc>()
                  ..add(const HomeTransitEvent.started(AstrologyMode.western)),
            child: BlocProvider<NotificationBadgeCubit>(
              create: (_) =>
                  NotificationBadgeCubit(_EmptyNotificationRepository(0))
                    ..load(),
              child: child ?? const SizedBox.shrink(),
            ),
          ),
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

final class _EmptyConversationListCache implements IConversationCache {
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

final class _EmptyNotificationRepository
    with NoopDeviceTokenRegistration
    implements INotificationRepository {
  _EmptyNotificationRepository(this._unreadCount);

  final int _unreadCount;

  @override
  Future<int> getUnreadCount() async => _unreadCount;

  @override
  Future<NotificationPageEntity> getFeed({
    int page = 1,
    int limit = INotificationRepository.defaultPageSize,
  }) => throw UnimplementedError();

  @override
  Future<void> markRead(String notificationId) => throw UnimplementedError();
}

/// Always resolves the checking probe to unlocked, so `JournalShellScreen`
/// renders the journal list rather than pushing `Routes.journalPin` — this
/// suite isn't exercising Flow G's own gate states (see
/// `journal_gate_bloc_test.dart` / `journal_shell_screen_test.dart` for that).
final class _UnlockedJournalRepository implements IJournalRepository {
  @override
  Future<JournalEntryPage> getEntries({
    int page = 1,
    int limit = IJournalRepository.defaultPageSize,
    String? day,
  }) async => const JournalEntryPage(
    entries: [],
    page: 1,
    limit: 20,
    total: 0,
    totalPages: 0,
    hasNextPage: false,
    hasPrevPage: false,
  );

  @override
  Future<List<JournalCalendarDay>> getCalendarMonth(String month) async => [];

  @override
  Future<void> setPin({required String pin, required String confirmPin}) =>
      throw UnimplementedError();

  @override
  Future<void> unlock({required String pin}) => throw UnimplementedError();

  @override
  Future<void> resetPin({
    required String pin,
    required String confirmPin,
    required String resetToken,
  }) => throw UnimplementedError();

  @override
  Future<void> changePin({
    required String currentPin,
    required String newPin,
    required String confirmNewPin,
  }) => throw UnimplementedError();

  @override
  Future<JournalEntry> createEntry({required String body, String? title}) =>
      throw UnimplementedError();

  @override
  Future<JournalEntry> updateEntry(
    String id, {
    required String body,
    String? title,
  }) => throw UnimplementedError();

  @override
  Future<void> deleteEntry(String id) => throw UnimplementedError();

  @override
  Future<bool> setAiOptin({required bool enabled}) =>
      throw UnimplementedError();

  @override
  Future<JournalPinStatus> getPinStatus() {
    // TODO: implement getPinStatus
    throw UnimplementedError();
  }

  @override
  Future<String> reauthenticatePin({
    required String provider,
    required String idToken,
  }) {
    // TODO: implement reauthenticatePin
    throw UnimplementedError();
  }
}

final class _UnusedSocialAuthService implements ISocialAuthService {
  @override
  Future<SocialSignInResult> signIn(String provider) =>
      throw UnimplementedError();

  @override
  Future<void> signOut() => throw UnimplementedError();
}

/// Satisfies [UserProfileBloc]'s constructor. `fetchMe` resolves rather than
/// throwing — the profile tab legitimately loads a profile when mounted, and an
/// `UnimplementedError` escapes the BLoC's `on ApiException` guard and fails
/// the test. This suite asserts nothing about the profile's contents.
final class _UnusedUserRepository implements IUserRepository {
  @override
  Future<UserEntity> fetchMe() async => const UserEntity(
    id: 'test-user',
    isNewUser: false,
    hasCompletedOnboarding: true,
    language: 'en',
  );

  @override
  Future<void> deleteAccount() => throw UnimplementedError();
}
