import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/core/analytics/analytics_screen.dart';
import 'package:astara/core/analytics/screen_view_tracker.dart';

import 'fake_analytics_service.dart';

void main() {
  late FakeAnalyticsService analytics;
  late ScreenViewTracker tracker;
  late GoRouter router;
  late Route<dynamic> homeRoute;
  late GlobalKey<NavigatorState> rootKey;

  Future<void> pumpApp(WidgetTester tester) async {
    analytics = FakeAnalyticsService();
    rootKey = GlobalKey<NavigatorState>();
    tracker = ScreenViewTracker(
      analytics,
      resolveScreen: (settings) => AnalyticsScreen.values
          .where((screen) => '/${screen.screenName}' == settings.name)
          .firstOrNull,
    );
    router = GoRouter(
      navigatorKey: rootKey,
      observers: [tracker],
      initialLocation: '/home',
      routes: [
        ShellRoute(
          builder: (_, _, child) => child,
          routes: [
            GoRoute(
              path: '/home',
              name: '/home',
              builder: (context, _) {
                homeRoute = ModalRoute.of(context)!;
                return const SizedBox.shrink();
              },
            ),
            GoRoute(
              path: '/transit_detail',
              name: '/transit_detail',
              builder: (_, _) => const SizedBox.shrink(),
            ),
            GoRoute(
              path: '/synastry_envelope',
              name: '/synastry_envelope',
              builder: (_, _) => const SizedBox.shrink(),
            ),
            GoRoute(
              path: '/synastry_reading',
              name: '/synastry_reading',
              builder: (_, _) => const SizedBox.shrink(),
            ),
          ],
        ),
        GoRoute(
          path: '/paywall',
          name: '/paywall',
          builder: (_, _) => const SizedBox.shrink(),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
  }

  testWidgets('reports visible screen once and deduplicates tab selections', (
    tester,
  ) async {
    await pumpApp(tester);
    tracker.setScreen(homeRoute, AnalyticsScreen.home);
    await tester.pump();
    tracker.setScreen(homeRoute, AnalyticsScreen.profile);
    await tester.pump();
    tracker.setScreen(homeRoute, AnalyticsScreen.profile);
    await tester.pump();
    tracker.setScreen(homeRoute, AnalyticsScreen.home);
    await tester.pump();
    expect(analytics.screens, [
      AnalyticsScreen.home,
      AnalyticsScreen.profile,
      AnalyticsScreen.home,
    ]);
  });

  testWidgets('pop restores the selected tab instead of original route name', (
    tester,
  ) async {
    await pumpApp(tester);
    tracker.setScreen(homeRoute, AnalyticsScreen.chart);
    await tester.pump();
    router.push<void>('/transit_detail');
    await tester.pumpAndSettle();
    router.pop();
    await tester.pumpAndSettle();
    expect(analytics.screens, [
      AnalyticsScreen.home,
      AnalyticsScreen.chart,
      AnalyticsScreen.transitDetail,
      AnalyticsScreen.chart,
    ]);
  });

  testWidgets('root paywall hides nested tab updates until returning', (
    tester,
  ) async {
    await pumpApp(tester);
    router.push<void>('/paywall');
    await tester.pumpAndSettle();
    tracker.setScreen(homeRoute, AnalyticsScreen.calendar);
    await tester.pump();
    expect(analytics.screens, [AnalyticsScreen.home, AnalyticsScreen.paywall]);
    router.pop();
    await tester.pumpAndSettle();
    expect(analytics.screens.last, AnalyticsScreen.calendar);
  });

  testWidgets('named PIN modal hides journal list until it is dismissed', (
    tester,
  ) async {
    await pumpApp(tester);
    rootKey.currentState!.push<void>(
      RawDialogRoute<void>(
        settings: const RouteSettings(name: '/journal_pin'),
        pageBuilder: (_, _, _) => const SizedBox.shrink(),
      ),
    );
    await tester.pumpAndSettle();
    tracker.setScreen(homeRoute, AnalyticsScreen.journalList);
    await tester.pump();
    expect(analytics.screens, [
      AnalyticsScreen.home,
      AnalyticsScreen.journalPin,
    ]);
    rootKey.currentState!.pop();
    await tester.pumpAndSettle();
    expect(analytics.screens.last, AnalyticsScreen.journalList);
  });

  testWidgets('unnamed overlays do not duplicate the underlying screen', (
    tester,
  ) async {
    await pumpApp(tester);
    rootKey.currentState!.push<void>(
      RawDialogRoute<void>(pageBuilder: (_, _, _) => const SizedBox.shrink()),
    );
    await tester.pumpAndSettle();
    rootKey.currentState!.pop();
    await tester.pumpAndSettle();
    expect(analytics.screens, [AnalyticsScreen.home]);
  });

  testWidgets('two different conversations count separately under one name', (
    tester,
  ) async {
    await pumpApp(tester);
    final navigator = homeRoute.navigator!;
    for (var count = 0; count < 2; count++) {
      navigator.push<void>(
        MaterialPageRoute<void>(
          settings: const RouteSettings(name: '/conversation_detail'),
          builder: (_) => const SizedBox.shrink(),
        ),
      );
      await tester.pumpAndSettle();
    }
    expect(analytics.screens, [
      AnalyticsScreen.home,
      AnalyticsScreen.conversationDetail,
      AnalyticsScreen.conversationDetail,
    ]);
  });

  testWidgets('a route pushed and removed before paint is not a view', (
    tester,
  ) async {
    await pumpApp(tester);
    final navigator = homeRoute.navigator!;
    final detail = MaterialPageRoute<void>(
      settings: const RouteSettings(name: '/transit_detail'),
      builder: (_) => const SizedBox.shrink(),
    );
    navigator.push<void>(detail);
    navigator.removeRoute(detail);
    await tester.pumpAndSettle();
    expect(analytics.screens, [AnalyticsScreen.home]);
  });

  testWidgets('removing the visible direct route restores its selected tab', (
    tester,
  ) async {
    await pumpApp(tester);
    final navigator = homeRoute.navigator!;
    final detail = MaterialPageRoute<void>(
      settings: const RouteSettings(name: '/transit_detail'),
      builder: (_) => const SizedBox.shrink(),
    );
    navigator.push<void>(detail);
    await tester.pumpAndSettle();
    tracker.setScreen(homeRoute, AnalyticsScreen.chart);
    await tester.pump();
    expect(analytics.screens.last, AnalyticsScreen.transitDetail);
    navigator.removeRoute(detail);
    await tester.pumpAndSettle();
    expect(analytics.screens.last, AnalyticsScreen.chart);
  });

  testWidgets('replacement records reading and returns to home on pop', (
    tester,
  ) async {
    await pumpApp(tester);
    router.push<void>('/synastry_envelope');
    await tester.pumpAndSettle();
    router.pushReplacement<void>('/synastry_reading');
    await tester.pumpAndSettle();
    router.pop();
    await tester.pumpAndSettle();
    expect(analytics.screens, [
      AnalyticsScreen.home,
      AnalyticsScreen.synastryEnvelope,
      AnalyticsScreen.synastryReading,
      AnalyticsScreen.home,
    ]);
  });
}
