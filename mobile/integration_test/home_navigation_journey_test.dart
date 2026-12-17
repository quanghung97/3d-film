import 'package:astara/domain/astrology/entities/partner_chart_result.dart';
import 'package:astara/common/widgets/markdown/app_markdown.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/film/film_sky_ephemeris.dart';
import 'package:astara/domain/film/film_upcoming.dart';
import 'package:astara/domain/film/i_film_sky_repository.dart';
import 'package:astara/domain/film/i_film_upcoming_repository.dart';
import 'package:astara/domain/transit/entities/transit_event_topic.dart';
import 'package:astara/presentation/film/keys/film_key.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'dart:async';
import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:astara/domain/transit/entities/transit_event.dart';
import 'package:astara/domain/transit/entities/upcoming_transit_timing.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:astara/app/router/app_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/common/widgets/bottom_nav/app_bottom_nav.dart';
import 'package:astara/common/widgets/keys/app_bottom_nav_key.dart';
import 'package:astara/common/widgets/keys/app_bar_wrapper_key.dart';
import 'package:astara/core/analytics/noop_analytics_service.dart';
import 'package:astara/core/bloc/app_language/app_language_bloc.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/auth/i_social_auth_service.dart';
import 'package:astara/core/i18n/app_language_manager.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/auth/entities/social_auth_provider.dart';
import 'package:astara/domain/auth/entities/interpretation_preferences.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/journal/entities/journal_pin_status.dart';
import 'package:astara/domain/journal/i_journal_repository.dart';
import 'package:astara/domain/conversation/entities/conversation_accepted_seed.dart';
import 'package:astara/domain/conversation/entities/conversation_cache_entry.dart';
import 'package:astara/domain/conversation/entities/conversation_page.dart';
import 'package:astara/domain/conversation/entities/conversation_summary.dart';
import 'package:astara/domain/conversation/entities/create_conversation_input.dart';
import 'package:astara/domain/conversation/entities/send_message_result.dart';
import 'package:astara/domain/conversation/i_conversation_cache.dart';
import 'package:astara/domain/conversation/i_conversation_repository.dart';
import 'package:astara/domain/notification/entities/notification_page_entity.dart';
import 'package:astara/domain/notification/i_notification_repository.dart';
import 'package:astara/domain/interpretation/entities/interpretation.dart';
import 'package:astara/domain/interpretation/entities/interpretation_stream_event.dart';
import 'package:astara/domain/interpretation/i_interpretation_repository.dart';
import 'package:astara/domain/onboarding/entities/onboarding_options.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/presentation/nav_conversation/conversation_list/bloc/conversation_list_bloc.dart';
import 'package:astara/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';
import 'package:astara/presentation/nav_chart/chart_screen.dart';
import 'package:astara/presentation/nav_chart/keys/chart_key.dart';
import 'package:astara/presentation/nav_calendar/keys/calendar_key.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/home_page_view.dart';
import 'package:astara/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';
import 'package:astara/presentation/nav_journal/bloc/journal_gate_bloc.dart';
import 'package:astara/presentation/nav_journal/journal_list/bloc/journal_list_bloc.dart';
import 'package:astara/presentation/nav_home/keys/home_key.dart';
import 'package:astara/presentation/nav_home/widgets/transit_orbit/transit_orbit_hero.dart';
import 'package:astara/presentation/nav_home/bloc/interpretation_deep_dive/interpretation_deep_dive_bloc.dart';
import 'package:astara/presentation/rectification/intro/rectification_intro_screen.dart';
import 'package:astara/presentation/rectification/keys/rectification_key.dart';
import 'package:astara/presentation/rectification/bloc/rectification_entry_cubit/rectification_entry_cubit.dart';
import 'package:astara/presentation/notification/cubit/notification_badge_cubit.dart';
import 'package:astara/presentation/nav_profile/keys/nav_profile_key.dart';
import 'package:astara_markdown/astara_markdown.dart';

import '../test/presentation/nav_chart/widgets/life_aspects/chart_life_aspect_content_test.dart'
    as life_map;
import '../test/presentation/home/transit_orbit_detail_test.dart'
    show nodeDetailMotionTests;
import '../test/presentation/home/transit_detail_rahu_art_test.dart'
    show rahuSphereRasterTests;
