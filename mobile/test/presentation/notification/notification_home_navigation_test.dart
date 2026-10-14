import 'dart:async';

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
import 'package:lifelight/core/analytics/noop_analytics_service.dart';
import 'package:lifelight/core/auth/i_social_auth_service.dart';
import 'package:lifelight/core/bloc/app_language/app_language_bloc.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/conversation/entities/conversation_cache_entry.dart';
import 'package:lifelight/domain/conversation/entities/conversation_summary.dart';
import 'package:lifelight/domain/conversation/i_conversation_cache.dart';
import 'package:lifelight/domain/journal/entities/journal_pin_status.dart';
import 'package:lifelight/domain/journal/i_journal_repository.dart';
import 'package:lifelight/domain/notification/entities/notification_action.dart';
import 'package:lifelight/domain/notification/entities/notification_entity.dart';
import 'package:lifelight/domain/notification/entities/notification_page_entity.dart';
import 'package:lifelight/domain/notification/i_notification_repository.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_calendar/cubit/calendar_view_cubit.dart';
import 'package:lifelight/presentation/notification/cubit/notification_badge_cubit.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/bloc/conversation_list_bloc.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/keys/conversation_list_key.dart';
import 'package:lifelight/presentation/nav_home/bloc/interpretation_deep_dive/interpretation_deep_dive_bloc.dart';
import 'package:lifelight/presentation/nav_home/cubit/home_page_controller_cubit.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/nav_journal/bloc/journal_gate_bloc.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/bloc/journal_list_bloc.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';
import 'package:lifelight/presentation/notification/bloc/notification_list_bloc.dart';
import 'package:lifelight/presentation/notification/keys/notification_key.dart';
import 'package:lifelight/presentation/notification/notification_navigation_service.dart';

import '../../support/home_dependencies_fixture.dart';
import '../../support/notification_action_journey_harness.dart';
import '../../support/notification_repository_test_stubs.dart';
import '../../support/test_auth_bloc.dart';

void main() => notificationHomeNavigationJourneyTests();

