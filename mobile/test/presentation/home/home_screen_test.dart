import 'dart:async';

import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:flutter/material.dart';
import 'package:astara/domain/astrology/entities/partner_chart_result.dart';

import '../../support/fake_lifemap_chart_repository.dart';
import '../../support/chart_life_period_fixtures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/router/app_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/common/widgets/bottom_nav/app_bottom_nav.dart';
import 'package:astara/common/widgets/keys/app_bottom_nav_key.dart';
import 'package:astara/common/widgets/keys/app_bar_wrapper_key.dart';
import 'package:astara/common/widgets/keys/app_streaming_markdown_v2_key.dart';
import 'package:astara/core/auth/i_social_auth_service.dart';
import 'package:astara/core/bloc/app_language/app_language_bloc.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/domain/auth/entities/social_auth_provider.dart';
import 'package:astara/presentation/onboarding/bloc/address_search_bloc/address_search_bloc.dart';
import 'package:astara/presentation/synastry/bloc/synastry_workflow_bloc.dart';
import 'package:astara/core/constants/app_constants.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/auth/entities/access_mode.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/journal/entities/journal_pin_status.dart';
import 'package:astara/domain/interpretation/entities/interpretation.dart';
import 'package:astara/domain/interpretation/entities/interpretation_stream_event.dart';
import 'package:astara/domain/interpretation/entities/interpretation_time_scope.dart';
import 'package:astara/domain/interpretation/i_interpretation_repository.dart';
import 'package:astara/domain/auth/entities/interpretation_preferences.dart';
import 'package:astara/domain/onboarding/entities/onboarding_options.dart';
import 'package:astara/domain/rectification/i_rectification_repository.dart';
import 'package:astara/domain/transit/entities/upcoming_transit_timing.dart';
import 'package:astara/domain/transit/i_transit_repository.dart';
import 'package:astara/domain/conversation/entities/conversation_accepted_seed.dart';
import 'package:astara/domain/conversation/entities/conversation_cache_entry.dart';
import 'package:astara/domain/conversation/entities/conversation_page.dart';
import 'package:astara/domain/conversation/entities/conversation_summary.dart';
import 'package:astara/domain/conversation/entities/create_conversation_input.dart';
import 'package:astara/domain/conversation/entities/send_message_result.dart';
import 'package:astara/domain/conversation/i_conversation_cache.dart';
import 'package:astara/domain/conversation/i_conversation_repository.dart';
import 'package:astara/domain/journal/entities/journal_calendar_day.dart';
import 'package:astara/domain/journal/entities/journal_entry.dart';
import 'package:astara/domain/journal/entities/journal_entry_page.dart';
import 'package:astara/domain/journal/i_journal_repository.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:astara/domain/notification/entities/notification_page_entity.dart';
import 'package:astara/domain/notification/entities/notification_permission_state.dart';
import 'package:astara/domain/notification/i_notification_permission_manager.dart';
import 'package:astara/domain/notification/i_notification_repository.dart';
import 'package:astara/domain/synastry/entities/synastry_profile.dart';
import 'package:astara/domain/synastry/entities/synastry_stream_event.dart';
import 'package:astara/domain/synastry/entities/synastry_turn.dart';
import 'package:astara/domain/synastry/entities/synastry_turn_page.dart';
import 'package:astara/domain/synastry/entities/synastry_wallet.dart';
import 'package:astara/domain/synastry/i_synastry_repository.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/presentation/nav_conversation/conversation_list/bloc/conversation_list_bloc.dart';
import 'package:astara/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';
import 'package:astara/presentation/home_page_view.dart';
import 'package:astara/presentation/nav_home/cubit/home_upcoming_transits_cubit.dart';
import 'package:astara/presentation/nav_calendar/cubit/calendar_view_cubit.dart';
import 'package:astara/presentation/nav_calendar/keys/calendar_key.dart';
import 'package:astara/presentation/nav_chart/keys/chart_key.dart';
import 'package:astara/presentation/nav_home/home_transit_orbit_screen.dart';
import 'package:astara/presentation/nav_home/widgets/home_header.dart';
import 'package:astara/presentation/nav_home/keys/home_key.dart';
import 'package:astara/presentation/nav_journal/bloc/journal_gate_bloc.dart';
import 'package:astara/presentation/nav_journal/journal_list/bloc/journal_list_bloc.dart';
import 'package:astara/presentation/nav_journal/keys/nav_journal_key.dart';
import 'package:astara/presentation/notification/cubit/notification_badge_cubit.dart';
import 'package:astara/presentation/synastry/keys/synastry_key.dart';
import 'package:astara_markdown/astara_markdown.dart';

import '../../support/test_auth_bloc.dart';
import '../../support/conversation_repository_test_stubs.dart';
import '../../support/home_dependencies_fixture.dart';
import '../../support/fake_transit_repository.dart';
import '../../support/fake_upcoming_transit_cache.dart';
import '../../support/upcoming_transit_fixtures.dart';
import '../../support/notification_repository_test_stubs.dart';
import '../../core/analytics/fake_analytics_service.dart';
import 'package:astara/core/analytics/analytics_screen.dart';
import 'package:astara/core/analytics/screen_view_tracker.dart';
import '../../visual/ui_evidence_capture.dart';
import '../../support/film_test_doubles.dart';

const _homeHeaderCaptureBoundary = ValueKey<String>('homeHeader.evidence');

