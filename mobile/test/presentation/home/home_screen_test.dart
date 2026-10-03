import 'package:lifelight/core/analytics/noop_analytics_service.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/bottom_nav/app_bottom_nav.dart';
import 'package:lifelight/common/widgets/keys/app_bottom_nav_key.dart';
import 'package:lifelight/core/auth/i_social_auth_service.dart';
import 'package:lifelight/core/bloc/app_language/app_language_bloc.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/domain/auth/entities/social_auth_provider.dart';
import 'package:lifelight/presentation/onboarding/bloc/address_search_bloc/address_search_bloc.dart';
import 'package:lifelight/presentation/synastry/bloc/synastry_workflow_bloc.dart';
import 'package:lifelight/core/constants/app_constants.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/auth/entities/access_mode.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/journal/entities/journal_pin_status.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation_stream_event.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation_time_scope.dart';
import 'package:lifelight/domain/interpretation/i_interpretation_repository.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';
import 'package:lifelight/domain/rectification/i_rectification_repository.dart';
import 'package:lifelight/domain/transit/i_transit_repository.dart';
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
import 'package:lifelight/domain/notification/entities/notification_permission_state.dart';
import 'package:lifelight/domain/notification/i_notification_permission_manager.dart';
import 'package:lifelight/domain/notification/i_notification_repository.dart';
import 'package:lifelight/domain/synastry/entities/synastry_profile.dart';
import 'package:lifelight/domain/synastry/entities/synastry_stream_event.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn_page.dart';
import 'package:lifelight/domain/synastry/entities/synastry_wallet.dart';
import 'package:lifelight/domain/synastry/i_synastry_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/bloc/conversation_list_bloc.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/keys/conversation_list_key.dart';
import 'package:lifelight/presentation/home_page_view.dart';
import 'package:lifelight/presentation/nav_home/bloc/home_transit_bloc/home_transit_bloc.dart';
import 'package:lifelight/presentation/nav_home/bloc/interpretation_deep_dive/interpretation_deep_dive_bloc.dart';
import 'package:lifelight/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';
import 'package:lifelight/presentation/nav_home/home_screen.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/home_transit_orbit_mock.dart';
import 'package:lifelight/presentation/nav_journal/bloc/journal_gate_bloc.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/bloc/journal_list_bloc.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';
import 'package:lifelight/presentation/notification/cubit/notification_badge_cubit.dart';
import 'package:lifelight/presentation/rectification/bloc/rectification_entry_cubit/rectification_entry_cubit.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';

