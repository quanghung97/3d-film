import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/bottom_nav/app_bottom_nav.dart';
import 'package:lifelight/common/widgets/keys/app_bottom_nav_key.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';

void main() {
  testWidgets('renders all five destinations', (tester) async {
    await tester.pumpWidget(_harness(const AppBottomNav(selectedIndex: 0)));
    await tester.pumpAndSettle();

    expect(AppBottomNavDestination.values, hasLength(5));
    for (final destination in AppBottomNavDestination.values) {
      expect(
        find.byKey(AppBottomNavKey.tab(destination.name)),
        findsOneWidget,
        reason: '${destination.name} tab should render',
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('orders and labels the destinations as Figma does', (
    tester,
  ) async {
    await tester.pumpWidget(_harness(const AppBottomNav(selectedIndex: 0)));
    await tester.pumpAndSettle();

    const destinations = AppBottomNavDestination.values;
    final labels = [
      for (final destination in destinations)
        tester
            .widget<Text>(find.byKey(AppBottomNavKey.label(destination.name)))
            .data,
    ];
    expect(labels, ['Home', 'Calendar', 'Ask', 'Chart', 'Profile']);
    final lefts = [
      for (final destination in destinations)
        tester.getTopLeft(find.byKey(AppBottomNavKey.tab(destination.name))).dx,
    ];
    expect(
      lefts,
      [...lefts]..sort(),
      reason: 'tabs render left to right in enum order',
    );
    expect(tester.takeException(), isNull);
  });

  for (var index = 0; index < AppBottomNavDestination.values.length; index++) {
    testWidgets('renders with index $index selected', (tester) async {
      await tester.pumpWidget(_harness(AppBottomNav(selectedIndex: index)));
      await tester.pumpAndSettle();

      expect(find.byKey(AppBottomNavKey.bar), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('only the selected tab renders at full opacity', (tester) async {
    const selected = 2;
    await tester.pumpWidget(
      _harness(const AppBottomNav(selectedIndex: selected)),
    );
    await tester.pumpAndSettle();

    const destinations = AppBottomNavDestination.values;
    for (var index = 0; index < destinations.length; index++) {
      final opacity = tester.widget<Opacity>(
        find.descendant(
          of: find.byKey(AppBottomNavKey.tab(destinations[index].name)),
          matching: find.byType(Opacity),
        ),
      );
      expect(
        opacity.opacity,
        index == selected ? 1.0 : 0.3,
        reason: 'tab $index opacity should reflect selection',
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('reports the tapped destination index', (tester) async {
    final taps = <int>[];
    await tester.pumpWidget(
      _harness(AppBottomNav(selectedIndex: 0, onTap: taps.add)),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(AppBottomNavKey.tab(AppBottomNavDestination.journal.name)),
    );
    await tester.pumpAndSettle();

    expect(taps, [AppBottomNavDestination.journal.index]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('localizes destination labels', (tester) async {
    await tester.pumpWidget(
      _harness(
        const AppBottomNav(selectedIndex: 0),
        locale: const Locale('vi'),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<Text>(
            find.byKey(
              AppBottomNavKey.label(AppBottomNavDestination.home.name),
            ),
          )
          .data,
      'Trang chủ',
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(
              AppBottomNavKey.label(AppBottomNavDestination.chart.name),
            ),
          )
          .data,
      'Biểu đồ',
    );
    expect(tester.takeException(), isNull);
  });
}

Widget _harness(Widget child, {Locale locale = const Locale('en')}) =>
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp(
        theme: AppTheme.western,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(bottomNavigationBar: child),
      ),
    );