void main() {
  setUpAll(loadUiEvidenceFonts);
  chartTabJourneyTests();
  lifeMapTopicSettingsJourneyTests();

  /// Upcoming Events are supplied through the Home shell's repository.
  late FakeTransitRepository transitRepository;
  late _FakeNotificationPermissionManager notificationPermissionManager;

  setUp(() {
    mockFilmPreferences();
    transitRepository = FakeTransitRepository();
    notificationPermissionManager = _FakeNotificationPermissionManager();
  });

  testWidgets('Home opens Upcoming Events and the drawer opens Birth chart', (
    tester,
  ) async {
    _setViewport(tester);
    tester.view
      ..padding = const FakeViewPadding(top: 44, bottom: 34)
      ..viewPadding = const FakeViewPadding(top: 44, bottom: 34);
    await tester.pumpWidget(
      _harness(sidebarNavigation: true, transitRepository: transitRepository),
    );
    await tester.pumpAndSettle();

    final list = find.byKey(HomeKey.upcomingList);
    final pages = tester.widget<PageView>(find.byKey(HomeKey.content));
    expect(pages.controller!.page, AppBottomNavDestination.home.index);
    expect(list, findsOneWidget);
    expect(find.byKey(AppBottomNavKey.bar), findsNothing);
    final event = find.byKey(HomeKey.upcomingEvent('upcoming-sun'));
    expect(event, findsOneWidget);
    expect(tester.getRect(list), const Rect.fromLTWH(0, 104, 390, 740));
    expect(
      tester.getRect(find.byKey(HomeKey.upcomingAsk)),
      const Rect.fromLTWH(24, 768, 342, 52),
    );
    expect(tester.getTopLeft(event).dx, 24);
    final today = tester.getRect(find.byKey(HomeKey.upcomingToday));
    expect(today.topLeft, const Offset(24, 128));
    expect(tester.getTopLeft(event).dy, today.bottom + 12);

    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        HomeKey.upcomingEvidenceBoundary,
        screen: 'home-upcoming',
        state: 'list',
        locale: 'en',
        theme: 'western',
      ),
    );

    tester.view.physicalSize = const Size(320, 568);
    await tester.pumpAndSettle();
    expect(list, findsOneWidget);
    expect(tester.takeException(), isNull);
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(HomeKey.openSidebar));
    await tester.pumpAndSettle();
    final home = find.byKey(HomeKey.sidebarDestination('home'));
    final film = find.byKey(HomeKey.sidebarDestination('film'));
    expect(tester.widget<ListTile>(home).selected, isTrue);
    expect(tester.widget<ListTile>(film).selected, isFalse);
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        HomeKey.upcomingEvidenceBoundary,
        screen: 'home-upcoming',
        state: 'home-drawer',
        locale: 'en',
        theme: 'western',
      ),
    );
    await tester.tap(film);
    await tester.pumpAndSettle();
    expect(pages.controller!.page, AppBottomNavDestination.film.index);
    expect(list.hitTestable(), findsNothing);

    await tester.tap(find.byKey(HomeKey.openSidebar));
    await tester.pumpAndSettle();
    expect(tester.widget<ListTile>(film).selected, isTrue);
    await tester.tap(home);
    await tester.pumpAndSettle();
    expect(list.hitTestable(), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('Upcoming Events show a badge only for future cards', (
    tester,
  ) async {
    _setViewport(tester);
    tester.view
      ..padding = const FakeViewPadding(top: 44, bottom: 34)
      ..viewPadding = const FakeViewPadding(top: 44, bottom: 34);
    final events = UpcomingTransitFixtures.transits;
    transitRepository.upcoming = [
      events[0].copyWith(timing: UpcomingTransitTiming.future),
      events[1].copyWith(timing: UpcomingTransitTiming.ongoing),
      events[2].copyWith(timing: UpcomingTransitTiming.justHappened),
      events[3].copyWith(timing: UpcomingTransitTiming.unknown),
    ];
    await tester.pumpWidget(
      _harness(sidebarNavigation: true, transitRepository: transitRepository),
    );
    await tester.pumpAndSettle();

    final badge = find.byKey(HomeKey.upcomingEventBadge(events[0].id));
    expect(badge, findsOneWidget);
    expect(tester.widget<Text>(badge).data, 'Upcoming');
    for (final event in transitRepository.upcoming.skip(1)) {
      expect(find.byKey(HomeKey.upcomingEvent(event.id)), findsOneWidget);
      expect(find.byKey(HomeKey.upcomingEventBadge(event.id)), findsNothing);
    }

    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        HomeKey.upcomingEvidenceBoundary,
        screen: 'home-upcoming',
        state: 'after-mixed-timing',
        locale: 'en',
        theme: 'western',
      ),
    );

    tester.view.physicalSize = const Size(320, 568);
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    expect(badge.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        HomeKey.upcomingEvidenceBoundary,
        screen: 'home-upcoming',
        state: 'after-mixed-timing-large-text',
        locale: 'en',
        theme: 'western',
      ),
    );
  });

  testWidgets('Vietnamese Upcoming Events and sidebar keep The Priest', (
    tester,
  ) async {
    _setViewport(tester);
    await tester.pumpWidget(
      _harness(
        sidebarNavigation: true,
        locale: const Locale('vi'),
        transitRepository: transitRepository,
      ),
    );
    await tester.pumpAndSettle();
    final badge = find.byKey(HomeKey.upcomingEventBadge('upcoming-sun'));
    expect(tester.widget<Text>(badge).data, 'Sắp tới');
    final ask = find.byKey(HomeKey.upcomingAsk);
    final label = AppLocalizations.of(tester.element(ask))!.homeChatWithPriest;
    expect(label, 'Trò chuyện với The Priest');
    expect(ask.hitTestable(), findsOneWidget);
    if (const bool.fromEnvironment('CAPTURE_UI_EVIDENCE')) {
      await tester.runAsync(
        () => captureUiEvidence(
          tester,
          HomeKey.upcomingEvidenceBoundary,
          screen: 'home-upcoming',
          state: 'priest-name',
          locale: 'vi',
          theme: 'western',
        ),
      );
    }

    await tester.tap(find.byKey(HomeKey.openSidebar));
    await tester.pumpAndSettle();
    final sidebarAsk = tester.widget<ListTile>(
      find.byKey(HomeKey.sidebarDestination('ask')),
    );
    expect((sidebarAsk.title! as Text).data, label);
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        HomeKey.upcomingEvidenceBoundary,
        screen: 'home-sidebar',
        state: 'priest-name',
        locale: 'vi',
        theme: 'western',
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Upcoming Events retries a failed load and keeps Ask reachable', (
    tester,
  ) async {
    _setViewport(tester);
    transitRepository.upcomingFailure = const AppFailure(
      AppFailureReason.network,
    );
    await tester.pumpWidget(
      _harness(sidebarNavigation: true, transitRepository: transitRepository),
    );
    await tester.pumpAndSettle();

    final retry = find.byKey(HomeKey.upcomingRetry);
    expect(retry, findsOneWidget);
    transitRepository.upcomingFailure = null;
    transitRepository.upcoming = [];
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(retry, findsNothing);
    final status = find.byKey(HomeKey.upcomingStatus);
    expect(
      tester.widget<Text>(status).data,
      AppLocalizations.of(tester.element(status))!.homeUpcomingTransitsEmpty,
    );
    final ask = find.byKey(HomeKey.upcomingAsk);
    expect(ask.hitTestable(), findsOneWidget);
    await tester.tap(ask);
    await tester.pumpAndSettle();
    expect(
      tester.widget<PageView>(find.byKey(HomeKey.content)).controller!.page,
      AppBottomNavDestination.ask.index,
    );
  });

  testWidgets('shows Home immediately while the initial transit data loads', (
    tester,
  ) async {
    _setViewport(tester);
    final pending = Completer<void>();
    transitRepository.pendingUpcoming = pending.future;
    await tester.pumpWidget(_harness(transitRepository: transitRepository));
    await tester.pump();
    expect(find.byKey(HomeKey.screen), findsOneWidget);
    expect(find.byKey(HomeKey.transitOrbitLoading), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        HomeKey.upcomingEvidenceBoundary,
        screen: 'home',
        state: 'initial-transit-loading-without-splash',
        locale: 'en',
        theme: 'western',
      ),
    );
    pending.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(HomeKey.screen), findsOneWidget);
  });

  testWidgets('analytics reports only selected tabs and Calendar sub-tab', (
    tester,
  ) async {
    _setViewport(tester);
    final analytics = FakeAnalyticsService();
    final tracking = ScreenViewTracker(analytics, resolveScreen: (_) => null);
    await tester.pumpWidget(_harness(screenTracking: tracking));
    await tester.pumpAndSettle();
    expect(analytics.screens, [AnalyticsScreen.home]);
    for (final destination
        in AppBottomNavDestination.values
            .skip(1)
            .where(
              (destination) => destination != AppBottomNavDestination.film,
            )) {
      await tester.tap(find.byKey(AppBottomNavKey.tab(destination.name)));
      await tester.pumpAndSettle();
    }
    expect(analytics.screens, [
      AnalyticsScreen.home,
      AnalyticsScreen.calendar,
      AnalyticsScreen.ask,
      AnalyticsScreen.chart,
      AnalyticsScreen.profile,
    ]);
    await tester.tap(find.byKey(AppBottomNavKey.tab('profile')));
    await tester.pumpAndSettle();
    expect(analytics.screens, hasLength(5));
    await tester.tap(find.byKey(AppBottomNavKey.tab('calendar')));
    await tester.pumpAndSettle();
    await _authorizeJournalVisit(tester);
    expect(analytics.screens.last, AnalyticsScreen.journalList);
    await tester.tap(find.byKey(CalendarKey.personalizedTab));
    await tester.pumpAndSettle();
    expect(analytics.screens.last, AnalyticsScreen.calendar);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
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

  testWidgets('keeps date-only birth details when time is missing', (
    tester,
  ) async {
    _setViewport(tester);
    final badge = NotificationBadgeCubit(_EmptyNotificationRepository(0));
    addTearDown(badge.close);

    Future<void> pumpHeader(UserEntity user) async {
      await tester.pumpWidget(
        ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (context, _) => MaterialApp(
            theme: AppTheme.western,
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: RepaintBoundary(
              key: _homeHeaderCaptureBoundary,
              child: Scaffold(
                backgroundColor: Colors.black,
                body: BlocProvider.value(
                  value: badge,
                  child: HomeHeader(user: user, onNotificationTap: () {}),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    final birthDate = DateTime(1992, 4, 18);
    final userWithoutTime = UserEntity(
      id: 'header-user',
      isNewUser: false,
      hasCompletedOnboarding: true,
      language: 'en',
      accessMode: AccessMode.journal,
      birthDate: birthDate,
    );
    await pumpHeader(userWithoutTime);
    expect(
      tester.widget<Text>(find.byKey(AppBarWrapperKey.description)).data,
      'April, 18 1992',
    );

    await pumpHeader(userWithoutTime.copyWith(birthHour: 9, birthMinute: 30));
    expect(
      tester.widget<Text>(find.byKey(AppBarWrapperKey.description)).data,
      'April, 18 1992 - 09:30 AM',
    );
    await captureUiEvidence(
      tester,
      _homeHeaderCaptureBoundary,
      screen: 'home-header',
      state: 'birth-time-am-pm',
      locale: 'en',
      theme: 'western',
    );
  });

  testWidgets('clips the changing Home backdrop to its own page', (
    tester,
  ) async {
    _setViewport(tester);
    tester.view
      ..viewPadding = const FakeViewPadding(top: 44)
      ..padding = const FakeViewPadding(top: 44);
    await tester.pumpWidget(_harness(transitRepository: transitRepository));
    await tester.pumpAndSettle();

    final viewportSize = tester.getSize(find.byKey(HomeKey.content));
    final backdropClip = find.byKey(HomeKey.transitOrbitBackdropClip);
    expect(backdropClip, findsOneWidget);
    expect(
      tester.getRect(backdropClip),
      Rect.fromLTWH(0, 0, viewportSize.width, 844),
      reason: 'the Home sky reaches the status bar but ends at its page edges',
    );
    expect(
      tester.getTopLeft(find.byKey(HomeKey.content)).dy,
      44,
      reason: 'the page viewport remains below the status bar',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('the Chart tab shows a Life Map reader their life cycles', (
    tester,
  ) async {
    _setViewport(tester);
    await tester.pumpWidget(_harness(user: _lifeMapUser));
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(AppBottomNavKey.tab(AppBottomNavDestination.chart.name)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byKey(ChartKey.cyclesSection), findsOneWidget);
    expect(find.byKey(ChartKey.lifeMapAction), findsOneWidget);
    expect(find.byKey(ChartKey.lifeMapTable), findsNothing);
    expect(find.byKey(ChartKey.rectificationCard), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows only the upcoming transit orbit on the Home tab', (
    tester,
  ) async {
    _setViewport(tester);
    await tester.pumpWidget(_harness(user: _lifeMapUser));
    await tester.pumpAndSettle();

    final focused = UpcomingTransitFixtures.transits.first;
    expect(find.byKey(HomeKey.transitOrbit), findsOneWidget);
    expect(find.byKey(HomeKey.transitOrbitBackdrop), findsOneWidget);
    expect(
      find.byKey(HomeKey.transitOrbitViewDetail(focused.id)),
      findsOneWidget,
    );
    expect(find.byKey(HomeKey.transitOverviewBanner), findsNothing);
    expect(find.byKey(ChartKey.rectificationCard), findsNothing);
    expect(
      find.byKey(ChartKey.lifeMapSection),
      findsNothing,
      reason: 'a Life Map reader finds their chart on the Chart tab',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('reloads upcoming transits when the app locale changes', (
    tester,
  ) async {
    _setViewport(tester);
    final authBloc = TestAuthBloc(user: _lifeMapUser);
    await tester.pumpWidget(
      _harness(authBloc: authBloc, transitRepository: transitRepository),
    );
    await tester.pumpAndSettle();
    expect(transitRepository.upcomingCallCount, 1);
    transitRepository.upcoming = [
      UpcomingTransitFixtures.transits.last.copyWith(
        title: 'Vận trình tiếng Việt',
      ),
    ];
    await tester.pumpWidget(
      _harness(
        authBloc: authBloc,
        transitRepository: transitRepository,
        locale: const Locale('vi'),
      ),
    );
    await tester.pumpAndSettle();
    expect(transitRepository.upcomingCallCount, 2);
    expect(
      tester
          .widget<Text>(
            find.byKey(
              HomeKey.transitOrbitSectionTitle(
                UpcomingTransitFixtures.transits.last.id,
              ),
            ),
          )
          .data,
      'Vận trình tiếng Việt',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('reloads the upcoming transits when the astrology mode changes', (
    tester,
  ) async {
    _setViewport(tester);
    final authBloc = TestAuthBloc(user: _lifeMapUser);
    await tester.pumpWidget(
      _harness(authBloc: authBloc, transitRepository: transitRepository),
    );
    await tester.pumpAndSettle();
    expect(transitRepository.upcomingCallCount, 1);

    // Other profile changes leave the transits as they are.
    authBloc.add(
      AuthEvent.userUpdated(user: _lifeMapUser.copyWith(name: 'Renamed')),
    );
    await tester.pumpAndSettle();
    expect(transitRepository.upcomingCallCount, 1);

    // The server answers in the stored mode, which the user just changed.
    transitRepository.upcoming = [UpcomingTransitFixtures.transits.last];
    authBloc.add(
      AuthEvent.userUpdated(
        user: _lifeMapUser.copyWith(name: 'Renamed', mode: AstrologyMode.vedic),
      ),
    );
    await tester.pumpAndSettle();

    expect(transitRepository.upcomingCallCount, 2);
    expect(
      find.byKey(
        HomeKey.transitOrbitViewDetail(
          UpcomingTransitFixtures.transits.last.id,
        ),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  final upcomingContextChanges = <String, UserEntity>{
    'birth date': _lifeMapUser.copyWith(birthDate: DateTime(1992, 4, 18)),
    'birth city': _lifeMapUser.copyWith(birthCity: 'Hanoi'),
    'birth timezone': _lifeMapUser.copyWith(birthTimezone: 'Asia/Bangkok'),
    'birth latitude': _lifeMapUser.copyWith(birthLatitude: 21.03),
    'birth longitude': _lifeMapUser.copyWith(birthLongitude: 105.85),
    'birth hour': _lifeMapUser.copyWith(birthHour: 10),
    'birth minute': _lifeMapUser.copyWith(birthMinute: 45),
    'birth time knowledge': _lifeMapUser.copyWith(
      birthTimeKnowledge: BirthTimeKnowledge.unknown,
    ),
    'current timezone': _lifeMapUser.copyWith(timezone: 'Asia/Bangkok'),
  };
  for (final change in upcomingContextChanges.entries) {
    testWidgets('invalidates the orbit after a ${change.key} change', (
      tester,
    ) async {
      _setViewport(tester);
      final authBloc = TestAuthBloc(user: _lifeMapUser);
      await tester.pumpWidget(
        _harness(authBloc: authBloc, transitRepository: transitRepository),
      );
      await tester.pumpAndSettle();
      expect(transitRepository.upcomingCallCount, 1);

      final gate = Completer<void>();
      if (change.key == 'birth date') {
        await _captureUpcomingEvidence(tester, 'before-chart-context-change');
      }
      transitRepository
        ..pendingUpcoming = gate.future
        ..upcoming = [UpcomingTransitFixtures.transits.last];
      authBloc.add(AuthEvent.userUpdated(user: change.value));
      await tester.pump();
      await tester.pump();

      expect(
        find.byKey(HomeKey.transitOrbitLoading),
        findsOneWidget,
        reason: 'cards for the previous chart context must disappear',
      );
      expect(find.byKey(HomeKey.transitOrbit), findsNothing);
      expect(transitRepository.upcomingCallCount, 2);
      if (change.key == 'birth date') {
        await _captureUpcomingEvidence(
          tester,
          'chart-context-invalidated-loading',
        );
      }

      gate.complete();
      await tester.pumpAndSettle();
      expect(
        find.byKey(
          HomeKey.transitOrbitViewDetail(
            UpcomingTransitFixtures.transits.last.id,
          ),
        ),
        findsOneWidget,
      );
      if (change.key == 'birth date') {
        await _captureUpcomingEvidence(tester, 'after-chart-context-refresh');
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('defers the first upcoming request until Home is foreground', (
    tester,
  ) async {
    _setViewport(tester);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    addTearDown(() {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    });
    await tester.pumpWidget(_harness(transitRepository: transitRepository));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(transitRepository.upcomingCallCount, 0);
    expect(find.byKey(HomeKey.transitOrbit), findsNothing);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(transitRepository.upcomingCallCount, 1);
    expect(find.byKey(HomeKey.transitOrbit), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('invalidates a background context and refreshes it on resume', (
    tester,
  ) async {
    _setViewport(tester);
    final authBloc = TestAuthBloc(user: _lifeMapUser);
    await tester.pumpWidget(
      _harness(authBloc: authBloc, transitRepository: transitRepository),
    );
    await tester.pumpAndSettle();
    expect(transitRepository.upcomingCallCount, 1);
    final cubit = tester
        .element(find.byKey(HomeKey.screen))
        .read<HomeUpcomingTransitsCubit>();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    addTearDown(() {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    });

    transitRepository.upcoming = [UpcomingTransitFixtures.transits.last];
    authBloc.add(
      AuthEvent.userUpdated(
        user: _lifeMapUser.copyWith(timezone: 'Asia/Bangkok'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(transitRepository.upcomingCallCount, 1);
    expect(
      cubit.state,
      isA<HomeUpcomingTransitsLoading>(),
      reason: 'the old chart is cleared while paused frames cannot rebuild',
    );

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(transitRepository.upcomingCallCount, 2);
    expect(
      find.byKey(
        HomeKey.transitOrbitViewDetail(
          UpcomingTransitFixtures.transits.last.id,
        ),
      ),
      findsOneWidget,
    );

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(
      transitRepository.upcomingCallCount,
      2,
      reason: 'resuming before the next transition reuses the fresh result',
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

      expect(interpretationRepository.requestedAccessModes, isEmpty);

      authBloc.add(
        AuthEvent.userUpdated(
          user: journalUser.copyWith(
            accessMode: AccessMode.lifeMap,
            birthHour: 9,
            birthMinute: 30,
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      await tester.pump();

      // Only the reload is observable: the Home tab shows the transit orbit
      // instead of the Life Map reading.
      expect(interpretationRepository.requestedAccessModes, [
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
      final router = _notificationRouter();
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
      _harness(
        initialIndex: AppBottomNavDestination.profile.index,
        notificationPermissionManager: notificationPermissionManager,
      ),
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

  testWidgets('horizontal drags do not switch root destinations', (
    tester,
  ) async {
    _setViewport(tester);
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    final pages = find.byKey(HomeKey.content);
    await tester.drag(pages, const Offset(-350, 0));
    await tester.pumpAndSettle();
    expect(tester.widget<PageView>(pages).controller!.page, 0);

    await tester.tap(find.byKey(AppBottomNavKey.tab('calendar')));
    await tester.pumpAndSettle();
    await tester.drag(pages, const Offset(350, 0));
    await tester.pumpAndSettle();
    expect(
      tester.widget<PageView>(pages).controller!.page,
      AppBottomNavDestination.calendar.index.toDouble(),
    );
    expect(tester.takeException(), isNull);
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
        expect(find.byKey(ConversationComposeKey.askScreen), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('keeps Synastry cache when closing and reopening it from Chart', (
    tester,
  ) async {
    _setViewport(tester);
    final repository = _HomeSynastryRepository();
    await tester.pumpWidget(_harness(synastryRepository: repository));
    await tester.pumpAndSettle();

    Future<void> openSynastry() async {
      final card = find.byKey(ChartKey.synastryCard);
      await tester.ensureVisible(card);
      await tester.tap(card);
      await tester.pumpAndSettle();
    }

    await tester.tap(
      find.byKey(AppBottomNavKey.tab(AppBottomNavDestination.chart.name)),
    );
    await tester.pumpAndSettle();
    await openSynastry();
    expect(find.byKey(SynastryKey.profile('p1')), findsOneWidget);
    expect(repository.getProfilesCalls, 1);

    await tester.tap(find.byKey(SynastryKey.backButton));
    await tester.pumpAndSettle();
    expect(find.byKey(SynastryKey.screen), findsNothing);
    await openSynastry();

    expect(find.byKey(SynastryKey.profile('p1')), findsOneWidget);
    expect(repository.getProfilesCalls, 1);
  });

  testWidgets('the Calendar tab opens on Personalized Calendar without asking '
      'for the PIN', (tester) async {
    _setViewport(tester);
    final repository = _UnlockedJournalRepository();
    await tester.pumpWidget(_harness(journalRepository: repository));
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(AppBottomNavKey.tab(AppBottomNavDestination.calendar.name)),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(CalendarKey.personalizedView), findsOneWidget);
    expect(find.byKey(NavJournalKey.pinScreen), findsNothing);
    expect(repository.getEntriesCalls, 0);
  });

  testWidgets(
    'the Journal sub-tab selects immediately but never loads content before '
    'the PIN',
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
        find.byKey(AppBottomNavKey.tab(AppBottomNavDestination.calendar.name)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(CalendarKey.journalTab));
      await tester.pump();

      expect(find.byKey(CalendarKey.journalView), findsOneWidget);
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

    testWidgets('switching to Personalized Calendar ends the visit', (
      tester,
    ) async {
      _setViewport(tester);
      final repository = _UnlockedJournalRepository();
      await tester.pumpWidget(_harness(journalRepository: repository));
      await _authorizeJournalVisit(tester);
      final locksBefore = repository.lockCalls;

      await tester.tap(find.byKey(CalendarKey.personalizedTab));
      await tester.pump();

      // Only the Journal sub-tab is locked: leaving it locks the lease and
      // stops renewing it, though the Calendar tab itself stays open.
      expect(repository.lockCalls, locksBefore + 1);
      await tester.pump(AppConstants.journalKeepaliveInterval * 3);
      expect(repository.keepaliveCalls, 0);
      expect(find.byKey(CalendarKey.personalizedView), findsOneWidget);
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

  testWidgets('Routes.journalTab opens the Calendar on its Journal sub-tab', (
    tester,
  ) async {
    // What a practice-reminder notification deep-links to. The journal is a
    // sub-tab, not a screen, so the assertion is where the shell lands — a
    // route constant matching proves nothing on its own.
    _setViewport(tester);
    await tester.pumpWidget(
      _harness(
        initialIndex: AppBottomNavDestination.calendar.index,
        initialCalendarTab: CalendarTab.journal,
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.byKey(CalendarKey.journalView), findsOneWidget);
    expect(find.byKey(NavJournalKey.pinScreen), findsOneWidget);
    await tester.pumpAndSettle();

    expect(
      tester.widget<PageView>(find.byKey(HomeKey.content)).controller!.page,
      closeTo(AppBottomNavDestination.calendar.index, 0.01),
    );
    expect(
      find.byKey(
        HomeKey.tabBody(AppBottomNavDestination.calendar.name),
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
        0.55,
      );
    }
    expect(
      tester.widget<PageView>(find.byKey(HomeKey.content)).controller!.page,
      closeTo(destination.index, 0.01),
    );
    expect(tester.takeException(), isNull);
  });
}

/// Device journey for the Chart tab: a Life Map reader's cycles, then
/// Synastry opened from its card and closed again.
void chartTabJourneyTests() {
  testWidgets('shows life cycles and opens Synastry from Chart', (
    tester,
  ) async {
    // The Life Aspects reading keeps a waiting animation running while its
    // stream is open, so this journey pumps for bounded spans instead of
    // waiting for the frame queue to settle.
    Future<void> pumpFor(Duration span) async {
      for (var elapsed = Duration.zero; elapsed < span; elapsed += _frame) {
        await tester.pump(_frame);
      }
    }

    _setViewport(tester);
    final chartRepository = FakeLifeMapChartRepository(
      chart: WesternPartnerChartResult(lifePeriods: sampleLifePeriods()),
    )..minorPeriods = manyLifePeriods(9);
    await tester.pumpWidget(
      _harness(user: _lifeMapUser, lifeMapChartRepository: chartRepository),
    );
    await pumpFor(const Duration(milliseconds: 500));

    await tester.tap(
      find.byKey(AppBottomNavKey.tab(AppBottomNavDestination.chart.name)),
    );
    await pumpFor(const Duration(milliseconds: 800));
    expect(find.byKey(ChartKey.cyclesSection), findsOneWidget);
    final initialMinorRequests = chartRepository.minorRequests.toList();
    expect(initialMinorRequests, hasLength(1));
    await tester.tap(find.byKey(ChartKey.cycleTab('maha')));
    await pumpFor(const Duration(milliseconds: 400));
    final selectedTitle = tester
        .widget<Text>(find.byKey(ChartKey.cycleSummaryTitle))
        .data;
    await tester.tap(
      find.byKey(AppBottomNavKey.tab(AppBottomNavDestination.home.name)),
    );
    await pumpFor(const Duration(milliseconds: 800));
    await tester.tap(
      find.byKey(AppBottomNavKey.tab(AppBottomNavDestination.chart.name)),
    );
    await pumpFor(const Duration(milliseconds: 800));
    expect(
      tester.widget<Text>(find.byKey(ChartKey.cycleSummaryTitle)).data,
      selectedTitle,
    );
    expect(chartRepository.loadCallCount, 1);
    expect(chartRepository.minorRequests, initialMinorRequests);

    final card = find.byKey(ChartKey.synastryCard);
    await tester.ensureVisible(card);
    await pumpFor(const Duration(milliseconds: 300));
    await tester.tap(card);
    await pumpFor(const Duration(milliseconds: 800));
    expect(find.byKey(SynastryKey.screen), findsOneWidget);

    await tester.tap(find.byKey(SynastryKey.backButton));
    await pumpFor(const Duration(milliseconds: 800));
    expect(find.byKey(SynastryKey.screen), findsNothing);
    expect(find.byKey(ChartKey.synastryCard), findsOneWidget);
  });
}

const _frame = Duration(milliseconds: 50);

void lifeMapTopicSettingsJourneyTests() {
  testWidgets(
    'keeps the first overview when language and astrology mode change',
    (tester) async {
      _setViewport(tester);
      final authBloc = TestAuthBloc(user: _lifeMapUser);
      final repository = _AccessModeInterpretationRepository();

      Future<void> pumpChart(Locale locale) async {
        await tester.pumpWidget(
          _harness(
            initialIndex: AppBottomNavDestination.chart.index,
            authBloc: authBloc,
            interpretationRepository: repository,
            locale: locale,
          ),
        );
        await tester.pumpAndSettle();
      }

      await pumpChart(const Locale('en'));
      final reading = find.byKey(AppStreamingMarkdownV2Key.body);
      expect(
        tester.widget<AstaraMarkdown>(reading).data,
        'Life Map summary reading',
      );
      expect(repository.requestedDomains, [InterpretationDomain.summary]);

      await tester.ensureVisible(reading);
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => captureUiEvidence(
          tester,
          HomeKey.upcomingEvidenceBoundary,
          screen: 'chart-overview',
          state: 'before-settings-change',
          locale: 'en',
          theme: 'western',
        ),
      );

      authBloc.add(
        AuthEvent.userUpdated(
          user: _lifeMapUser.copyWith(mode: AstrologyMode.vedic),
        ),
      );
      await tester.pumpAndSettle();
      await pumpChart(const Locale('vi'));

      expect(repository.requestedDomains, [InterpretationDomain.summary]);
      expect(
        tester.widget<AstaraMarkdown>(reading).data,
        'Life Map summary reading',
      );

      await tester.ensureVisible(reading);
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => captureUiEvidence(
          tester,
          HomeKey.upcomingEvidenceBoundary,
          screen: 'chart-overview',
          state: 'after-settings-change-retained',
          locale: 'vi',
          theme: 'vedic',
        ),
      );

      authBloc.add(const AuthEvent.userUpdated(user: _lifeMapUser));
      await tester.pumpAndSettle();
      await pumpChart(const Locale('en'));

      expect(repository.requestedDomains, [InterpretationDomain.summary]);
      expect(
        tester.widget<AstaraMarkdown>(reading).data,
        'Life Map summary reading',
      );
      expect(tester.takeException(), isNull);
    },
  );

  for (final domain in InterpretationDomain.onboardingValues) {
    testWidgets(
      'reuses the ${domain.name} Life Map topic across language and astrology '
      'mode changes',
      (tester) async {
        _setViewport(tester);
        final user = _lifeMapUser.copyWith(interests: [domain]);
        final authBloc = TestAuthBloc(user: user);
        final repository = _AccessModeInterpretationRepository();

        Future<void> pumpChart(Locale locale) async {
          await tester.pumpWidget(
            _harness(
              initialIndex: AppBottomNavDestination.chart.index,
              authBloc: authBloc,
              interpretationRepository: repository,
              locale: locale,
            ),
          );
          await tester.pumpAndSettle();
        }

        Future<void> selectTopic(InterpretationDomain topic) async {
          final tab = find.byKey(ChartKey.lifeAspectTab(topic.name));
          await tester.ensureVisible(tab);
          await tester.tap(tab);
          await tester.pumpAndSettle();
          expect(
            tester
                .widget<AstaraMarkdown>(
                  find.byKey(AppStreamingMarkdownV2Key.body),
                )
                .data,
            'Life Map ${topic.name} reading',
          );
        }

        await pumpChart(const Locale('en'));
        await selectTopic(domain);
        expect(repository.requestedDomains, [
          InterpretationDomain.summary,
          domain,
        ]);

        authBloc.add(
          AuthEvent.userUpdated(
            user: user.copyWith(language: 'vi', mode: AstrologyMode.vedic),
          ),
        );
        await tester.pumpAndSettle();
        await pumpChart(const Locale('vi'));
        expect(repository.requestedDomains, [
          InterpretationDomain.summary,
          domain,
        ]);

        if (domain == InterpretationDomain.career) {
          await tester.ensureVisible(
            find.byKey(AppStreamingMarkdownV2Key.body),
          );
          await tester.pumpAndSettle();
          await tester.runAsync(
            () => captureUiEvidence(
              tester,
              HomeKey.upcomingEvidenceBoundary,
              screen: 'chart-career-topic',
              state: 'after-settings-change-retained',
              locale: 'vi',
              theme: 'vedic',
            ),
          );
        }

        await selectTopic(InterpretationDomain.summary);
        await selectTopic(domain);
        for (final destination in [
          AppBottomNavDestination.home,
          AppBottomNavDestination.chart,
        ]) {
          await tester.tap(find.byKey(AppBottomNavKey.tab(destination.name)));
          await tester.pumpAndSettle();
        }

        authBloc.add(AuthEvent.userUpdated(user: user));
        await tester.pumpAndSettle();
        await pumpChart(const Locale('en'));
        expect(repository.requestedDomains, [
          InterpretationDomain.summary,
          domain,
        ]);
        expect(
          tester
              .widget<AstaraMarkdown>(
                find.byKey(AppStreamingMarkdownV2Key.body),
              )
              .data,
          'Life Map ${domain.name} reading',
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
}

/// Enters the journal tab and satisfies the PIN popup, leaving an authorized
/// visit on screen with its keepalive running.
Future<void> _authorizeJournalVisit(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.tap(
    find.byKey(AppBottomNavKey.tab(AppBottomNavDestination.calendar.name)),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(CalendarKey.journalTab));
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

Future<void> _captureUpcomingEvidence(WidgetTester tester, String state) async {
  if (!const bool.fromEnvironment('CAPTURE_UI_EVIDENCE')) return;
  final context = tester.element(find.byKey(HomeKey.screen));
  final artwork = Assets.images.transitOrbit;
  await tester.runAsync(() async {
    for (final image in [
      artwork.backgroundMoon,
      artwork.backgroundPlanet,
      artwork.planetSun,
      artwork.planetKetu,
    ]) {
      await precacheImage(image.provider(), context);
    }
  });
  await tester.pump();
  await tester.runAsync(
    () => captureUiEvidence(
      tester,
      HomeKey.upcomingEvidenceBoundary,
      screen: 'home-transit-orbit',
      state: state,
      locale: 'en',
      theme: 'western',
    ),
  );
}

/// Stands in for `app_router.dart`'s Home composition boundary: this is where
/// the shell's dependencies are resolved, so nothing inside the widget tree
/// reaches for the container and no test has to mutate it.
Widget _harness({
  int? initialIndex,
  bool sidebarNavigation = false,
  Locale locale = const Locale('en'),
  CalendarTab initialCalendarTab = CalendarTab.personalized,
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
  FakeLifeMapChartRepository? lifeMapChartRepository,
  ScreenViewTracker? screenTracking,
}) {
  final resolvedAuthBloc =
      authBloc ?? (user == null ? TestAuthBloc() : TestAuthBloc(user: user));
  final child = HomePageView(
    sidebarNavigation: sidebarNavigation,
    screenTracking: screenTracking,
    initialIndex: initialIndex,
    initialCalendarTab: initialCalendarTab,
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
      lifeMapChartRepository: lifeMapChartRepository,
    ),
  );

  return ScreenUtilPlusInit(
    designSize: const Size(390, 844),
    builder: (context, _) => MaterialApp(
      // The profile tab reads strings through the global `l10n` getter, which
      // resolves off the root navigator's context.
      navigatorKey: rootNavigatorKey,
      navigatorObservers: [?screenTracking],
      theme: AppTheme.western,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: RepaintBoundary(
        key: HomeKey.upcomingEvidenceBoundary,
        child: child,
      ),
      // Above the navigator, as the ShellRoute's providers and the app's
      // AuthBloc are in production, so routes pushed from a tab (Synastry)
      // still find them.
      builder: (context, navigator) => BlocProvider<ConversationListBloc>(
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
                child: navigator!,
              ),
            ),
          ),
        ),
      ),
    ),
  );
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

const _notificationsScreenKey = ValueKey<String>('test.notificationsScreen');

/// Home plus the real notification-center route, for the bell's own
/// navigate-and-reload behavior.
GoRouter _notificationRouter() => GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: '/home',
  routes: [
    GoRoute(
      path: '/home',
      builder: (context, state) =>
          const Scaffold(body: HomeTransitOrbitScreen()),
    ),
    GoRoute(
      path: Routes.notifications,
      builder: (context, state) => const Scaffold(key: _notificationsScreenKey),
    ),
  ],
);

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
      child: BlocProvider<HomeUpcomingTransitsCubit>(
        create: (_) =>
            HomeUpcomingTransitsCubit(
              transitRepository,
              FakeUpcomingTransitCache(),
            )..load(
              ownerUserId: 'test-user',
              mode: AstrologyMode.western,
              languageCode: 'en',
            ),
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
  final requestedDomains = <InterpretationDomain>[];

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
    requestedDomains.add(domain);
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
          content: 'Life Map ${domain.name} reading',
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