void notificationHomeNavigationJourneyTests() {
  for (final ownedPush in [false, true]) {
    testWidgets('Home action stays put (owned push: $ownedPush)', (
      tester,
    ) async {
      final harness = await _pump(tester);
      await tester.tap(find.byKey(AppBottomNavKey.tab('calendar')));
      await _frames(tester);
      harness.router.push<void>(Routes.notifications);
      await _frames(tester);
      final configuration = harness.router.routerDelegate.currentConfiguration;
      if (ownedPush) {
        await harness.navigation.followPushData(
          rootNavigatorKey.currentContext!,
          {'notificationId': 'home-notice', 'type': 'ask-answered'},
        );
      } else {
        await tester.tap(find.byKey(NotificationKey.turnItem('home-notice')));
      }
      await _frames(tester);
      expect(find.byKey(NotificationKey.screen), findsOneWidget);
      expect(
        harness.router.routerDelegate.currentConfiguration,
        same(configuration),
      );
      expect(harness.pages.state.page, AppBottomNavDestination.calendar.index);
      expect(
        harness.notifications.reads,
        ownedPush ? isEmpty : ['home-notice'],
      );
    });
  }

  testWidgets('legacy Home push does not dismiss Notifications', (
    tester,
  ) async {
    final harness = await _pump(tester);
    harness.router.push<void>(Routes.notifications);
    await _frames(tester);
    await harness.navigation.followPushData(rootNavigatorKey.currentContext!, {
      'type': 'vedic-tip',
    });
    await _frames(tester);
    expect(find.byKey(NotificationKey.screen), findsOneWidget);
    expect(harness.router.state.uri.path, Routes.notifications);
  });

  for (final source in ['feed', 'push', 'legacy']) {
    testWidgets('Letters selects retained Home from $source', (tester) async {
      final harness = await _pump(tester);
      harness.calendar.monthChanged(2);
      final month = harness.calendar.state.month;
      harness.router.push<void>(Routes.notifications);
      await _frames(tester);
      final calls = harness.conversations.listCalls;
      if (source == 'feed') {
        await tester.tap(
          find.byKey(NotificationKey.turnItem('letters-notice')),
        );
      } else {
        unawaited(
          harness.navigation.followPushData(rootNavigatorKey.currentContext!, {
            'type': 'ask-answered',
            if (source == 'push') 'notificationId': 'letters-notice',
          }),
        );
      }
      await _frames(tester);
      _expectRetainedHome(tester, harness, AppBottomNavDestination.ask);
      expect(harness.calendar.state.month, month);
      expect(harness.conversations.listCalls, calls + 1);
      expect(harness.conversations.reads, 0);
      expect(
        find.byKey(ConversationListKey.unreadConversation('sealed-ask')),
        findsOneWidget,
      );

      final refreshed = harness.conversations.listCalls;
      unawaited(
        harness.navigation.followPushData(rootNavigatorKey.currentContext!, {
          'type': 'ask-answered',
        }),
      );
      await _frames(tester);
      _expectRetainedHome(tester, harness, AppBottomNavDestination.ask);
      expect(harness.conversations.listCalls, refreshed + 1);
    });
  }

  testWidgets(
    'Journal selects retained Calendar and gates every locked arrival',
    (tester) async {
      final harness = await _pump(tester);
      harness.router.push<void>(Routes.notifications);
      await _frames(tester);
      await tester.tap(find.byKey(NotificationKey.turnItem('journal-notice')));
      await _frames(tester);
      _expectRetainedHome(tester, harness, AppBottomNavDestination.calendar);
      expect(harness.calendar.state.tab, CalendarTab.journal);
      expect(find.byKey(NavJournalKey.pinScreen), findsOneWidget);
      expect(find.byKey(NavJournalKey.listScreen), findsNothing);

      unawaited(
        harness.navigation.followPushData(rootNavigatorKey.currentContext!, {
          'type': 'practice_reminder',
        }),
      );
      await _frames(tester);
      _expectRetainedHome(tester, harness, AppBottomNavDestination.calendar);
      expect(find.byKey(NavJournalKey.pinScreen), findsOneWidget);

      unawaited(
        harness.navigation.followPushData(rootNavigatorKey.currentContext!, {
          'type': 'ask-answered',
        }),
      );
      await _frames(tester);
      _expectRetainedHome(tester, harness, AppBottomNavDestination.ask);
      expect(find.byKey(NavJournalKey.pinScreen), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Letters reveals Home under nested and root overlays', (
    tester,
  ) async {
    final harness = await _pump(tester);
    final context = tester.element(find.byKey(HomeKey.content));
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: SizedBox.shrink()),
      ),
    );
    harness.router.push<void>(Routes.notifications);
    await _frames(tester);
    unawaited(
      harness.navigation.followPushData(rootNavigatorKey.currentContext!, {
        'type': 'ask-answered',
      }),
    );
    await _frames(tester);
    _expectRetainedHome(tester, harness, AppBottomNavDestination.ask);
    expect(harness.router.canPop(), isFalse);
  });

  testWidgets('a blocked overlay does not replace the retained Home', (
    tester,
  ) async {
    final harness = await _pump(tester);
    Navigator.of(rootNavigatorKey.currentContext!).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const PopScope(
          canPop: false,
          child: Scaffold(body: SizedBox.shrink()),
        ),
      ),
    );
    await _frames(tester);
    unawaited(
      harness.navigation.followPushData(rootNavigatorKey.currentContext!, {
        'type': 'ask-answered',
      }),
    );
    await _frames(tester);
    expect(harness.pages.state.page, AppBottomNavDestination.home.index);
    expect(harness.router.canPop(), isTrue);
    expect(find.byKey(HomeKey.screen, skipOffstage: false), findsOneWidget);
    expect(harness.controller.hasClients, isTrue);
  });

  testWidgets('session reset cancels tab selection while revealing Home', (
    tester,
  ) async {
    final harness = await _pump(tester);
    harness.router.push<void>(Routes.notifications);
    await _frames(tester);
    final following = harness.navigation.followPushData(
      rootNavigatorKey.currentContext!,
      {'type': 'ask-answered'},
    );
    harness.navigation.resetSession();
    await _frames(tester);
    await following;
    expect(harness.pages.state.page, AppBottomNavDestination.home.index);
    expect(harness.controller.hasClients, isTrue);
  });

  testWidgets('direct notification arrival falls back when Home is absent', (
    tester,
  ) async {
    final harness = await _pump(tester);
    harness.router.go(Routes.notifications);
    await _frames(tester);
    expect(find.byKey(HomeKey.screen, skipOffstage: false), findsNothing);
    await tester.tap(find.byKey(NotificationKey.turnItem('letters-notice')));
    await _frames(tester);
    expect(find.byKey(HomeKey.screen), findsOneWidget);
    expect(harness.router.state.uri.path, Routes.conversationList);
    expect(
      tester.widget<PageView>(find.byKey(HomeKey.content)).controller!.page,
      AppBottomNavDestination.ask.index.toDouble(),
    );
  });
}