import '../test/presentation/home/support/home_markdown_fixture.dart';
import '../test/support/markdown_contrast.dart';
import '../test/support/test_auth_bloc.dart';
import '../test/support/conversation_repository_test_stubs.dart';
import '../test/support/fake_rectification_repository.dart';
import '../test/support/fake_lifemap_chart_repository.dart';
import '../test/support/home_dependencies_fixture.dart';
import '../test/support/fake_transit_repository.dart';
import '../test/support/upcoming_transit_fixtures.dart';
import '../test/support/notification_repository_test_stubs.dart';
import '../test/core/analytics/fake_analytics_service.dart';
import 'package:astara/core/analytics/analytics_screen.dart';
import 'package:astara/core/analytics/screen_view_tracker.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  if (const bool.fromEnvironment('CAPTURE_PROFILE_LAYOUT')) {
    testWidgets('Profile renders from the sidebar and returns to Home', (
      tester,
    ) async {
      await tester.pumpWidget(
        _harness(
          sidebarNavigation: true,
          user: const UserEntity(
            id: 'profile-layout',
            isNewUser: false,
            hasCompletedOnboarding: true,
            language: 'en',
            name: 'Arjuna',
            email: 'arjuna@lifelight.ast',
            readingVoice: ReadingVoiceEnum.poeticStoryteller,
            readingLength: ReadingDepthEnum.balanced,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(HomeKey.openSidebar));
      await tester.pumpAndSettle();
      final email = find.byKey(HomeKey.sidebarAccountEmail);
      expect(email.hitTestable(), findsOneWidget);
      expect(tester.widget<Text>(email).data, 'arjuna@lifelight.ast');
      final plan = find.byKey(HomeKey.sidebarAccountPlan);
      expect(tester.widget<Text>(plan).data, 'Free (Active)');
      final stamp = DateTime.now()
          .toIso8601String()
          .substring(0, 19)
          .replaceAll(RegExp('[-:]'), '')
          .replaceFirst('T', '-');
      await binding.takeScreenshot(
        'sidebar-profile-header--after-home-entry--iphone-17e--en--western--$stamp',
      );
      await tester.tap(find.byKey(HomeKey.sidebarDestination('profile')));
      await tester.pumpAndSettle();
      expect(find.byKey(NavProfileKey.username).hitTestable(), findsOneWidget);
      final back = find.byKey(NavProfileKey.back);
      expect(back.hitTestable(), findsOneWidget);
      await binding.takeScreenshot(
        'profile--sidebar-entry--iphone-17e--en--western--$stamp',
      );
      await tester.tap(back);
      await tester.pumpAndSettle();
      expect(find.byKey(HomeKey.upcomingList).hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
    return;
  }
  testWidgets(
    'Birth chart and native Upcoming Events open the selected TSX scene',
    (tester) async {
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final events = _HomeFilmEvents();
      await tester.pumpWidget(
        _harness(
          sidebarNavigation: true,
          initialIndex: AppBottomNavDestination.film.index,
          transitRepository: FakeTransitRepository(
            upcoming: _HomeFilmEvents.list,
          ),
          filmSkyRepository: events,
          lifeMapChartRepository: FakeLifeMapChartRepository(
            chart: const VedicPartnerChartResult(
              houses: [
                VedicPartnerChartHouse(
                  house: 1,
                  sign: ZodiacSign.libra,
                  planets: [
                    VedicPartnerChartPlanet(
                      planet: AstrologyPlanet.moon,
                      sign: ZodiacSign.libra,
                      degree: '5°00′',
                    ),
                  ],
                ),
              ],
            ),
          ),

          filmUpcomingRepository: _HomeFilmDeck(events),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(HomeKey.tabBody('film')).hitTestable(), findsOneWidget);

      await tester.tap(find.byKey(HomeKey.openSidebar));
      await tester.pumpAndSettle();
      final avatar = find.byKey(HomeKey.sidebarAvatar);
      expect(avatar.hitTestable(), findsOneWidget);
      final avatarSize = tester.getSize(avatar);
      expect(avatarSize.width, closeTo(avatarSize.height, 0.01));
      final chat = tester.widget<ListTile>(
        find.byKey(HomeKey.sidebarDestination('ask')),
      );
      expect((chat.title! as Text).data, 'Chat with The Priest');
      final film = find.byKey(HomeKey.sidebarDestination('film'));
      expect(tester.widget<ListTile>(film).selected, isTrue);
      await _captureUpcomingScreen(binding, 'birth-chart-drawer');
      await tester.tap(find.byKey(HomeKey.sidebarDestination('ask')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(AppBarWrapperKey.backButton).hitTestable(),
        findsOneWidget,
      );
      expect(
        find.byKey(ConversationComposeKey.askHistory).hitTestable(),
        findsOneWidget,
      );
      await tester.tap(find.byKey(AppBarWrapperKey.backButton));
      await tester.pumpAndSettle();
      expect(find.byKey(HomeKey.tabBody('film')).hitTestable(), findsOneWidget);
      await tester.tap(find.byKey(HomeKey.openSidebar));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(HomeKey.sidebarDestination('home')));
      await tester.pumpAndSettle();

      final list = find.byKey(HomeKey.upcomingList);
      expect(list.hitTestable(), findsOneWidget);
      final screen = tester.getRect(find.byKey(HomeKey.screen));
      expect(tester.getRect(list).bottom, screen.bottom);
      if (screen.size == const Size(390, 844)) {
        expect(tester.getRect(list), const Rect.fromLTWH(0, 104, 390, 740));
        expect(
          tester.getRect(find.byKey(HomeKey.upcomingAsk)),
          const Rect.fromLTWH(24, 768, 342, 52),
        );
      }
      await _captureUpcomingScreen(binding, 'upcoming-list');
      final badge = find.byKey(HomeKey.upcomingEventBadge('upcoming-moon'));
      expect(badge.hitTestable(), findsOneWidget);
      expect(tester.widget<Text>(badge).data, 'Upcoming');
      final event = find.byKey(HomeKey.upcomingEvent('upcoming-moon'));
      await tester.tap(event);

      final scene = find.byKey(FilmKey.eventDetail);
      final toggle = find.byKey(FilmKey.eventDetailToggle);
      final timeout = Stopwatch()..start();
      while (timeout.elapsed < const Duration(seconds: 15) &&
          (toggle.evaluate().isEmpty ||
              !events.ephemerisRequests.contains(_HomeFilmEvents.exact))) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(scene, findsOneWidget);
      expect(find.byKey(FilmKey.loadError), findsNothing);
      expect(toggle, findsOneWidget);
      final view = tester.widget<WebViewWidget>(find.byKey(FilmKey.webView));
      final web = WebViewController.fromPlatform(
        view.platform.params.controller,
      );
      expect(
        await web.runJavaScriptReturningResult(
          'Boolean(document.querySelector(".film-canvas canvas"))',
        ),
        isTrue,
      );
      expect(
        await web.runJavaScriptReturningResult('''
          (() => {
            const family = 'IBM Plex Mono';
            const configured = getComputedStyle(document.documentElement)
              .getPropertyValue('--font-normal');
            const regular = [...document.fonts].find(
              font => font.family.replaceAll('"', '') === family && font.weight === '400'
            );
            return configured.includes(family) && regular?.status === 'loaded';
          })()
        '''),
        isTrue,
      );
      expect(events.ephemerisRequests, contains(_HomeFilmEvents.exact));
      // Wait for the WebView to present the selected event after its sample arrives.
      await web.runJavaScript(
        'requestAnimationFrame(() => requestAnimationFrame(() => { window.upcomingCaptureReady = true; }));',
      );
      while (timeout.elapsed < const Duration(seconds: 20) &&
          await web.runJavaScriptReturningResult(
                'Boolean(window.upcomingCaptureReady)',
              ) !=
              true) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.pumpAndSettle();
      final panel = tester.getRect(scene);
      final play = find.byKey(FilmKey.eventDetailPlay);
      final preview = find.byKey(FilmKey.eventDetailPreview);
      final story = find.byKey(FilmKey.eventDetailStory);
      final surface = find.byKey(FilmKey.eventDetailSurface);
      void expectPanelEdges() {
        final decoration =
            tester.widget<DecoratedBox>(surface).decoration as BoxDecoration;
        final stroke = decoration.border! as Border;
        expect(stroke.top.width, greaterThan(0));
        expect(stroke.left, BorderSide.none);
        expect(stroke.right, BorderSide.none);
        expect(stroke.bottom, BorderSide.none);
      }

      if (screen.size == const Size(390, 844)) {
        expect(tester.getRect(play), const Rect.fromLTWH(24, 775, 342, 44));
      }
      expect(preview, findsOneWidget);
      expect(story, findsNothing);
      await _captureUpcomingScreen(binding, 'event-collapsed');
      expectPanelEdges();
      await tester.tap(toggle);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      expect(tester.getRect(scene).top, lessThan(panel.top));
      await tester.pumpAndSettle();
      expect(tester.getRect(scene).top, lessThan(panel.top - 180));
      if (screen.size == const Size(390, 844)) {
        expect(tester.getRect(play), const Rect.fromLTWH(80, 781, 230, 44));
      }
      expect(toggle.hitTestable(), findsOneWidget);
      expect(story, findsOneWidget);
      await _captureUpcomingScreen(binding, 'event-expanded');
      expectPanelEdges();
      expect(preview, findsNothing);
      expect(
        tester.widget<AppMarkdown>(story).data,
        _HomeFilmEvents.relationshipsNarrative,
      );
      final income = find.byKey(FilmKey.eventDetailTopic('income'));
      await tester.ensureVisible(income);
      await tester.tap(income);
      final topicTimeout = Stopwatch()..start();
      while (topicTimeout.elapsed < const Duration(seconds: 5) &&
          tester.widget<AppMarkdown>(story).data !=
              _HomeFilmEvents.incomeNarrative) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(
        tester.widget<AppMarkdown>(story).data,
        _HomeFilmEvents.incomeNarrative,
      );
      expect(preview, findsNothing);
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(tester.getRect(scene).top, closeTo(panel.top, 1));
      expect(preview, findsOneWidget);
      await tester.tap(find.byKey(FilmKey.eventDetailBack));
      await tester.pumpAndSettle();
      expect(event.hitTestable(), findsOneWidget);
    },
  );

  if (const bool.fromEnvironment('CAPTURE_UPCOMING_HOME')) return;
  life_map.main();
  nodeDetailMotionTests();
  rahuSphereRasterTests();

  testWidgets('selects each Home tab through the PageView', (tester) async {
    final analytics = FakeAnalyticsService();
    final tracking = ScreenViewTracker(analytics, resolveScreen: (_) => null);
    await tester.pumpWidget(_harness(screenTracking: tracking));
    await tester.pumpAndSettle();

    for (final destination in AppBottomNavDestination.values) {
      expect(find.byKey(AppBottomNavKey.tab(destination.name)), findsOneWidget);
      await tester.tap(find.byKey(AppBottomNavKey.tab(destination.name)));
      await tester.pumpAndSettle();
      expect(
        tester.widget<PageView>(find.byKey(HomeKey.content)).controller!.page,
        closeTo(destination.index, 0.01),
      );
      if (destination == AppBottomNavDestination.chart) {
        expect(
          tester.widget<Text>(find.byKey(ChartKey.headerTitle)).data,
          'Life Cycles',
        );
        expect(
          tester.widget<Text>(find.byKey(ChartKey.headerSubtitle)).data,
          'Explore Your Life Chart',
        );
        expect(
          tester.widget<Text>(find.byKey(AppBottomNavKey.label('chart'))).data,
          'Cycles',
        );
      }
      if (destination == AppBottomNavDestination.profile) {
        expect(find.byKey(NavProfileKey.notificationOption), findsOneWidget);
        expect(find.byKey(NavProfileKey.notificationSwitch), findsOneWidget);
      }
    }
    expect(analytics.screens, [
      AnalyticsScreen.home,
      AnalyticsScreen.calendar,
      AnalyticsScreen.ask,
      AnalyticsScreen.chart,
      AnalyticsScreen.profile,
    ]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('root swipes stay put and Calendar opens by tab tap', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    final pages = find.byKey(HomeKey.content);
    final pageWidth = tester.getSize(pages).width;
    await tester.drag(pages, Offset(-pageWidth * 0.8, 0));
    await tester.pumpAndSettle();
    expect(tester.widget<PageView>(pages).controller!.page, 0);

    await tester.tap(find.byKey(AppBottomNavKey.tab('calendar')));
    await tester.pumpAndSettle();
    await tester.drag(pages, Offset(pageWidth * 0.8, 0));
    await tester.pumpAndSettle();
    expect(
      tester.widget<PageView>(pages).controller!.page,
      closeTo(AppBottomNavDestination.calendar.index, 0.01),
    );
    expect(find.byKey(CalendarKey.screen), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(AppBarWrapperKey.title)).data,
      'Calendar',
    );
    expect(find.byKey(AppBarWrapperKey.description), findsNothing);
    expect(find.byKey(CalendarKey.personalizedTab), findsOneWidget);
    expect(find.byKey(CalendarKey.journalTab), findsOneWidget);
    await binding.takeScreenshot('calendar-tap-only-navigation');
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'fetches ongoing focus, navigates manually and returns from detail',
    (tester) async {
      final sections = UpcomingTransitFixtures.transits;
      final gate = Completer<void>();
      final repository = FakeTransitRepository()
        ..pendingUpcoming = gate.future
        ..upcoming = [
          sections[0].copyWith(timing: UpcomingTransitTiming.justHappened),
          sections[1].copyWith(timing: UpcomingTransitTiming.ongoing),
          sections[2].copyWith(timing: UpcomingTransitTiming.ongoing),
        ];
      await tester.pumpWidget(_harness(transitRepository: repository));
      await tester.pump();
      expect(find.byKey(HomeKey.screen), findsOneWidget);
      expect(find.byKey(HomeKey.transitOrbitLoading), findsOneWidget);
      gate.complete();
      await tester.pumpAndSettle();
      expect(
        find.byKey(HomeKey.transitOrbitViewDetail(sections[1].id)),
        findsOneWidget,
      );
      await tester.drag(
        find.byKey(HomeKey.transitOrbit),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(HomeKey.transitOrbitViewDetail(sections[2].id)),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(HomeKey.transitOrbitDetailTitle)).data,
        sections[2].title,
      );
      expect(find.byKey(HomeKey.transitOrbitDetailPeriod), findsNothing);
      expect(find.byKey(HomeKey.transitOrbitDetailDate), findsOneWidget);
      expect(find.byKey(HomeKey.transitOrbitDetailCountdown), findsOneWidget);
      await tester.tap(find.byKey(HomeKey.transitOrbitDetailBack));
      await tester.pumpAndSettle();
      expect(
        find.byKey(HomeKey.transitOrbitViewDetail(sections[2].id)),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('large Vietnamese text keeps the Home orbit actions clear', (
    tester,
  ) async {
    final sections = UpcomingTransitFixtures.transits;
    final repository = FakeTransitRepository()
      ..upcoming = [
        sections[0].copyWith(timing: UpcomingTransitTiming.justHappened),
        sections[1].copyWith(timing: UpcomingTransitTiming.ongoing),
        sections[2].copyWith(timing: UpcomingTransitTiming.future),
      ];
    await tester.pumpWidget(
      _harness(
        transitRepository: repository,
        locale: const Locale('vi'),
        textScaler: const TextScaler.linear(1.5),
      ),
    );
    await tester.pumpAndSettle();

    final ask = find.byKey(HomeKey.transitOrbitAsk(sections[1].id));
    final badge = find.byKey(HomeKey.transitOrbitSectionTiming(sections[2].id));
    expect(
      tester.getBottomRight(ask).dy,
      lessThan(tester.getTopLeft(badge).dy),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps the previewed topic selected when detail opens', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final first = TransitEventTopic(
      topicId: 'relationships',
      label: 'Relationships',
      title:
          'OPENING STORY begins with a steady breath. '
          '${List.filled(40, 'careful choices make room').join(' ')} '
          'CLOSING STORY',
      narrative: 'You can make room for a steadier conversation.',
      chatQuestion: 'How can I meet them with care?',
    );
    const longTabLabel =
        'LONG LABEL START — mindful MIDDLE LABEL — patient care LONG LABEL END';
    const second = TransitEventTopic(
      topicId: 'work',
      label: longTabLabel,
      title: 'A clearer direction at work',
      narrative: 'Small choices can help you find a better rhythm.',
      chatQuestion: 'What should I focus on at work?',
    );
    final topics = [
      first,
      second,
      for (var index = 2; index < 8; index++)
        TransitEventTopic(
          topicId: 'topic-$index',
          label: 'Topic ${index + 1}',
          title: 'Reading for topic ${index + 1}',
          narrative: 'Narrative for topic ${index + 1}.',
          chatQuestion: 'Ask about topic ${index + 1}?',
        ),
    ];
    final event = UpcomingTransitFixtures.transits.first.copyWith(
      masterTitle: 'The Moon opens a new chapter',
      topics: topics,
    );

    await tester.pumpWidget(
      _harness(transitRepository: FakeTransitRepository()..upcoming = [event]),
    );
    await _pumpInFrames(tester, const Duration(milliseconds: 3100));

    expect(
      tester
          .widget<Text>(find.byKey(HomeKey.transitOrbitSectionTitle(event.id)))
          .data,
      event.masterTitle,
    );
    final settledTitleLetterSpacing = tester
        .widget<Text>(find.byKey(HomeKey.transitOrbitSectionTitle(event.id)))
        .style!
        .letterSpacing!;
    expect(
      tester
          .widget<AstaraMarkdown>(
            find.byKey(HomeKey.transitOrbitSectionDescription(event.id)),
          )
          .data,
      first.title,
    );
    expect(
      tester
          .getSemantics(
            find.byKey(HomeKey.transitOrbitSectionTopicStory(event.id)),
          )
          .getSemanticsData()
          .label,
      first.title,
    );
    expect(
      _phraseIntersectsViewport(
        tester,
        HomeKey.transitOrbitSectionTopicStoryText(event.id),
        HomeKey.transitOrbitSectionTopicStoryViewport(event.id),
        'OPENING STORY',
      ),
      isTrue,
    );
    await tester.tap(find.byKey(AppBottomNavKey.tab('calendar')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 7));
    await tester.tap(find.byKey(AppBottomNavKey.tab('home')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(
      tester
          .widget<Text>(find.byKey(HomeKey.transitOrbitSectionTitle(event.id)))
          .data,
      event.masterTitle,
    );
    expect(
      tester
          .widget<AstaraMarkdown>(
            find.byKey(HomeKey.transitOrbitSectionDescription(event.id)),
          )
          .data,
      first.title,
    );
    expect(
      tester
          .getSemantics(
            find.byKey(HomeKey.transitOrbitSectionTopicStory(event.id)),
          )
          .getSemanticsData()
          .label,
      first.title,
    );
    expect(
      _phraseIntersectsViewport(
        tester,
        HomeKey.transitOrbitSectionTopicStoryText(event.id),
        HomeKey.transitOrbitSectionTopicStoryViewport(event.id),
        'OPENING STORY',
      ),
      isTrue,
    );
    // Start the wait after the initial Home state is confirmed instead of
    // assuming the orbit cycle began during harness setup.
    await _pumpInFrames(tester, const Duration(milliseconds: 6500 + 200));
    expect(
      tester
          .widget<Text>(find.byKey(HomeKey.transitOrbitSectionTitle(event.id)))
          .data,
      event.masterTitle,
    );
    final previewStory = tester
        .getSemantics(
          find.byKey(HomeKey.transitOrbitSectionTopicStory(event.id)),
        )
        .getSemanticsData()
        .label;
    expect(previewStory, second.title);
    const previewTopic = second;
    expect(
      tester
          .widget<AstaraMarkdown>(
            find.byKey(HomeKey.transitOrbitSectionDescription(event.id)),
          )
          .data,
      previewTopic.title,
    );
    _expectHomeTitleStable(
      tester,
      event,
      letterSpacing: settledTitleLetterSpacing,
    );

    await tester.tap(find.byKey(HomeKey.transitOrbitViewDetail(event.id)));
    await tester.pump();
    await _pumpInFrames(tester, const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 250));

    expect(
      tester.widget<Text>(find.byKey(HomeKey.transitOrbitDetailTitle)).data,
      event.masterTitle,
    );
    final previewTabLabel = tester.widget<Text>(
      find.byKey(HomeKey.transitOrbitDetailTopicTabLabel(previewTopic.topicId)),
    );
    expect(previewTabLabel.data, longTabLabel);
    expect(previewTabLabel.maxLines, 2);
    expect(previewTabLabel.overflow, TextOverflow.ellipsis);
    expect(
      tester
          .getSemantics(
            find.byKey(
              HomeKey.transitOrbitDetailTopicTab(previewTopic.topicId),
            ),
          )
          .getSemanticsData()
          .label,
      longTabLabel,
    );
    expect(
      tester
          .widget<Text>(find.byKey(HomeKey.transitOrbitDetailTopicTitle))
          .data,
      previewTopic.title,
    );
    expect(
      tester
          .widget<AstaraMarkdown>(
            find.byKey(HomeKey.transitOrbitDetailTopicNarrative),
          )
          .data,
      previewTopic.narrative,
    );
    expect(
      find.byKey(
        HomeKey.transitOrbitDetailSuggestion(previewTopic.chatQuestion),
      ),
      findsOneWidget,
    );

    final laterTopic = topics[2];
    final topicScrollable = find.byKey(HomeKey.transitOrbitDetailTopicTabs);
    final laterTab = find.byKey(
      HomeKey.transitOrbitDetailTopicTab(laterTopic.topicId),
    );
    final topicScrollState = Scrollable.of(tester.element(laterTab));
    final scrollOffsetBefore = topicScrollState.position.pixels;
    await tester.timedDrag(
      topicScrollable,
      const Offset(-120, 0),
      const Duration(milliseconds: 1200),
    );
    await _pumpInFrames(tester, const Duration(milliseconds: 1000));
    var scrollSettleElapsed = Duration.zero;
    while (topicScrollState.position.isScrollingNotifier.value &&
        scrollSettleElapsed < const Duration(seconds: 2)) {
      const step = Duration(milliseconds: 50);
      await tester.pump(step);
      scrollSettleElapsed += step;
    }
    final viewportRect = tester.getRect(topicScrollable);
    final laterTabRect = tester.getRect(laterTab);
    expect(topicScrollState.position.pixels, greaterThan(scrollOffsetBefore));
    expect(topicScrollState.position.isScrollingNotifier.value, isFalse);
    expect(laterTabRect.left, greaterThanOrEqualTo(viewportRect.left));
    expect(laterTabRect.right, lessThanOrEqualTo(viewportRect.right));
    await tester.tap(laterTab);
    await _pumpInFrames(tester, const Duration(milliseconds: 300));
    expect(
      tester
          .widget<Text>(find.byKey(HomeKey.transitOrbitDetailTopicTitle))
          .data,
      laterTopic.title,
    );
    expect(
      tester
          .widget<AstaraMarkdown>(
            find.byKey(HomeKey.transitOrbitDetailTopicNarrative),
          )
          .data,
      laterTopic.narrative,
    );
    expect(
      tester
          .getSemantics(laterTab)
          .getSemanticsData()
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );
    expect(
      find.byKey(HomeKey.transitOrbitDetailTopicPreviousButton),
      findsNothing,
    );
    expect(find.byKey(HomeKey.transitOrbitDetailTopicNextButton), findsNothing);
    expect(
      tester
          .widget<Text>(find.byKey(HomeKey.transitOrbitDetailTopicTitle))
          .data,
      laterTopic.title,
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.tap(find.byKey(HomeKey.transitOrbitDetailBack));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      tester
          .widget<Text>(find.byKey(HomeKey.transitOrbitSectionTitle(event.id)))
          .data,
      event.masterTitle,
    );
    expect(
      tester
          .getSemantics(
            find.byKey(HomeKey.transitOrbitSectionTopicStory(event.id)),
          )
          .getSemanticsData()
          .label,
      previewTopic.title,
    );
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('shows timing badges and opens any orbit item directly', (
    tester,
  ) async {
    final sections = UpcomingTransitFixtures.transits.take(3).toList();
    final repository = FakeTransitRepository()
      ..upcoming = [
        sections[0].copyWith(timing: UpcomingTransitTiming.justHappened),
        sections[1].copyWith(timing: UpcomingTransitTiming.ongoing),
        sections[2].copyWith(timing: UpcomingTransitTiming.future),
      ];
    await tester.pumpWidget(
      _harness(transitRepository: repository, locale: const Locale('vi')),
    );
    await tester.pumpAndSettle();

    const labels = ['Đã xảy ra', 'Đang xảy ra', 'Tương lai'];
    for (final (index, section) in sections.indexed) {
      expect(
        tester
            .widget<Text>(
              find.byKey(HomeKey.transitOrbitSectionTiming(section.id)),
            )
            .data,
        labels[index],
      );
      final tag = tester.widget<Container>(
        find.byKey(HomeKey.transitOrbitSectionTimingBackground(section.id)),
      );
      final fill = (tag.decoration! as BoxDecoration).color!;
      expect(fill.r, 1);
      expect(fill.g, 1);
      expect(fill.b, 1);
      expect(fill.a, closeTo([0.05, 0.1, 0.075][index], 0.000001));
      expect(
        tester
            .getRect(
              find.byKey(
                HomeKey.transitOrbitSectionTimingBackground(section.id),
              ),
            )
            .right,
        closeTo(
          tester.getRect(find.byKey(HomeKey.transitOrbit)).right - 11.r,
          0.5,
        ),
      );
      final badge = tester.getRect(
        find.byKey(HomeKey.transitOrbitSectionTiming(section.id)),
      );
      final anchor = tester.getRect(
        find.byKey(
          index == 0
              ? HomeKey.transitOrbitSectionTitle(section.id)
              : HomeKey.transitOrbitSectionMonth(section.id),
        ),
      );
      expect(badge.left, greaterThan(anchor.right));
      expect(badge.top, lessThan(anchor.bottom));
      if (index == 1) {
        expect(
          tester
              .widget<Text>(
                find.byKey(HomeKey.transitOrbitSectionMonth(section.id)),
              )
              .data,
          'Hôm nay',
        );
        expect(badge.center.dy, closeTo(anchor.center.dy, 0.5));
      }
      expect(
        tester
            .widget<Text>(
              find.byKey(HomeKey.transitOrbitSectionTiming(section.id)),
            )
            .maxLines,
        1,
      );
      await tester.tap(find.byKey(HomeKey.transitOrbitSection(section.id)));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(HomeKey.transitOrbitDetailTitle)).data,
        section.title,
      );
      expect(
        tester
            .widget<RotatedBox>(find.byKey(HomeKey.transitOrbitDetailChevron))
            .quarterTurns,
        3,
      );
      await tester.tap(find.byKey(HomeKey.transitOrbitDetailBack));
      await tester.pumpAndSettle();
      expect(find.byKey(HomeKey.transitOrbitDetail), findsNothing);
      expect(
        find.byKey(HomeKey.transitOrbitViewDetail(sections[1].id)),
        findsOneWidget,
      );
    }
    if (const bool.fromEnvironment('CAPTURE_ORBIT_LABEL_ALIGNMENT_UI')) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(seconds: 1)),
      );
      final stamp = DateTime.now().toIso8601String().replaceAll(':', '-');
      final size = tester.view.physicalSize / tester.view.devicePixelRatio;
      await binding.takeScreenshot(
        'home-transit-orbit--ongoing-labels-aligned--'
        '${size.width.round()}x${size.height.round()}--vi--western--$stamp',
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('changes Home upcoming content from English to Vietnamese', (
    tester,
  ) async {
    final repository = FakeTransitRepository();
    await tester.pumpWidget(_harness(transitRepository: repository));
    await tester.pumpAndSettle();
    expect(repository.upcomingLanguages, ['en']);
    final vietnamese = UpcomingTransitFixtures.transits.first.copyWith(
      title: 'Vận trình tiếng Việt',
    );
    repository.upcoming = [vietnamese];
    await tester.pumpWidget(
      _harness(transitRepository: repository, locale: const Locale('vi')),
    );
    await tester.pumpAndSettle();
    expect(repository.upcomingLanguages, ['en', 'vi']);
    expect(
      tester
          .widget<Text>(
            find.byKey(HomeKey.transitOrbitSectionTitle(vietnamese.id)),
          )
          .data,
      vietnamese.title,
    );
    await tester.tap(find.byKey(HomeKey.transitOrbitViewDetail(vietnamese.id)));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(HomeKey.transitOrbitDetailTitle)).data,
      vietnamese.title,
    );
    await tester.tap(find.byKey(HomeKey.transitOrbitDetailBack));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('lower orbit Markdown is dim until its item becomes focused', (
    tester,
  ) async {
    final sections = UpcomingTransitFixtures.transits.take(3).toList();
    final previewSection = sections[2].copyWith(
      description:
          'From **6 to 8 October**, you might have seen *more clearly* '
          'how to agree on what each person needs and contributes.',
      timing: UpcomingTransitTiming.future,
    );
    await tester.pumpWidget(
      _harness(
        transitRepository: FakeTransitRepository()
          ..upcoming = [
            sections[0].copyWith(timing: UpcomingTransitTiming.justHappened),
            sections[1].copyWith(timing: UpcomingTransitTiming.ongoing),
            previewSection,
          ],
      ),
    );
    await tester.pumpAndSettle();
    final key = HomeKey.transitOrbitSectionDescription(previewSection.id);
    final background = tester.element(find.byKey(key)).appColors.bg.scaffold;
    final preview = markdownTextSamples(tester, key, background: background);
    expect(preview, isNotEmpty);
    for (final sample in preview) {
      expect(
        sample.foreground.toARGB32(),
        Color.alphaBlend(
          sample.style.color!.withValues(alpha: sample.style.color!.a * 0.3),
          background,
        ).toARGB32(),
      );
    }
    await tester.drag(find.byKey(HomeKey.transitOrbit), const Offset(0, -300));
    await tester.pumpAndSettle();
    final focused = markdownTextSamples(tester, key, background: background);
    expect(focused, isNotEmpty);
    for (final sample in focused) {
      expect(
        sample.foreground,
        Color.alphaBlend(sample.style.color!, background),
      );
    }
    await tester.tap(
      find.byKey(HomeKey.transitOrbitViewDetail(previewSection.id)),
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<AstaraMarkdown>(
            find.byKey(HomeKey.transitOrbitDetailDescription),
          )
          .data,
      previewSection.description,
    );
    await tester.tap(find.byKey(HomeKey.transitOrbitDetailBack));
    await tester.pumpAndSettle();
    expect(
      find.byKey(HomeKey.transitOrbitViewDetail(previewSection.id)),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('turns the transit orbit through every section and back', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    // The orbit opens on the soonest of the user's upcoming transits.
    final sections = UpcomingTransitFixtures.transits;
    const first = 0;
    final orbit = find.byKey(HomeKey.transitOrbit);
    expect(find.byKey(HomeKey.transitOrbitBackdrop), findsOneWidget);
    expect(
      find.byKey(HomeKey.transitOrbitViewDetail(sections[first].id)),
      findsOneWidget,
    );

    for (var index = first + 1; index < sections.length; index++) {
      await tester.drag(orbit, const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(
        find.byKey(HomeKey.transitOrbitViewDetail(sections[index].id)),
        findsOneWidget,
      );
      expect(
        find.byKey(HomeKey.transitOrbitPlanet(sections[index].planet.name)),
        findsOneWidget,
      );
      final titleKey = HomeKey.transitOrbitSectionTitle(sections[index].id);
      final titleSpacing = tester
          .widget<Text>(find.byKey(titleKey))
          .style!
          .letterSpacing;
      await tester.pump(const Duration(milliseconds: 600));
      expect(
        tester.widget<Text>(find.byKey(titleKey)).style!.letterSpacing,
        titleSpacing,
        reason: 'the focused Home title stays steady after an orbit swipe',
      );
      expect(
        _hasTitleBlur(tester, titleKey),
        isFalse,
        reason: 'the title has no blur layer after an orbit swipe',
      );
    }

    // There is nothing past the last transit; the orbit stays put.
    await tester.drag(orbit, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(
      find.byKey(HomeKey.transitOrbitViewDetail(sections.last.id)),
      findsOneWidget,
    );

    for (var index = sections.length - 2; index >= 0; index--) {
      await tester.drag(orbit, const Offset(0, 300));
      await tester.pumpAndSettle();
      expect(
        find.byKey(HomeKey.transitOrbitViewDetail(sections[index].id)),
        findsOneWidget,
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('retries the upcoming transits after a failed load', (
    tester,
  ) async {
    final transitRepository = FakeTransitRepository()
      ..upcomingFailure = const AppFailure(AppFailureReason.network);
    await tester.pumpWidget(_harness(transitRepository: transitRepository));
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.transitOrbit), findsNothing);
    expect(find.byKey(HomeKey.transitOrbitStatusMessage), findsOneWidget);

    transitRepository.upcomingFailure = null;
    await tester.tap(find.byKey(HomeKey.transitOrbitRetryButton));
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.transitOrbitStatusMessage), findsNothing);
    expect(
      find.byKey(
        HomeKey.transitOrbitViewDetail(
          UpcomingTransitFixtures.transits.first.id,
        ),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('effective time prioritizes entry before exact and exit', (
    tester,
  ) async {
    final now = DateTime.now();
    final section = UpcomingTransitFixtures.transits.first.copyWith(
      occursAt: DateTime(now.year, now.month, now.day, 20),
      entryAt: DateTime(now.year, now.month, now.day, 8, 15),
      exactAt: DateTime(now.year, now.month, now.day, 10, 30),
      exitAt: DateTime(now.year, now.month, now.day, 18, 45),
    );
    final repository = FakeTransitRepository()..upcoming = [section];
    await tester.pumpWidget(
      _harness(transitRepository: repository, locale: const Locale('vi')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(HomeKey.transitOrbitViewDetail(section.id)));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(HomeKey.transitOrbitDetailCountdown)).data,
      'Hiệu lực lúc 08:15 AM',
    );
    await tester.tap(find.byKey(HomeKey.transitOrbitDetailBack));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('opens a transit detail from the orbit and comes back', (
    tester,
  ) async {
    final section = UpcomingTransitFixtures.transits.first.copyWith(
      description: homeContrastMarkdown,
      astroNote: homeContrastMarkdown,
    );
    await tester.pumpWidget(
      _harness(
        transitRepository: FakeTransitRepository()..upcoming = [section],
        locale: const Locale('vi'),
      ),
    );
    await tester.pumpAndSettle();
    final orbitDescription = tester.widget<AstaraMarkdown>(
      find.byKey(HomeKey.transitOrbitSectionDescription(section.id)),
    );
    expect(orbitDescription.data, section.description);
    expect(orbitDescription.styleSheet!.blockQuote!.barWidth, 0);
    expectMarkdownContrast(
      tester,
      HomeKey.transitOrbitSectionDescription(section.id),
      background: tester
          .element(find.byKey(HomeKey.transitOrbit))
          .appColors
          .bg
          .scaffold,
      expectedTokens: ['A steadier rhythm', 'Transit link'],
    );
    final sourceDateHero = tester.widget<Hero>(
      find.byKey(HomeKey.transitOrbitSectionDateHero(section.id)),
    );
    expect(sourceDateHero.tag, TransitOrbitHero.date(section.id));
    final sourceCountdownHero = tester.widget<Hero>(
      find.byKey(HomeKey.transitOrbitSectionCountdownHero(section.id)),
    );
    expect(sourceCountdownHero.tag, TransitOrbitHero.countdown(section.id));
    await tester.tap(find.byKey(HomeKey.transitOrbitViewDetail(section.id)));
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.transitOrbitDetail), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(HomeKey.transitOrbitDetailTitle)).data,
      section.title,
    );
    expect(
      find.byKey(HomeKey.transitOrbitDetailPlanet(section.planet.name)),
      findsOneWidget,
    );
    expect(find.byKey(HomeKey.transitOrbitDetailCountdown), findsOneWidget);
    final detailDateHero = tester.widget<Hero>(
      find.byKey(HomeKey.transitOrbitDetailDateHero),
    );
    expect(detailDateHero.tag, sourceDateHero.tag);
    final detailCountdownHero = tester.widget<Hero>(
      find.byKey(HomeKey.transitOrbitDetailCountdownHero),
    );
    expect(detailCountdownHero.tag, sourceCountdownHero.tag);
    for (final question in section.chatQuestions) {
      expect(
        find.byKey(HomeKey.transitOrbitDetailSuggestion(question)),
        findsOneWidget,
      );
      expect(
        tester
            .widget<Text>(
              find.byKey(HomeKey.transitOrbitDetailSuggestionText(question)),
            )
            .data,
        question,
      );
    }

    for (final (key, content) in [
      (HomeKey.transitOrbitDetailDescription, section.description),
      (HomeKey.transitOrbitDetailAstroNote, section.astroNote?.trim()),
    ]) {
      final finder = find.byKey(key);
      final markdown = tester.widget<AstaraMarkdown>(finder);
      final colors = tester.element(finder).appColors;
      expect(markdown.data, content);
      expectMarkdownContrast(
        tester,
        key,
        background: colors.bg.scaffold,
        expectedTokens: homeContrastVisibleText,
      );
      expect(markdown.style!.color, colors.text.base.whiteSecondary);
      expect(markdown.styleSheet!.heading!.showDivider, isFalse);
      expect(
        markdown.styleSheet!.table!.headerBackground,
        colors.surface.assistantBubble,
      );
    }

    final lastQuestion = find.byKey(
      HomeKey.transitOrbitDetailSuggestion(section.chatQuestions.last),
    );
    expect(
      tester.getTopLeft(find.byKey(HomeKey.transitOrbitDetailAskTitle)).dy,
      greaterThan(
        tester
            .getBottomLeft(find.byKey(HomeKey.transitOrbitDetailDescription))
            .dy,
      ),
    );
    final ornament = find.byKey(HomeKey.transitOrbitDetailAskOrnament);
    expect(
      tester.getTopLeft(ornament).dy,
      greaterThan(tester.getBottomLeft(lastQuestion).dy),
    );
    expect(
      tester
          .getTopLeft(find.byKey(HomeKey.transitOrbitDetailAstroNoteTitle))
          .dy,
      greaterThan(tester.getBottomLeft(ornament).dy),
    );
    expect(
      tester.getTopLeft(find.byKey(HomeKey.transitOrbitDetailEntry)).dy,
      greaterThan(
        tester
            .getBottomLeft(find.byKey(HomeKey.transitOrbitDetailAstroNote))
            .dy,
      ),
    );

    if (const bool.fromEnvironment('CAPTURE_UI_EVIDENCE')) {
      final stamp = DateTime.now().toIso8601String().replaceAll(
        RegExp(r'[^0-9]'),
        '',
      );
      await binding.takeScreenshot(
        'markdown-contrast--home-detail--iphone-14-pro-max--vi--western--$stamp',
      );
    }
    final reading = find.byKey(HomeKey.transitOrbitDetailDescription);
    final capturedAt = DateTime.now().toIso8601String().replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );
    const capturePrefix = String.fromEnvironment(
      'TRANSIT_DETAIL_CAPTURE_PREFIX',
    );
    if (capturePrefix.isNotEmpty) {
      await binding.takeScreenshot(
        '$capturePrefix--reading--iphone-14-pro-max--en--western--$capturedAt',
      );
      await tester.ensureVisible(lastQuestion);
      await tester.pumpAndSettle();
      await binding.takeScreenshot(
        '$capturePrefix--questions-before-astrology--iphone-14-pro-max--en--western--$capturedAt',
      );
      await tester.ensureVisible(find.byKey(HomeKey.transitOrbitDetailEntry));
      await tester.pumpAndSettle();
      await binding.takeScreenshot(
        '$capturePrefix--astrology-and-milestones--iphone-14-pro-max--en--western--$capturedAt',
      );
      Scrollable.of(tester.element(reading)).position.jumpTo(0);
      await tester.pumpAndSettle();
    }

    // Selecting a word of the reading offers the transit's own toolbar.
    await tester.longPressAt(tester.getTopLeft(reading) + const Offset(12, 8));
    await tester.pumpAndSettle();
    expect(
      find.byKey(HomeKey.transitOrbitDetailSelectionToolbar),
      findsOneWidget,
    );
    expect(find.byKey(HomeKey.transitOrbitDetailSelectionAsk), findsOneWidget);
    await tester.tap(find.byKey(HomeKey.transitOrbitDetailSelectionCopy));
    await tester.pumpAndSettle();
    expect(
      find.byKey(HomeKey.transitOrbitDetailSelectionToolbar),
      findsNothing,
    );

    await tester.tap(find.byKey(HomeKey.transitOrbitDetailBack));
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.transitOrbitDetail), findsNothing);
    expect(
      find.byKey(HomeKey.transitOrbitViewDetail(section.id)),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows AM/PM in Vietnamese transit detail time', (tester) async {
    final now = DateTime.now();
    final timeToday = DateTime(now.year, now.month, now.day, 13, 42);
    final event = UpcomingTransitFixtures.transits.first.copyWith(
      occursAt: timeToday,
      entryAt: timeToday,
    );
    await tester.pumpWidget(
      _harness(
        transitRepository: FakeTransitRepository()..upcoming = [event],
        locale: const Locale('vi'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(HomeKey.transitOrbitViewDetail(event.id)));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(HomeKey.transitOrbitDetailCountdown)).data,
      'Hiệu lực lúc 01:42 PM',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('jumps directly to a distant Home tab', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    const destination = AppBottomNavDestination.profile;
    await tester.tap(find.byKey(AppBottomNavKey.tab(destination.name)));
    await tester.pump();

    expect(
      tester
          .widget<Opacity>(
            find.byKey(AppBottomNavKey.tabOpacity(destination.name)),
          )
          .opacity,
      1.0,
    );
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

  testWidgets('opens the language selector from Profile settings', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(AppBottomNavKey.tab(AppBottomNavDestination.profile.name)),
    );
    await tester.pumpAndSettle();

    final languagePreference = find.byKey(NavProfileKey.languagePreferenceTile);
    await tester.ensureVisible(languagePreference);
    await tester.tap(languagePreference);
    await tester.pumpAndSettle();

    final languageSheet = find.byKey(NavProfileKey.languageSheet);
    expect(languageSheet, findsOneWidget);
    final viewportHeight = MediaQuery.sizeOf(
      tester.element(languageSheet),
    ).height;
    expect(
      tester.getSize(languageSheet).height,
      greaterThan(viewportHeight * 9 / 16),
    );
    expect(
      tester.getSize(languageSheet).height,
      lessThanOrEqualTo(viewportHeight * 0.8),
    );
    final titleBeforeScroll = tester.getRect(
      find.byKey(NavProfileKey.languageSheetTitle),
    );
    for (final code in AppLanguageManager.supportedLanguages) {
      final option = find.byKey(NavProfileKey.languageOption(code));
      expect(option, findsOneWidget);
      await tester.ensureVisible(option);
      await tester.pumpAndSettle();
      final flag = find.byKey(NavProfileKey.languageFlag(code));
      final label = find.byKey(NavProfileKey.languageLabel(code));
      expect(tester.getSize(flag), Size.square(24.r));
      expect(
        tester.getCenter(flag).dy,
        closeTo(tester.getCenter(label).dy, 0.5),
      );
      expect(tester.takeException(), isNull);
    }
    await tester.ensureVisible(
      find.byKey(
        NavProfileKey.languageOption(AppLanguageManager.defaultLanguageCode),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.byKey(NavProfileKey.languageSheetTitle)),
      titleBeforeScroll,
    );
    expect(
      tester.getRect(find.byKey(NavProfileKey.languageScrollView)).top,
      greaterThanOrEqualTo(titleBeforeScroll.bottom),
    );
    expect(
      find.byKey(
        NavProfileKey.languageSelectionIndicator(
          AppLanguageManager.defaultLanguageCode,
        ),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Profile keeps account deletion and hides PIN and astrology settings',
    (tester) async {
      await tester.pumpWidget(_harness());
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(AppBottomNavKey.tab(AppBottomNavDestination.profile.name)),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(NavProfileKey.deleteAccountTitle), findsOneWidget);
      expect(find.byKey(NavProfileKey.journalPinTile), findsNothing);
      expect(find.byKey(NavProfileKey.astrologySystemTile), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('reaches the rectification flow from the Chart card', (
    tester,
  ) async {
    final router = GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: '/chart',
      routes: [
        GoRoute(
          path: '/chart',
          builder: (context, state) => Scaffold(body: _testChartScreen()),
        ),
        GoRoute(
          path: Routes.rectification,
          builder: (context, state) => const RectificationIntroScreen(),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(_routedHarness(router));
    await tester.pumpAndSettle();

    final cta = find.byKey(ChartKey.rectificationCard);
    await tester.ensureVisible(cta);
    await tester.tap(cta);
    await tester.pumpAndSettle();

    expect(find.byKey(RectificationKey.introScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Widget _routedHarness(GoRouter router) {
  return ScreenUtilPlusInit(
    designSize: const Size(390, 844),
    builder: (context, _) => MaterialApp.router(
      theme: AppTheme.western,
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
      builder: (context, child) => BlocProvider<AuthBloc>(
        create: (_) => TestAuthBloc(),
        child: BlocProvider<NotificationBadgeCubit>(
          create: (_) => NotificationBadgeCubit(_EmptyNotificationRepository()),
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    ),
  );
}

Future<void> _pumpInFrames(WidgetTester tester, Duration duration) async {
  const frame = Duration(milliseconds: 100);
  var elapsed = Duration.zero;
  while (elapsed < duration) {
    final remaining = duration - elapsed;
    final step = remaining < frame ? remaining : frame;
    await tester.pump(step);
    elapsed += step;
  }
}

void _expectHomeTitleStable(
  WidgetTester tester,
  TransitEvent section, {
  required double letterSpacing,
}) {
  final titleKey = HomeKey.transitOrbitSectionTitle(section.id);
  final title = tester.widget<Text>(find.byKey(titleKey));
  expect(title.data, section.masterTitle);
  expect(title.style!.letterSpacing, closeTo(letterSpacing, 0.001));
  expect(_combinedAncestorOpacity(tester, titleKey), closeTo(1, 0.001));

  final imageFilters = <ImageFiltered>[];
  tester.element(find.byKey(titleKey)).visitAncestorElements((ancestor) {
    if (ancestor.widget case final ImageFiltered imageFiltered) {
      imageFilters.add(imageFiltered);
    }
    return true;
  });
  expect(imageFilters, isNotEmpty);
  for (final imageFiltered in imageFilters) {
    expect(
      imageFiltered.imageFilter.toString(),
      startsWith('ImageFilter.blur(0.0, 0.0'),
    );
  }
}

double _combinedAncestorOpacity(WidgetTester tester, Key key) {
  var opacity = 1.0;
  tester.element(find.byKey(key)).visitAncestorElements((ancestor) {
    if (ancestor.widget case final Opacity layer) opacity *= layer.opacity;
    return true;
  });
  return opacity;
}

bool _phraseIntersectsViewport(
  WidgetTester tester,
  Key textKey,
  Key viewportKey,
  String phrase,
) {
  final finder = find.byKey(textKey);
  final currentText = switch (tester.widget(finder)) {
    final Text text => text.data ?? text.textSpan?.toPlainText() ?? '',
    final RichText text => text.text.toPlainText(),
    _ => throw StateError('Expected a Text or RichText widget for $textKey'),
  };
  final start = currentText.indexOf(phrase);
  if (start < 0) return false;

  final paragraphFinder = tester.widget(finder) is RichText
      ? finder
      : find.descendant(of: finder, matching: find.byType(RichText));
  final paragraph = tester.renderObject(paragraphFinder) as RenderParagraph;
  final boxes = paragraph.getBoxesForSelection(
    TextSelection(baseOffset: start, extentOffset: start + phrase.length),
  );
  final viewport = tester.getRect(find.byKey(viewportKey));
  return boxes.any((box) {
    final local = box.toRect();
    final visible = Rect.fromPoints(
      paragraph.localToGlobal(local.topLeft),
      paragraph.localToGlobal(local.bottomRight),
    ).intersect(viewport);
    return visible.width > 1 && visible.height > 1;
  });
}

/// Stands in for `app_router.dart`'s Home composition boundary: the journey
/// resolves the shell's dependencies once, here, exactly as the route does.
bool _hasTitleBlur(WidgetTester tester, Key titleKey) {
  var hasBlur = false;
  tester.element(find.byKey(titleKey)).visitAncestorElements((ancestor) {
    hasBlur |= ancestor.widget is ImageFiltered;
    return !hasBlur;
  });
  return hasBlur;
}

Widget _harness({
  FakeTransitRepository? transitRepository,
  Locale locale = const Locale('en'),
  TextScaler? textScaler,
  ScreenViewTracker? screenTracking,
  bool sidebarNavigation = false,
  int? initialIndex,
  UserEntity? user,
  IFilmSkyRepository? filmSkyRepository,
  FakeLifeMapChartRepository? lifeMapChartRepository,
  IFilmUpcomingRepository? filmUpcomingRepository,
}) {
  final journalRepository = _EmptyJournalRepository();
  // `AuthBloc` and the language bloc sit ABOVE `MaterialApp`, as `app.dart`
  // places them: the profile sheets open on the root navigator, so a provider
  // below the app would be out of their scope.
  return MultiBlocProvider(
    providers: [
      BlocProvider<AuthBloc>(
        create: (_) => user == null ? TestAuthBloc() : TestAuthBloc(user: user),
      ),
      BlocProvider<AppLanguageBloc>(
        create: (_) =>
            testAppLanguageBloc()
              ..add(const AppLanguageEvent.initialRequested()),
      ),
    ],
    child: ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp(
        navigatorKey: rootNavigatorKey,
        navigatorObservers: [?screenTracking],
        debugShowCheckedModeBanner: false,
        theme: AppTheme.western,
        locale: locale,
        builder: textScaler == null
            ? null
            : (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaler: textScaler),
                child: child!,
              ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MultiBlocProvider(
          providers: [
            BlocProvider<ConversationListBloc>(
              create: (_) => ConversationListBloc(
                _EmptyConversationRepository(),
                _EmptyConversationListCache(),
                'test-user',
              )..add(const ConversationListEvent.started()),
            ),
            BlocProvider<NotificationBadgeCubit>(
              create: (_) =>
                  NotificationBadgeCubit(_EmptyNotificationRepository()),
            ),
            BlocProvider<JournalGateBloc>(
              create: (_) => JournalGateBloc(
                journalRepository,
                _UnusedSocialAuthService(),
                TestAuthBloc(),
                FakeAnalyticsService(),
              ),
            ),
            BlocProvider<JournalListBloc>(
              create: (_) => JournalListBloc(journalRepository),
            ),
          ],
          child: HomePageView(
            sidebarNavigation: sidebarNavigation,
            initialIndex: initialIndex,
            screenTracking: screenTracking,
            dependencies: homeDependenciesFixture(
              journalRepository: journalRepository,
              transitRepository: transitRepository ?? FakeTransitRepository(),
              filmSkyRepository: filmSkyRepository,
              lifeMapChartRepository: lifeMapChartRepository,
              filmUpcomingRepository: filmUpcomingRepository,
              rectificationRepository: FakeRectificationRepository(),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> _captureUpcomingScreen(
  IntegrationTestWidgetsFlutterBinding binding,
  String state,
) async {
  if (!const bool.fromEnvironment('CAPTURE_UPCOMING_HOME')) {
    return;
  }
  final date = DateTime.now().toIso8601String();
  final stamp = date
      .substring(0, 19)
      .replaceAll(RegExp('[-:]'), '')
      .replaceFirst('T', '-');
  final name = 'home--$state--iphone-17e--en--western--$stamp';
  await binding.takeScreenshot(name);
}

final class _HomeFilmEvents implements IFilmSkyRepository {
  static final exact = DateTime.utc(
    2026,
    11,
    24,
    14,
    45,
  ).millisecondsSinceEpoch;
  static const title = 'Venus stations retrograde in Virgo:';
  static const preview =
      'What you once valued iss being put back. If the '
      'balance is titled, confront it now before  simmering resentment pushes '
      'you toward a decision that cannot easily be reversed.';
  static const listing = '$title What you once valued iss being put back';
  static const relationshipsNarrative =
      '$preview\n\n'
      'Talk about what each of you expects before changing an agreement. '
      'Give the other person time to explain what matters most to them.';
  static const incomeNarrative =
      'Review your income before changing your budget.\n\n'
      'Check which expenses are fixed and which you can adjust.';
  static final list = [
    for (final (index, transit)
        in UpcomingTransitFixtures.transits.take(7).indexed)
      transit.copyWith(
        occursAt: DateTime.fromMillisecondsSinceEpoch(exact, isUtc: true),
        title: index == 2 ? '$title $preview' : listing,
        timing: index < 3
            ? UpcomingTransitTiming.future
            : UpcomingTransitTiming.justHappened,
      ),
  ];
  final ephemerisRequests = <int>[];

  FilmSkySample _sample(int at) => FilmSkySample(
    utcMs: at,
    bodies: const [
      FilmSkyBody(
        planet: AstrologyPlanet.moon,
        longitudeDeg: 185,
        latitudeDeg: 0,
        distanceAu: 0.00257,
        longitudeSpeedDegPerDay: 13,
      ),
    ],
  );

  Stream<FilmUpcoming> deck(int atUtcMs, String language) {
    final time = DateTime.fromMillisecondsSinceEpoch(exact, isUtc: true);
    const topics = [
      TransitEventTopic(
        topicId: 'relationships',
        label: 'Marriage and Long-term Commitment',
        title: preview,
        narrative: relationshipsNarrative,
        chatQuestion:
            'What can I learn about my relationships from this event?',
      ),
      TransitEventTopic(
        topicId: 'income',
        label: 'Income and Financial',
        title: preview,
        narrative: incomeNarrative,
        chatQuestion: 'How can I understand my finances during this event?',
      ),
    ];
    return Stream.value(
      FilmUpcoming(
        sky: _sample(atUtcMs),
        cards: [
          FilmUpcomingCard(
            id: 'upcoming-sun',
            masterTitle: 'A brighter sense of purpose',
            sortAtUtc: time.subtract(const Duration(days: 1)),
            topics: topics,
          ),
          FilmUpcomingCard(
            id: 'upcoming-moon',
            masterTitle: title,
            sortAtUtc: time,
            topics: topics,
            scene: FilmUpcomingScene(
              bodyIds: const [AstrologyPlanet.moon],
              eventAtUtc: time,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Stream<List<FilmSkySample>> read({
    required int atUtcMs,
    required bool includeTimeline,
  }) {
    ephemerisRequests.add(atUtcMs);
    return Stream.value([_sample(atUtcMs)]);
  }
}

final class _HomeFilmDeck implements IFilmUpcomingRepository {
  const _HomeFilmDeck(this.events);
  final _HomeFilmEvents events;

  @override
  Stream<FilmUpcoming> read({required int atUtcMs, required String language}) =>
      events.deck(atUtcMs, language);
}

Widget _testChartScreen() {
  final repository = _EmptyInterpretationRepository();
  final blocs = {
    for (final domain in InterpretationDomain.values)
      domain: InterpretationDeepDiveBloc(
        repository,
        domain,
        const NoopAnalyticsService(),
      ),
  };

  return ChartScreen(
    deepDiveBlocs: blocs,
    currentDomainNotifier: ValueNotifier(InterpretationDomain.summary),
    createRectificationEntry: () =>
        RectificationEntryCubit(FakeRectificationRepository()),
    createLifeMapChart: () => LifeMapChartBloc(FakeLifeMapChartRepository()),
    onSynastryTap: () {},
  );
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
  @override
  Future<int> getUnreadCount() async => 0;

  @override
  Future<NotificationPageEntity> getFeed({
    int page = 1,
    int limit = INotificationRepository.defaultPageSize,
  }) => throw UnimplementedError();

  @override
  Future<void> markRead(String notificationId) => throw UnimplementedError();
}

final class _EmptyInterpretationRepository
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

final class _EmptyJournalRepository implements IJournalRepository {
  @override
  void clearLease() {}

  @override
  Future<void> lock() async {}

  @override
  Future<JournalPinStatus> getPinStatus() async =>
      const JournalPinStatus(set: true, unlocked: true);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

final class _UnusedSocialAuthService implements ISocialAuthService {
  @override
  Future<SocialSignInResult> signIn(SocialAuthProvider provider) =>
      throw UnimplementedError();

  @override
  Future<void> signOut() => throw UnimplementedError();
}
