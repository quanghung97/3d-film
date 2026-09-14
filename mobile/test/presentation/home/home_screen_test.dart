import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/bottom_nav/app_bottom_nav.dart';
import 'package:lifelight/common/widgets/keys/app_bottom_nav_key.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/home/home_screen.dart';
import 'package:lifelight/presentation/home/keys/home_key.dart';

void main() {
  testWidgets('renders the background, five tabs, and empty tab bodies', (
    tester,
  ) async {
    await tester.pumpWidget(_harness(const HomeScreen()));
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.screen), findsOneWidget);
    expect(find.byKey(HomeKey.background), findsOneWidget);
    expect(find.byKey(HomeKey.content), findsOneWidget);
    for (final destination in AppBottomNavDestination.values) {
      expect(
        find.byKey(HomeKey.tabBody(destination.name), skipOffstage: false),
        findsOneWidget,
      );
      expect(find.byKey(AppBottomNavKey.tab(destination.name)), findsOneWidget);
    }
    expect(
      tester.widget<IndexedStack>(find.byKey(HomeKey.content)).index,
      AppBottomNavDestination.home.index,
    );
    expect(tester.takeException(), isNull);
  });

  for (final destination in AppBottomNavDestination.values.skip(1)) {
    testWidgets('selects the ${destination.name} tab', (tester) async {
      await tester.pumpWidget(_harness(const HomeScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(AppBottomNavKey.tab(destination.name)));
      await tester.pumpAndSettle();

      expect(
        tester.widget<IndexedStack>(find.byKey(HomeKey.content)).index,
        destination.index,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('delegates Ask navigation when a callback is supplied', (
    tester,
  ) async {
    var askTapped = false;
    await tester.pumpWidget(
      _harness(HomeScreen(onAskPressed: () => askTapped = true)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(AppBottomNavKey.tab('ask')));
    await tester.pumpAndSettle();

    expect(askTapped, isTrue);
  });
}

Widget _harness(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.light,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  ),
);
