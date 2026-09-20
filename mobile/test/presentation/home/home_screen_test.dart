import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/bottom_nav/app_bottom_nav.dart';
import 'package:lifelight/common/widgets/keys/app_bottom_nav_key.dart';
import 'package:lifelight/core/bloc/app_language/app_language_bloc.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/conversation/entities/conversation_accepted_seed.dart';
import 'package:lifelight/domain/conversation/entities/conversation_cache_entry.dart';
import 'package:lifelight/domain/conversation/entities/conversation_page.dart';
import 'package:lifelight/domain/conversation/entities/conversation_summary.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';
import 'package:lifelight/domain/conversation/entities/send_message_result.dart';
import 'package:lifelight/domain/conversation/i_conversation_cache.dart';
import 'package:lifelight/domain/conversation/i_conversation_repository.dart';
import 'package:lifelight/domain/notification/entities/notification_page_entity.dart';
import 'package:lifelight/domain/notification/i_notification_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/bloc/conversation_list_bloc.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/keys/conversation_list_key.dart';
import 'package:lifelight/presentation/home_page_view.dart';
import 'package:lifelight/presentation/nav_home/home_screen.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/notification/cubit/notification_badge_cubit.dart';

import '../../support/test_auth_bloc.dart';
import '../../support/conversation_repository_test_stubs.dart';
import '../../support/notification_repository_test_stubs.dart';

void main() {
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

  testWidgets('renders the transit overview and the rectification CTA', (
    tester,
  ) async {
    _setViewport(tester);
    await tester.pumpWidget(_harness(const HomePageView()));
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.transitOverviewBanner), findsOneWidget);
    for (final id in HomeScreen.sampleTransitIds) {
      expect(find.byKey(HomeKey.transitCard(id)), findsOneWidget);
    }
    expect(find.byKey(HomeKey.rectificationCta), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('opens the rectification flow from the CTA', (tester) async {
    _setViewport(tester);
    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(
          path: '/home',
          builder: (context, state) => const Scaffold(body: HomeScreen()),
        ),
        GoRoute(
          path: Routes.rectification,
          builder: (context, state) =>
              const Scaffold(key: _rectificationIntroKey),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(_routedHarness(router));
    await tester.pumpAndSettle();

    final cta = find.byKey(HomeKey.rectificationCta);
    await tester.ensureVisible(cta);
    await tester.tap(cta);
    await tester.pumpAndSettle();

    expect(find.byKey(_rectificationIntroKey), findsOneWidget);
    expect(tester.takeException(), isNull);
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

/// Matches the harness `designSize`; the 800x600 test default is shorter than
/// the phone layout and overflows the ask tab.
void _setViewport(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Widget _harness(Widget child, {int unreadCount = 0}) => ScreenUtilPlusInit(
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
        create: (_) => TestAuthBloc(),
        // The profile tab listens to the language bloc, so every tab that the
        // page view can reach needs it in scope.
        child: BlocProvider<AppLanguageBloc>(
          create: (_) => testAppLanguageBloc(),
          child: BlocProvider<NotificationBadgeCubit>(
            create: (_) => NotificationBadgeCubit(
              _EmptyNotificationRepository(unreadCount),
            )..load(),
            child: child,
          ),
        ),
      ),
    ),
  ),
);

/// Stands in for the rectification intro screen so the CTA's destination can
/// be asserted without composing that whole flow's blocs.
const _rectificationIntroKey = ValueKey<String>('test.rectificationIntro');

/// Routed variant of [_harness] for the tabs that navigate away from Home.
Widget _routedHarness(GoRouter router) => ScreenUtilPlusInit(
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
        create: (_) => NotificationBadgeCubit(_EmptyNotificationRepository(0))
          ..load(),
        child: child ?? const SizedBox.shrink(),
      ),
    ),
  ),
);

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

final class _EmptyNotificationRepository with NoopDeviceTokenRegistration implements INotificationRepository {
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
