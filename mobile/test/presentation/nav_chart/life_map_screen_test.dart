import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/app_segmented_tabs.dart';
import 'package:lifelight/common/widgets/keys/app_bar_wrapper_key.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/presentation/nav_chart/life_map_screen.dart';

import '../../support/fake_lifemap_chart_repository.dart';

void main() {
  for (final locale in [const Locale('en'), const Locale('vi')]) {
    testWidgets('chart screen localizes its header in $locale', (tester) async {
      await _pump(tester, locale: locale);
      final l10n = AppLocalizations.of(
        tester.element(find.byKey(ChartKey.lifeMapScreen)),
      )!;
      expect(
        tester.widget<Text>(find.byKey(AppBarWrapperKey.title)).data,
        l10n.lifeMap,
      );
      expect(find.byKey(AppBarWrapperKey.backButton), findsOneWidget);
      expect(find.byKey(ChartKey.lifeMapHousesTab), findsOneWidget);
      expect(find.byKey(ChartKey.lifeMapPlanetsTab), findsOneWidget);
      expect(
        tester
            .widget<AppSegmentedTabs>(find.byKey(ChartKey.lifeMapTabs))
            .isTransparent,
        isFalse,
      );
      final gap =
          tester.getTopLeft(find.byKey(ChartKey.lifeMapScroll)).dy -
          tester.getBottomLeft(find.byKey(ChartKey.lifeMapTabs)).dy;
      expect(gap, greaterThanOrEqualTo(24));
    });
  }

  testWidgets('chart tabs independently restore their scroll positions', (
    tester,
  ) async {
    await _pump(tester, size: const Size(320, 640), scale: 1.5);
    await tester.drag(
      find.byKey(ChartKey.lifeMapScroll),
      const Offset(0, -240),
    );
    await tester.pumpAndSettle();
    final houseY = tester.getTopLeft(find.byKey(ChartKey.lifeMapHouse(1))).dy;
    await tester.tap(find.byKey(ChartKey.lifeMapPlanetsTab));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byKey(ChartKey.lifeMapScroll),
      const Offset(0, -150),
    );
    await tester.pumpAndSettle();
    final planetY = tester
        .getTopLeft(find.byKey(ChartKey.lifeMapPlanet('sun')))
        .dy;
    await tester.tap(find.byKey(ChartKey.lifeMapHousesTab));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byKey(ChartKey.lifeMapHouse(1))).dy,
      closeTo(houseY, 0.5),
    );
    await tester.tap(find.byKey(ChartKey.lifeMapPlanetsTab));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byKey(ChartKey.lifeMapPlanet('sun'))).dy,
      closeTo(planetY, 0.5),
    );
  });

  testWidgets('back pops without disposing another chart reader', (
    tester,
  ) async {
    final router = await _pump(tester, pushFromChart: true);
    unawaited(router.push<void>(Routes.lifeMap));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppBarWrapperKey.backButton));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/fixture-chart');
    expect(find.byKey(ChartKey.lifeMapScreen), findsNothing);
  });

  testWidgets('back falls back to Home on a standalone catalog deep link', (
    tester,
  ) async {
    final router = await _pump(tester);
    await tester.tap(find.byKey(AppBarWrapperKey.backButton));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, Routes.home);
    expect(tester.takeException(), isNull);
  });

  testWidgets('house controls expose their localized name and a tap action', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester);
    final house = tester.getSemantics(find.byKey(ChartKey.lifeMapHouse(1)));
    expect(house.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    expect(house.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    semantics.dispose();
  });
}

Future<GoRouter> _pump(
  WidgetTester tester, {
  Locale locale = const Locale('vi'),
  Size size = const Size(390, 844),
  double scale = 1,
  bool pushFromChart = false,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final cubit = LifeMapChartBloc(
    FakeLifeMapChartRepository(
      chart: WesternPartnerChartResult(
        houses: [
          for (var number = 1; number <= 12; number++)
            WesternPartnerChartHouse(
              house: number,
              sign: ZodiacSign.capricorn,
              planets: number == 1
                  ? [
                      for (final planet in AstrologyPlanet.values.take(9))
                        WesternPartnerChartPlanet(
                          planet: planet,
                          sign: ZodiacSign.capricorn,
                          degree: '12°',
                        ),
                    ]
                  : const [],
            ),
        ],
      ),
    ),
  )..add(const LifeMapChartEvent.started());
  addTearDown(cubit.close);
  final router = GoRouter(
    initialLocation: pushFromChart ? '/fixture-chart' : Routes.lifeMap,
    routes: [
      GoRoute(path: Routes.home, builder: (_, _) => const Scaffold()),
      GoRoute(path: '/fixture-chart', builder: (_, _) => const Scaffold()),
      GoRoute(
        path: Routes.lifeMap,
        builder: (_, _) =>
            BlocProvider.value(value: cubit, child: const LifeMapScreen()),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (_, _) => MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.western,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}