import '../../support/test_auth_bloc.dart';
import '../../support/conversation_repository_test_stubs.dart';
import '../../support/fake_rectification_repository.dart';
import '../../support/fake_lifemap_chart_repository.dart';
import '../../support/home_dependencies_fixture.dart';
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
  late _FakeNotificationPermissionManager notificationPermissionManager;

  setUp(() {
    rectificationRepository = FakeRectificationRepository();
    transitRepository = FakeTransitRepository();
    notificationPermissionManager = _FakeNotificationPermissionManager();
  });

  testWidgets('renders the background, five tabs, and the home page', (
    tester,
  ) async {
    _setViewport(tester);
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.screen), findsOneWidget);
    expect(find.byKey(HomeKey.background), findsOneWidget);
    expect(find.byKey(HomeKey.content), findsOneWidget);
    // No notification button: `HomeHeader`'s trailing bell is commented out.
    // Covered by its own spec above.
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
      // The Home tab temporarily shows only the transit orbit mockup, so
      // HomeScreen's own sections are reached by routing to it directly.
      await tester.pumpWidget(
        _routedHarness(
          _rectificationRouter(rectificationRepository),
          transitRepository: transitRepository,
          user: _lifeMapUser,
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

  testWidgets('shows only the transit orbit mockup on the Home tab', (
    tester,
  ) async {
    _setViewport(tester);
    await tester.pumpWidget(_harness(user: _lifeMapUser));
    await tester.pumpAndSettle();

    final focused =
        HomeTransitOrbitMock.sections[HomeTransitOrbitMock.initialIndex];
    expect(find.byKey(HomeKey.transitOrbit), findsOneWidget);
    expect(find.byKey(HomeKey.transitOrbitBackdrop), findsOneWidget);
    expect(
      find.byKey(HomeKey.transitOrbitViewDetail(focused.id)),
      findsOneWidget,
    );
    expect(find.byKey(HomeKey.transitOverviewBanner), findsNothing);
    expect(find.byKey(HomeKey.rectificationCta), findsNothing);
    expect(
      find.byKey(HomeKey.lifeMapCta),
      findsNothing,
      reason: 'even a Life Map reader sees only the orbit for now',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'reloads the selected Life Map reading when access changes from Journal',
    (tester) async {
      _setViewport(tester);
      const journalUser = UserEntity(
        id: 'mode-change-user',
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: 'en',
        accessMode: AccessMode.journal,
      );
      final authBloc = TestAuthBloc(user: journalUser);
      final interpretationRepository = _AccessModeInterpretationRepository();

      await tester.pumpWidget(
        _harness(
          authBloc: authBloc,
          interpretationRepository: interpretationRepository,
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(interpretationRepository.requestedAccessModes, [
        AccessMode.journal,
      ]);

      authBloc.add(
        AuthEvent.userUpdated(
          user: journalUser.copyWith(accessMode: AccessMode.lifeMap),
        ),
      );
      await tester.pump();
      await tester.pump();
      await tester.pump();

      // Only the reload is observable: the Home tab temporarily shows the
      // transit orbit mockup instead of the Life Map reading.
      expect(interpretationRepository.requestedAccessModes, [
        AccessMode.journal,
        AccessMode.lifeMap,
      ]);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'reloads the selected Life Map reading when rectification changes birth time',
    (tester) async {
      _setViewport(tester);
      const originalUser = UserEntity(
        id: 'rectified-user',
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: 'en',
        accessMode: AccessMode.lifeMap,
        birthHour: 9,
        birthMinute: 30,
      );
      final authBloc = TestAuthBloc(user: originalUser);
      final interpretationRepository = _AccessModeInterpretationRepository();

      await tester.pumpWidget(
        _harness(
          authBloc: authBloc,
          interpretationRepository: interpretationRepository,
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(interpretationRepository.requestedAccessModes, [
        AccessMode.lifeMap,
      ]);

      authBloc.add(
        AuthEvent.userUpdated(
          user: originalUser.copyWith(birthHour: 10, birthMinute: 15),
        ),
      );
      await tester.pump();
      await tester.pump();
      await tester.pump();

      expect(interpretationRepository.requestedAccessModes, [
        AccessMode.lifeMap,
        AccessMode.lifeMap,
      ]);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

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
    final router = _rectificationRouter(rectificationRepository);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      _routedHarness(router, transitRepository: transitRepository),
    );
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
    final router = _rectificationRouter(rectificationRepository);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      _routedHarness(router, transitRepository: transitRepository),
    );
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
    final router = _rectificationRouter(rectificationRepository);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      _routedHarness(
        router,
        transitRepository: transitRepository,
        plan: PaymentPlan.free,
      ),
    );
    await tester.pumpAndSettle();
    await tapRectificationCta(tester);

    expect(find.byKey(_paywallKey), findsOneWidget);
  });

  testWidgets('keeps a spent subscriber on Home and names the refill date, '
      'since the paywall has nothing to sell them', (tester) async {
    _setViewport(tester);
    rectificationRepository.quotaRemaining = 0;
    await rectificationRepository.startSession(knownTime: '14:00').toList();
    final router = _rectificationRouter(rectificationRepository);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      _routedHarness(router, transitRepository: transitRepository),
    );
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

    await tester.pumpWidget(
      _routedHarness(router, transitRepository: transitRepository),
    );
    await tester.pumpAndSettle();
    await tapRectificationCta(tester);
    // Let the first toast go before asking for a second one.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tapRectificationCta(tester);

    expect(find.byKey(HomeKey.rectificationQuotaToastMessage), findsOneWidget);
    expect(
      rectificationRepository.recommendationCallCount - before,
      2,
      reason: 'each tap asks the server again (see RectificationEntryCubit)',
    );

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('re-reads after returning from the intro, since the allowance '
      'it was about may have been spent while away', (tester) async {
    _setViewport(tester);
    final before = rectificationRepository.recommendationCallCount;
    final router = _rectificationRouter(rectificationRepository);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      _routedHarness(router, transitRepository: transitRepository),
    );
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

  testWidgets('shows the notification bell with a badge when unread exist', (
    tester,
  ) async {
    _setViewport(tester);
    await tester.pumpWidget(_harness(unreadCount: 1));
    await tester.pump();

    expect(find.byKey(HomeKey.notificationButton), findsOneWidget);
    expect(find.byKey(HomeKey.notificationBadge), findsOneWidget);
  });

  testWidgets('hides the badge dot once there is nothing unread', (
    tester,
  ) async {
    _setViewport(tester);
    await tester.pumpWidget(_harness());
    await tester.pump();

    expect(find.byKey(HomeKey.notificationButton), findsOneWidget);
    expect(find.byKey(HomeKey.notificationBadge), findsNothing);
  });

  testWidgets(
    'reloads the unread badge after returning from the notification screen',
    (tester) async {
      final repository = _CountingNotificationRepository(1);
      final router = _notificationRouter(rectificationRepository);
      addTearDown(router.dispose);

      await tester.pumpWidget(
        _routedHarness(
          router,
          transitRepository: transitRepository,
          notificationRepository: repository,
        ),
      );
      await tester.pumpAndSettle();
      expect(repository.callCount, 1, reason: 'the shell loads it once');

      await tester.tap(find.byKey(HomeKey.notificationButton));
      await tester.pumpAndSettle();
      expect(find.byKey(_notificationsScreenKey), findsOneWidget);

      router.pop();
      await tester.pumpAndSettle();

      expect(
        repository.callCount,
        2,
        reason:
            'returning from the notice board may have changed what is '
            'unread',
      );
    },
  );

  testWidgets('reloads the unread badge when the app resumes', (tester) async {
    _setViewport(tester);
    final repository = _CountingNotificationRepository(1);
    await tester.pumpWidget(_harness(notificationRepository: repository));
    await tester.pump();
    expect(repository.callCount, 1, reason: 'the shell loads it once');

    // Backgrounding first: the resume handler only reacts to a resume that
    // follows an actual background, matching the journal lease guard beside
    // it (see `didChangeAppLifecycleState`).
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    expect(
      repository.callCount,
      2,
      reason: 'a push may have arrived while the app was backgrounded',
    );
  });

  testWidgets('refreshes notification status when the app resumes', (
    tester,
  ) async {
    _setViewport(tester);
    await tester.pumpWidget(
      _harness(notificationPermissionManager: notificationPermissionManager),
    );
    await tester.pumpAndSettle();
    expect(
      notificationPermissionManager.readCalls,
      1,
      reason: 'the profile permission status loads at Home composition',
    );

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    expect(notificationPermissionManager.readCalls, 2);
  });

  for (final destination in AppBottomNavDestination.values.skip(1)) {
    testWidgets('selects the ${destination.name} tab', (tester) async {
      _setViewport(tester);
      await tester.pumpWidget(_harness());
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

  testWidgets('keeps Synastry cache when switching away and back', (
    tester,
  ) async {
    _setViewport(tester);
    final repository = _HomeSynastryRepository();
    await tester.pumpWidget(_harness(synastryRepository: repository));
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(AppBottomNavKey.tab(AppBottomNavDestination.synastry.name)),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(SynastryKey.profile('p1')), findsOneWidget);
    expect(repository.getProfilesCalls, 1);

    await tester.tap(
      find.byKey(AppBottomNavKey.tab(AppBottomNavDestination.home.name)),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(AppBottomNavKey.tab(AppBottomNavDestination.synastry.name)),
    );
    await tester.pump();

    expect(find.byKey(SynastryKey.profile('p1')), findsOneWidget);
    expect(repository.getProfilesCalls, 1);
  });

  testWidgets(
    'journal tap selects immediately but never loads content before PIN',
    (tester) async {
      _setViewport(tester);
      final repository = _UnlockedJournalRepository();
      await tester.pumpWidget(
        _harness(
          journalRepository: repository,
          user: const UserEntity(
            id: 'journal-user',
            isNewUser: false,
            hasCompletedOnboarding: true,
            language: 'en',
            hasJournalPin: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(AppBottomNavKey.tab(AppBottomNavDestination.journal.name)),
      );
      await tester.pump();

      expect(
        tester.widget<PageView>(find.byKey(HomeKey.content)).controller!.page,
        closeTo(AppBottomNavDestination.journal.index, 0.01),
      );
      expect(find.byKey(NavJournalKey.shellLoading), findsOneWidget);
      expect(find.byKey(NavJournalKey.listScreen), findsNothing);
      expect(repository.getEntriesCalls, 0);
      await tester.pump();
      expect(repository.getPinStatusCalls, 0);
      final pinScreen = find.byKey(NavJournalKey.pinScreen);
      expect(pinScreen, findsOneWidget);
      await tester.pump(const Duration(milliseconds: 100));
      final pinTopLeft = tester.getTopLeft(pinScreen);
      expect(pinTopLeft.dx, greaterThan(0));
      expect(pinTopLeft.dy, 0);
      expect(find.byKey(NavJournalKey.pinKeypad), findsOneWidget);
      expect(find.byKey(NavJournalKey.listScreen), findsNothing);
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(pinScreen), Offset.zero);
      expect(tester.getSize(pinScreen), const Size(390, 844));
    },
  );

  group('journal visit keepalive', () {
    testWidgets('an authorized foreground visit renews the lease on a timer', (
      tester,
    ) async {
      // The server drops a lease after 60 idle minutes and browsing does not
      // renew it, so a visit the user never left would be refused mid-read
      // without this timer.
      _setViewport(tester);
      final repository = _UnlockedJournalRepository();
      await tester.pumpWidget(_harness(journalRepository: repository));
      await _authorizeJournalVisit(tester);

      expect(repository.keepaliveCalls, 0, reason: 'nothing is due yet');

      await tester.pump(AppConstants.journalKeepaliveInterval);
      expect(repository.keepaliveCalls, 1);

      await tester.pump(AppConstants.journalKeepaliveInterval);
      expect(repository.keepaliveCalls, 2);
    });

    testWidgets('leaving the tab stops the renewals', (tester) async {
      _setViewport(tester);
      final repository = _UnlockedJournalRepository();
      await tester.pumpWidget(_harness(journalRepository: repository));
      await _authorizeJournalVisit(tester);

      await tester.pump(AppConstants.journalKeepaliveInterval);
      expect(repository.keepaliveCalls, 1);

      await tester.tap(
        find.byKey(AppBottomNavKey.tab(AppBottomNavDestination.home.name)),
      );
      await tester.pump();

      // The visit is over and its lease was locked; renewing now would revive
      // access the user just gave up.
      await tester.pump(AppConstants.journalKeepaliveInterval * 3);
      expect(repository.keepaliveCalls, 1);
    });

    testWidgets('a refused renewal stops renewing and withholds content', (
      tester,
    ) async {
      _setViewport(tester);
      final repository = _UnlockedJournalRepository();
      await tester.pumpWidget(_harness(journalRepository: repository));
      await _authorizeJournalVisit(tester);

      // The lease died server-side mid-visit — a revoked session, or the 60
      // minutes elapsed against a clock this client cannot see.
      repository.failKeepalive = true;
      await tester.pump(AppConstants.journalKeepaliveInterval);
      for (var frame = 0; frame < 5; frame++) {
        await tester.pump(const Duration(milliseconds: 32));
      }

      expect(repository.keepaliveCalls, 1);
      // The visit is re-gated: the PIN popup is back and the content it had
      // already loaded is kept mounted but withheld behind the blur's pointer
      // and semantics barriers, rather than being torn down.
      expect(find.byKey(NavJournalKey.pinScreen), findsOneWidget);
      expect(find.byType(IgnorePointer), findsAtLeastNWidgets(1));
      expect(find.byType(ExcludeSemantics), findsAtLeastNWidgets(1));

      // Retrying a dead lease cannot revive it; each attempt would only
      // re-assert an authorization the server already refused.
      await tester.pump(AppConstants.journalKeepaliveInterval * 3);
      expect(repository.keepaliveCalls, 1);
    });
  });

  testWidgets('Routes.journalTab opens Home on the Journal tab', (
    tester,
  ) async {
    // What a practice-reminder notification deep-links to. Journal is a tab,
    // not a screen, so the assertion is which page the shell lands on — a
    // route constant matching proves nothing on its own.
    _setViewport(tester);
    await tester.pumpWidget(
      _harness(initialIndex: AppBottomNavDestination.journal.index),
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
    await tester.pumpWidget(_harness());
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
    _setViewport(tester);
    // The Home tab temporarily shows only the transit orbit mockup, so the
    // journey starts from HomeScreen routed on its own.
    await tester.pumpWidget(
      _routedHarness(
        _rectificationRouter(FakeRectificationRepository()),
        transitRepository: FakeTransitRepository(),
        user: _lifeMapUser,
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

/// Enters the journal tab and satisfies the PIN popup, leaving an authorized
/// visit on screen with its keepalive running.
Future<void> _authorizeJournalVisit(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.tap(
    find.byKey(AppBottomNavKey.tab(AppBottomNavDestination.journal.name)),
  );
  for (var frame = 0; frame < 10; frame++) {
    await tester.pump(const Duration(milliseconds: 32));
  }

  for (final digit in [1, 2, 3, 4, 5, 6]) {
    await tester.tap(find.byKey(NavJournalKey.pinDigit(digit)));
    await tester.pump();
  }
  for (var frame = 0; frame < 20; frame++) {
    await tester.pump(const Duration(milliseconds: 32));
  }

  expect(
    find.byKey(NavJournalKey.listScreen),
    findsOneWidget,
    reason: 'the visit must be authorized before keepalive can be asserted',
  );
}

/// Matches the harness `designSize`; the 800x600 test default is shorter than
/// the phone layout and overflows the ask tab.
void _setViewport(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Stands in for `app_router.dart`'s Home composition boundary: this is where
/// the shell's dependencies are resolved, so nothing inside the widget tree
/// reaches for the container and no test has to mutate it.
Widget _harness({
  int initialIndex = 0,
  int unreadCount = 0,
  UserEntity? user,
  TestAuthBloc? authBloc,
  IInterpretationRepository? interpretationRepository,
  IJournalRepository? journalRepository,
  INotificationRepository? notificationRepository,
  INotificationPermissionManager? notificationPermissionManager,
  IRectificationRepository? rectificationRepository,
  ITransitRepository? transitRepository,
  ISynastryRepository? synastryRepository,
}) {
  final resolvedAuthBloc =
      authBloc ?? (user == null ? TestAuthBloc() : TestAuthBloc(user: user));
  final child = HomePageView(
    initialIndex: initialIndex,
    dependencies: homeDependenciesFixture(
      journalRepository: journalRepository ?? _UnlockedJournalRepository(),
      interpretationRepository:
          interpretationRepository ?? _NoReadingInterpretationRepository(),
      notificationRepository:
          notificationRepository ?? _EmptyNotificationRepository(unreadCount),
      notificationPermissionManager: notificationPermissionManager,
      rectificationRepository: rectificationRepository,
      transitRepository: transitRepository,
      synastryRepository: synastryRepository,
    ),
  );

  return ScreenUtilPlusInit(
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
          create: (_) => resolvedAuthBloc,
          // The profile tab listens to the language bloc, so every tab that the
          // page view can reach needs it in scope.
          child: BlocProvider<AppLanguageBloc>(
            create: (_) => testAppLanguageBloc(),
            child: BlocProvider<NotificationBadgeCubit>(
              create: (_) => NotificationBadgeCubit(
                notificationRepository ??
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
                      journalRepository ?? _UnlockedJournalRepository(),
                      _UnusedSocialAuthService(),
                      resolvedAuthBloc,
                      FakeAnalyticsService(),
                    ),
                  ),
                  BlocProvider<JournalListBloc>(
                    create: (_) =>
                        JournalListBloc(_UnlockedJournalRepository()),
                  ),
                ],
                child: child,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Stand-ins for the CTA's four destinations, so each can be asserted
/// without composing that flow's blocs.
/// A reader in Life Map access mode, who gets the Life Map sections.
const _lifeMapUser = UserEntity(
  id: 'life-map-user',
  isNewUser: false,
  hasCompletedOnboarding: true,
  language: 'en',
  accessMode: AccessMode.lifeMap,
  mode: AstrologyMode.western,
);

const _rectificationIntroKey = ValueKey<String>('test.rectificationIntro');
const _rectificationSwapKey = ValueKey<String>('test.rectificationSwap');
const _paywallKey = ValueKey<String>('test.paywall');

/// Home plus every destination the rectification CTA can reach.
GoRouter _rectificationRouter(
  IRectificationRepository rectificationRepository,
) => GoRouter(
  // The quota refusal surfaces as a toast, which inserts into the root
  // navigator's overlay — so this router has to own that key.
  navigatorKey: rootNavigatorKey,
  initialLocation: '/home',
  routes: [
    GoRoute(
      path: '/home',
      builder: (context, state) => Scaffold(
        body: _testHomeScreen(
          _NoReadingInterpretationRepository(),
          rectificationRepository,
        ),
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

const _notificationsScreenKey = ValueKey<String>('test.notificationsScreen');

/// Home plus the real notification-center route, for the bell's own
/// navigate-and-reload behavior.
GoRouter _notificationRouter(
  IRectificationRepository rectificationRepository,
) => GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: '/home',
  routes: [
    GoRoute(
      path: '/home',
      builder: (context, state) => Scaffold(
        body: _testHomeScreen(
          _NoReadingInterpretationRepository(),
          rectificationRepository,
        ),
      ),
    ),
    GoRoute(
      path: Routes.notifications,
      builder: (context, state) => const Scaffold(key: _notificationsScreenKey),
    ),
  ],
);

Widget _testHomeScreen(
  IInterpretationRepository repository,
  IRectificationRepository rectificationRepository,
) {
  final blocs = {
    for (final domain in InterpretationDomain.values)
      domain: InterpretationDeepDiveBloc(
        repository,
        domain,
        const NoopAnalyticsService(),
      ),
  };

  return HomeScreen(
    deepDiveBlocs: blocs,
    currentDomainNotifider: ValueNotifier(InterpretationDomain.summary),
    // This harness stands in for the route composition boundary, so it is
    // where the CTA's cubit is resolved — the widget no longer does it.
    createRectificationEntry: () =>
        RectificationEntryCubit(rectificationRepository),
    createLifeMapChart: () => LifeMapChartBloc(FakeLifeMapChartRepository()),
  );
}

/// Routed variant of [_harness] for the tabs that navigate away from Home.
Widget _routedHarness(
  GoRouter router, {
  required ITransitRepository transitRepository,
  PaymentPlan plan = PaymentPlan.pro,
  INotificationRepository? notificationRepository,
  UserEntity? user,
}) => ScreenUtilPlusInit(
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
      create: (_) {
        final paymentState = PaymentStateSnapshotEntity(
          entitlement: PaymentEntitlementEntity(plan: plan),
        );
        return user == null
            ? TestAuthBloc(paymentState: paymentState)
            : TestAuthBloc(user: user, paymentState: paymentState);
      },
      child: BlocProvider<HomeTransitBloc>(
        create: (_) =>
            HomeTransitBloc(transitRepository)
              ..add(const HomeTransitEvent.started(AstrologyMode.western)),
        child: BlocProvider<NotificationBadgeCubit>(
          create: (_) => NotificationBadgeCubit(
            notificationRepository ?? _EmptyNotificationRepository(0),
          )..load(),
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

final class _AccessModeInterpretationRepository
    implements IInterpretationRepository {
  final requestedAccessModes = <AccessMode?>[];

  @override
  Future<Interpretation> getDeepDive({
    required InterpretationDomain domain,
    required UserEntity user,
  }) => throw UnimplementedError();

  @override
  Stream<InterpretationStreamEvent> streamDeepDive({
    required InterpretationDomain domain,
    required UserEntity user,
  }) {
    requestedAccessModes.add(user.accessMode);
    if (user.accessMode != AccessMode.lifeMap) {
      return Stream<InterpretationStreamEvent>.error(
        const AppFailure(AppFailureReason.unknown),
      );
    }

    return Stream<InterpretationStreamEvent>.fromIterable([
      InterpretationDoneStreamEvent(
        sequence: 1,
        interpretation: Interpretation(
          domain: domain,
          timeScope: InterpretationTimeScope.day,
          scopeDate: DateTime(2026, 9, 28),
          mode: AstrologyMode.western,
          interpretationStyle: ReadingVoiceEnum.beginnerFriendly,
          interpretationLength: ReadingDepthEnum.brief,
          content: 'Life Map reading',
          generatedAt: DateTime(2026, 9, 28),
        ),
      ),
    ]);
  }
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

/// Counts every [getUnreadCount] call, so a test can assert the badge was
/// reloaded — not just that it loaded once at shell creation.
final class _CountingNotificationRepository
    with NoopDeviceTokenRegistration
    implements INotificationRepository {
  _CountingNotificationRepository(this._unreadCount);

  final int _unreadCount;
  int callCount = 0;

  @override
  Future<int> getUnreadCount() async {
    callCount++;
    return _unreadCount;
  }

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
  /// Makes the next lease renewal fail the way an expired/revoked lease does.
  bool failKeepalive = false;

  @override
  void clearLease() {}

  @override
  Future<DateTime> keepalive() async {
    keepaliveCalls++;
    if (failKeepalive) {
      throw const AppFailure(AppFailureReason.journalUnlockRequired);
    }
    return DateTime.now().toUtc();
  }

  @override
  Future<void> lock() async => lockCalls++;

  int getEntriesCalls = 0;
  int getPinStatusCalls = 0;
  int keepaliveCalls = 0;
  int lockCalls = 0;

  @override
  Future<JournalEntryPage> getEntries({
    int page = 1,
    int limit = IJournalRepository.defaultPageSize,
    String? day,
  }) async {
    getEntriesCalls++;
    return const JournalEntryPage(
      entries: [],
      page: 1,
      limit: 20,
      total: 0,
      totalPages: 0,
      hasNextPage: false,
      hasPrevPage: false,
    );
  }

  @override
  Future<List<JournalCalendarDay>> getCalendarMonth(String month) async => [];

  @override
  Future<void> setPin({required String pin, required String confirmPin}) =>
      throw UnimplementedError();

  @override
  Future<void> unlock({required String pin}) async {}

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
  Future<JournalPinStatus> getPinStatus() async {
    getPinStatusCalls++;
    return const JournalPinStatus(set: true, unlocked: true);
  }

  @override
  Future<String> reauthenticatePin({
    required SocialAuthProvider provider,
    required String idToken,
  }) {
    // TODO: implement reauthenticatePin
    throw UnimplementedError();
  }
}

/// Satisfies [SynastryWorkflowBloc]'s constructor. Its `started` event loads
/// profiles and a wallet; both resolve empty so the bloc settles instead of
/// throwing past its `on AppFailure` guard.

/// Satisfies [AddressSearchBloc]'s constructor; the field is never edited here.

final class _UnusedSocialAuthService implements ISocialAuthService {
  @override
  Future<SocialSignInResult> signIn(SocialAuthProvider provider) =>
      throw UnimplementedError();

  @override
  Future<void> signOut() => throw UnimplementedError();
}

final class _FakeNotificationPermissionManager
    implements INotificationPermissionManager {
  int readCalls = 0;

  @override
  Future<NotificationPermissionState> getNotificationPermission() async {
    readCalls++;
    return NotificationPermissionState.authorized;
  }

  @override
  Future<NotificationPermissionState> requestNotificationPermission() async =>
      NotificationPermissionState.authorized;

  @override
  Future<void> openNotificationSettings() async {}
}

/// Satisfies [UserProfileBloc]'s constructor. `fetchMe` resolves rather than
/// throwing — the profile tab legitimately loads a profile when mounted, and an
/// `UnimplementedError` escapes the BLoC's `on AppFailure` guard and fails
/// the test. This suite asserts nothing about the profile's contents.

/// Supplies one saved partner and its completed reading for the Home tab cache
/// lifetime test.
final class _HomeSynastryRepository implements ISynastryRepository {
  int getProfilesCalls = 0;

  @override
  Future<List<SynastryProfile>> getProfiles() async {
    getProfilesCalls++;
    return [
      SynastryProfile(
        id: 'p1',
        name: 'Anjali',
        birthDate: '1992-04-18',
        birthTime: '07:30:00',
        birthCity: 'Hanoi',
        timezone: 'Asia/Ho_Chi_Minh',
        latitude: 21.0285,
        longitude: 105.8542,
        gender: SynastryProfileGender.female,
        status: SynastryProfileStatus.active,
        createdAt: DateTime.utc(2026, 9, 23),
      ),
    ];
  }

  @override
  Future<SynastryWallet> getWallet() async => const SynastryWallet(
    turnsRemaining: 1,
    turnGrant: 1,
    profilesUsed: 1,
    profileCap: 1,
    tier: SynastryTier.free,
    canCreateProfile: false,
    contentLocked: false,
  );

  @override
  Future<SynastryTurnPage> getTurns({int page = 1, int limit = 20}) async =>
      SynastryTurnPage(
        turns: [
          SynastryTurn(
            id: 't1',
            profileId: 'p1',
            relationshipIntent: SynastryRelationshipIntent.love,
            astrologyMode: AstrologyMode.western,
            dashaWindowPreset: SynastryWindowPreset.threeYears,
            status: SynastryTurnStatus.answeredSealed,
            createdAt: DateTime.utc(2026, 9, 23),
          ),
        ],
        hasNextPage: false,
      );

  @override
  Future<SynastryProfile> createProfile(CreateSynastryProfile input) =>
      throw UnimplementedError();

  @override
  Future<SynastryTurn> getTurn(String turnId) => throw UnimplementedError();

  @override
  Future<SynastryTurn> openTurn(String turnId) => throw UnimplementedError();

  @override
  Stream<SynastryStreamEvent> streamTurn(String turnId, {int after = 0}) =>
      throw UnimplementedError();

  @override
  Future<SynastryTurn> submitTurn({
    required String profileId,
    required SynastryRelationshipIntent relationshipIntent,
    AstrologyMode astrologyMode = AstrologyMode.western,
    SynastryWindowPreset windowPreset = SynastryWindowPreset.threeYears,
  }) => throw UnimplementedError();
}