void _expectRetainedHome(
  WidgetTester tester,
  _Harness harness,
  AppBottomNavDestination destination,
) {
  final content = find.byKey(HomeKey.content);
  expect(content, findsOneWidget);
  expect(find.byKey(HomeKey.screen, skipOffstage: false), findsOneWidget);
  expect(tester.widget<PageView>(content).controller, same(harness.controller));
  expect(
    tester.element(content).read<HomePageControllerCubit>(),
    same(harness.pages),
  );
  expect(
    tester.element(content).read<CalendarViewCubit>(),
    same(harness.calendar),
  );
  expect(harness.pages.state.page, destination.index);
  expect(harness.controller.page, destination.index.toDouble());
  expect(find.byKey(NotificationKey.screen), findsNothing);
}

Future<void> _frames(WidgetTester tester) async {
  for (var frame = 0; frame < 24; frame++) {
    await tester.pump(const Duration(milliseconds: 40));
  }
}

Future<_Harness> _pump(WidgetTester tester) async {
  await sl.reset();
  tester.view
    ..physicalSize = const Size(430, 932)
    ..devicePixelRatio = 1
    ..viewPadding = const FakeViewPadding(top: 59, bottom: 34)
    ..padding = const FakeViewPadding(top: 59, bottom: 34);
  addTearDown(tester.view.reset);
  final notifications = _Notifications();
  final navigation = NotificationNavigationService(notifications);
  final conversations = JourneyConversations();
  final journal = _Journal();
  final auth = TestAuthBloc(
    user: const UserEntity(
      id: 'test-user',
      isNewUser: false,
      hasCompletedOnboarding: true,
      hasJournalPin: true,
      language: 'en',
      mode: AstrologyMode.western,
    ),
  );
  final dependencies = homeDependenciesFixture(
    journalRepository: journal,
    notificationRepository: notifications,
  );
  sl.registerSingleton<INotificationRepository>(notifications);
  sl.registerSingleton<NotificationNavigationService>(navigation);
  sl.registerSingleton<IJournalRepository>(journal);
  sl.registerFactory(dependencies.createNotificationStatus);
  sl.registerFactory(dependencies.createHomeTransit);
  sl.registerFactory(dependencies.createUpcomingTransits);
  sl.registerFactory(dependencies.createCalendarMuhurta);
  sl.registerFactory(dependencies.createRectificationEntry);
  sl.registerFactory(dependencies.createSynastryWorkflow);
  sl.registerFactory(dependencies.createAddressSearch);
  sl.registerFactory(dependencies.createUserProfile);
  sl.registerFactory(dependencies.createInterpretationPreferences);
  sl.registerFactory(dependencies.createLifeMapChart);
  sl.registerFactoryParam<
    InterpretationDeepDiveBloc,
    InterpretationDomain,
    void
  >((domain, _) => dependencies.createDeepDive(domain));
  sl.registerFactoryParam<ConversationListBloc, String, void>(
    (owner, _) => ConversationListBloc(conversations, _Cache(), owner),
  );
  sl.registerFactory(
    () =>
        JournalGateBloc(journal, _Social(), auth, const NoopAnalyticsService()),
  );
  sl.registerFactory(() => JournalListBloc(journal));
  sl.registerFactory(() => NotificationListBloc(notifications));
  // The shell resolves the badge independently of Home's dependency bundle.
  sl.registerFactory(() => NotificationBadgeCubit(notifications));
  final language = testAppLanguageBloc();
  final router = buildAppRouter(auth)..go(Routes.home);
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    router.dispose();
    await auth.close();
    await language.close();
    await sl.reset();
  });
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: auth),
        BlocProvider<AppLanguageBloc>.value(value: language),
      ],
      child: ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp.router(
          theme: AppTheme.western,
          locale: const Locale('en'),
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    ),
  );
  await _frames(tester);
  final content = find.byKey(HomeKey.content);
  return _Harness(
    router,
    navigation,
    notifications,
    conversations,
    tester.widget<PageView>(content).controller!,
    tester.element(content).read<HomePageControllerCubit>(),
    tester.element(content).read<CalendarViewCubit>(),
  );
}

