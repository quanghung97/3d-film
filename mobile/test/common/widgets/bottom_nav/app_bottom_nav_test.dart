import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/common/widgets/bottom_nav/app_bottom_nav.dart';
import 'package:astara/common/widgets/keys/app_bottom_nav_key.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/l10n/app_localizations.dart';

void main() {
  testWidgets('tabs stay above changing Android system navigation insets', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPadding);
    addTearDown(tester.view.resetViewPadding);
    await tester.pumpWidget(_harness(const AppBottomNav(selectedIndex: 0)));
    for (final inset in [48.0, 72.0]) {
      tester.view.padding = FakeViewPadding(bottom: inset);
      tester.view.viewPadding = FakeViewPadding(bottom: inset);
      await tester.pumpAndSettle();
      final bar = tester.getRect(find.byKey(AppBottomNavKey.bar));
      final tab = tester.getRect(find.byKey(AppBottomNavKey.tab('home')));
      expect(bar.bottom - tab.bottom, greaterThanOrEqualTo(inset + 12));
    }
  });
  testWidgets('renders all six destinations', (tester) async {
    await tester.pumpWidget(_harness(const AppBottomNav(selectedIndex: 0)));
    await tester.pumpAndSettle();

    expect(
      find.byKey(AppBottomNavKey.tab(AppBottomNavDestination.astara3d.name)),
      findsOneWidget,
    );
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
    expect(labels, ['Home', 'Calendar', 'Ask', 'Cycles', 'Profile', '3D']);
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

  testWidgets('keeps six destinations within a narrow viewport', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _harness(const AppBottomNav(selectedIndex: 5), locale: const Locale('de')),
    );
    await tester.pumpAndSettle();

    expect(AppBottomNavDestination.values, hasLength(6));
    expect(tester.takeException(), isNull);
  });

  testWidgets('labels use Figma Bodytext 5/Medium', (tester) async {
    await tester.pumpWidget(_harness(const AppBottomNav(selectedIndex: 0)));
    await tester.pumpAndSettle();

    final context = tester.element(
      find.byKey(AppBottomNavKey.tab(AppBottomNavDestination.home.name)),
    );
    final expected = context.textTheme.body.text5Intrinsic128.medium;
    final style = tester
        .widget<Text>(
          find.byKey(AppBottomNavKey.label(AppBottomNavDestination.home.name)),
        )
        .style!;
    expect(style.fontSize, expected.fontSize);
    expect(style.height, expected.height);
    expect(style.fontWeight, FontWeight.w500);
  });

  testWidgets('the flourish centres the Figma sparkle', (tester) async {
    await tester.pumpWidget(_harness(const AppBottomNav(selectedIndex: 0)));
    await tester.pumpAndSettle();

    final star = tester.widget<SvgPicture>(
      find.byKey(AppBottomNavKey.flourishStar),
    );
    expect(
      (star.bytesLoader as SvgAssetLoader).assetName,
      Assets.icons.iconNavStar.path,
    );
  });

  testWidgets('leaves Figma\'s 33pt below the tabs', (tester) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_harness(const AppBottomNav(selectedIndex: 0)));
    await tester.pumpAndSettle();

    final bar = tester.getRect(find.byKey(AppBottomNavKey.bar));
    final tab = tester.getRect(
      find.byKey(AppBottomNavKey.tab(AppBottomNavDestination.home.name)),
    );
    // Figma `665:6455`: the tab row pads 12pt below the labels, then a 21pt
    // home-indicator band closes the bar.
    expect(bar.bottom - tab.bottom, closeTo(33, 0.5));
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
        index == selected ? 1.0 : 0.55,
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
      find.byKey(AppBottomNavKey.tab(AppBottomNavDestination.calendar.name)),
    );
    await tester.pumpAndSettle();

    expect(taps, [AppBottomNavDestination.calendar.index]);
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
      'Chu kỳ',
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(
              AppBottomNavKey.label(AppBottomNavDestination.astara3d.name),
            ),
          )
          .data,
      '3D',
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