final class _Harness {
  _Harness(
    this.router,
    this.navigation,
    this.notifications,
    this.conversations,
    this.controller,
    this.pages,
    this.calendar,
  );
  final GoRouter router;
  final NotificationNavigationService navigation;
  final _Notifications notifications;
  final JourneyConversations conversations;
  final PageController controller;
  final HomePageControllerCubit pages;
  final CalendarViewCubit calendar;
}

final class _Notifications
    with NoopDeviceTokenRegistration
    implements INotificationRepository {
  final reads = <String>[];
  final notices = [
    NotificationEntity(
      id: 'home-notice',
      type: NotificationType.askAnswered,
      title: 'Home notice',
      body: 'Controlled fixture',
      createdAt: DateTime.now(),
      action: const NotificationAction(
        version: 1,
        type: NotificationActionType.home,
      ),
    ),
    NotificationEntity(
      id: 'letters-notice',
      type: NotificationType.askAnswered,
      title: 'Letters notice',
      body: 'Controlled fixture',
      createdAt: DateTime.now(),
    ),
    NotificationEntity(
      id: 'journal-notice',
      type: NotificationType.practiceReminder,
      title: 'Journal notice',
      body: 'Controlled fixture',
      createdAt: DateTime.now(),
    ),
  ];
  @override
  Future<NotificationEntity> getNotification(String notificationId) async =>
      notices.singleWhere((notice) => notice.id == notificationId);
  @override
  Future<int> getUnreadCount() async => 3;
  @override
  Future<NotificationPageEntity> getFeed({
    int page = 1,
    int limit = 20,
  }) async =>
      NotificationPageEntity(notifications: notices, hasNextPage: false);
  @override
  Future<void> markRead(String notificationId) async =>
      reads.add(notificationId);
}

final class _Journal implements IJournalRepository {
  @override
  Future<JournalPinStatus> getPinStatus() async =>
      const JournalPinStatus(set: true, unlocked: false);
  @override
  void clearLease() {}
  @override
  Future<void> lock() async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

final class _Social implements ISocialAuthService {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

final class _Cache implements IConversationCache {
  @override
  Future<List<ConversationCacheEntry>> readRecent({
    required String ownerUserId,
  }) async => [];
  @override
  Future<void> upsertSummaries({
    required String ownerUserId,
    required List<ConversationSummary> summaries,
  }) async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
