import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/common/widgets/app_segmented_tabs.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/presentation/nav_chart/life_map_screen.dart';
import 'package:lifelight/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';

import '../../support/fake_lifemap_chart_repository.dart';

const _lifeMapPath = '/life-map';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final vi = lookupAppLocalizations(const Locale('vi'));

  testWidgets('shows title, back button and both pill tabs', (tester) async {
    _viewport(tester);
    await tester.pumpWidget(_harness());
    await tester.pump();

    expect(find.byKey(ChartKey.lifeMapScreen), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(ChartKey.lifeMapTitle)).data,
      en.lifeMap,
    );
    expect(find.byKey(ChartKey.lifeMapBack), findsOneWidget);
    expect(find.byKey(ChartKey.lifeMapHousesTab), findsOneWidget);
    expect(find.byKey(ChartKey.lifeMapPlanetsTab), findsOneWidget);
    expect(find.byKey(ChartKey.lifeMapScroll), findsOneWidget);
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

  testWidgets('each Life Map tab restores its own scroll position', (
    tester,
  ) async {
    _viewport(tester, size: const Size(320, 640));
    await tester.pumpWidget(_harness(textScaler: const TextScaler.linear(1.5)));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byKey(ChartKey.lifeMapScroll),
      const Offset(0, -240),
    );
    await tester.pumpAndSettle();
    final before = tester.getTopLeft(find.byKey(ChartKey.lifeMapHouse(1))).dy;
    await tester.tap(find.byKey(ChartKey.lifeMapPlanetsTab));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ChartKey.lifeMapHousesTab));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byKey(ChartKey.lifeMapHouse(1))).dy,
      closeTo(before, 0.5),
    );
  });

  testWidgets('localizes title in Vietnamese', (tester) async {
    _viewport(tester);
    await tester.pumpWidget(_harness(locale: const Locale('vi')));
    await tester.pump();

    expect(
      tester.widget<Text>(find.byKey(ChartKey.lifeMapTitle)).data,
      vi.lifeMap,
    );
  });

  group('houses tab', () {
    testWidgets('is selected first and keeps number, title and meaning', (
      tester,
    ) async {
      _viewport(tester);
      await tester.pumpWidget(_harness());
      await tester.pump();

      expect(find.byKey(ChartKey.lifeMapTable), findsOneWidget);
      expect(find.byKey(ChartKey.lifeMapPlanet('sun')), findsNothing);
      expect(
        tester.widget<Text>(find.byKey(ChartKey.lifeMapHouseName(1))).data,
        'House 1',
      );
      expect(
        tester.widget<Text>(find.byKey(ChartKey.lifeMapHouseThemes(1))).data,
        'Meaning 1',
      );
    });

    testWidgets('adds a zodiac icon derived from each house sign', (
      tester,
    ) async {
      _viewport(tester);
      await tester.pumpWidget(_harness(chart: _signedVedicChart()));
      await tester.pump();

      // House 1 is Leo and house 2 is Aries, regardless of house index.
      final leo = tester.widget<SvgPicture>(
        find.byKey(ChartKey.lifeMapHouseZodiac(1)),
      );
      final aries = tester.widget<SvgPicture>(
        find.byKey(ChartKey.lifeMapHouseZodiac(2)),
      );
      expect(
        (leo.bytesLoader as SvgAssetLoader).assetName,
        Assets.icons.zodiac.leo.path,
      );
      expect(
        (aries.bytesLoader as SvgAssetLoader).assetName,
        Assets.icons.zodiac.aries.path,
      );
      expect(
        find.byKey(ChartKey.lifeMapHouseZodiac(3)),
        findsNothing,
        reason: 'a house with no sign gets no invented glyph',
      );
    });
  });

  testWidgets('house glyph, back button and title are accessible', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    _viewport(tester);
    await tester.pumpWidget(_harness(chart: _signedVedicChart()));
    await tester.pump();

    expect(
      tester.getSemantics(find.byKey(ChartKey.lifeMapHouseZodiac(1))).label,
      en.vedicZodiacSignSimha,
      reason: 'the glyph announces the real sign, in the chart vocabulary',
    );
    expect(
      tester.getSemantics(find.byKey(ChartKey.lifeMapBack)).label,
      MaterialLocalizations.of(
        tester.element(find.byKey(ChartKey.lifeMapScreen)),
      ).backButtonTooltip,
    );
    expect(
      tester
          .getSemantics(find.byKey(ChartKey.lifeMapTitle))
          .flagsCollection
          .isHeader,
      isTrue,
    );
    handle.dispose();
  });

  group('planets tab', () {
    testWidgets('lists the nine bodies with real positions', (tester) async {
      _viewport(tester);
      await tester.pumpWidget(_harness(chart: _signedVedicChart()));
      await tester.pump();
      await tester.tap(find.byKey(ChartKey.lifeMapPlanetsTab));
      await tester.pump();

      expect(find.byKey(ChartKey.lifeMapTable), findsNothing);
      expect(
        tester.widget<Text>(find.byKey(ChartKey.lifeMapPlanetName('sun'))).data,
        'Sun',
      );
      expect(
        tester
            .widget<Text>(find.byKey(ChartKey.lifeMapPlanetPosition('sun')))
            .data,
        en.chartLifeMapPlanetPosition('Simha', '12°', en.lifeMapHouseNumber(1)),
      );
      expect(
        tester
            .widget<Text>(find.byKey(ChartKey.lifeMapPlanetMansion('sun')))
            .data,
        en.chartLifeMapNakshatra('Magha', '2'),
      );
      expect(find.byKey(ChartKey.lifeMapPlanet('moon')), findsOneWidget);
    });

    testWidgets('Western tab uses node names and lunar mansion copy', (
      tester,
    ) async {
      _viewport(tester);
      await tester.pumpWidget(_harness(chart: _westernChart()));
      await tester.pump();
      await tester.tap(find.byKey(ChartKey.lifeMapPlanetsTab));
      await tester.pump();

      expect(
        tester
            .widget<Text>(find.byKey(ChartKey.lifeMapPlanetName('rahu')))
            .data,
        'North Node',
      );
      expect(
        tester
            .widget<Text>(find.byKey(ChartKey.lifeMapPlanetMansion('rahu')))
            .data,
        en.chartLifeMapLunarMansion('Al-Zubana', '3'),
      );
      expect(
        tester
            .widget<Text>(find.byKey(ChartKey.lifeMapPlanetName('ketu')))
            .data,
        'South Node',
      );
    });

    testWidgets('localizes the node names in Vietnamese Western chart', (
      tester,
    ) async {
      _viewport(tester);
      await tester.pumpWidget(
        _harness(chart: _westernChart(), locale: const Locale('vi')),
      );
      await tester.pump();
      await tester.tap(find.byKey(ChartKey.lifeMapPlanetsTab));
      await tester.pump();

      expect(
        tester
            .widget<Text>(find.byKey(ChartKey.lifeMapPlanetName('rahu')))
            .data,
        vi.transitDetailWesternNorthNode,
      );
    });

    testWidgets('missing values show an em dash, not a guess', (tester) async {
      _viewport(tester);
      await tester.pumpWidget(
        _harness(
          chart: const VedicPartnerChartResult(
            houses: [
              VedicPartnerChartHouse(
                house: 4,
                planets: [
                  VedicPartnerChartPlanet(planet: AstrologyPlanet.moon),
                ],
              ),
            ],
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.byKey(ChartKey.lifeMapPlanetsTab));
      await tester.pump();

      expect(
        tester
            .widget<Text>(find.byKey(ChartKey.lifeMapPlanetMansion('moon')))
            .data,
        '—',
      );
      expect(find.byKey(ChartKey.lifeMapPlanet('sun')), findsNothing);
    });

    testWidgets('shows the empty state when no body is placed', (tester) async {
      _viewport(tester);
      await tester.pumpWidget(
        _harness(
          chart: const VedicPartnerChartResult(
            houses: [VedicPartnerChartHouse(house: 1, planets: [])],
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.byKey(ChartKey.lifeMapPlanetsTab));
      await tester.pump();

      expect(find.byKey(ChartKey.lifeMapPlanetEmpty), findsOneWidget);
    });

    testWidgets('each row exposes one accessible label', (tester) async {
      final handle = tester.ensureSemantics();
      _viewport(tester);
      await tester.pumpWidget(_harness(chart: _signedVedicChart()));
      await tester.pump();
      await tester.tap(find.byKey(ChartKey.lifeMapPlanetsTab));
      await tester.pump();

      final label = tester
          .getSemantics(find.byKey(ChartKey.lifeMapPlanet('sun')))
          .label;
      expect(label, contains('Sun'));
      expect(label, contains(en.chartLifeMapNakshatra('Magha', '2')));
      handle.dispose();
    });
  });

  group('async states on either tab', () {
    for (final planets in [false, true]) {
      final tab = planets ? 'planets' : 'houses';

      Future<void> open(
        WidgetTester tester,
        FakeLifeMapChartRepository repo,
      ) async {
        _viewport(tester);
        await tester.pumpWidget(_harness(repository: repo));
        await tester.pump();
        if (planets) {
          await tester.tap(find.byKey(ChartKey.lifeMapPlanetsTab));
          await tester.pump();
        }
      }

      testWidgets('loading on $tab keeps title and tabs', (tester) async {
        final gate = Completer<void>();
        await open(
          tester,
          FakeLifeMapChartRepository()..pendingLoad = gate.future,
        );

        expect(find.byKey(ChartKey.lifeMapTableSkeleton), findsOneWidget);
        expect(find.byKey(ChartKey.lifeMapPlanetsTab), findsOneWidget);
        gate.complete();
        await tester.pump();
      });

      testWidgets('failure on $tab retries', (tester) async {
        final repo = FakeLifeMapChartRepository()
          ..failure = const AppFailure(AppFailureReason.network);
        await open(tester, repo);

        expect(find.byKey(ChartKey.lifeMapChartRetry), findsOneWidget);
        repo.failure = null;
        await tester.tap(find.byKey(ChartKey.lifeMapChartRetry));
        await tester.pump();
        await tester.pump();

        expect(repo.loadCallCount, 2);
        expect(find.byKey(ChartKey.lifeMapChartRetry), findsNothing);
      });

      testWidgets('empty on $tab shows the status message', (tester) async {
        await open(tester, FakeLifeMapChartRepository()..chart = null);

        expect(find.byKey(ChartKey.lifeMapChartStatusMessage), findsOneWidget);
      });
    }
  });

  group('back', () {
    testWidgets('pops to the previous route', (tester) async {
      _viewport(tester);
      late GoRouter router;
      await tester.pumpWidget(
        _harness(pushFromChart: true, onRouter: (value) => router = value),
      );
      await tester.pump();
      unawaited(router.push(_lifeMapPath));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ChartKey.lifeMapBack));
      await tester.pumpAndSettle();

      expect(find.byKey(ChartKey.lifeMapScreen), findsNothing);
      expect(find.byKey(_chartMarker), findsOneWidget);
    });

    testWidgets('falls back to home on a deep link with no stack', (
      tester,
    ) async {
      _viewport(tester);
      await tester.pumpWidget(_harness());
      await tester.pump();
      await tester.tap(find.byKey(ChartKey.lifeMapBack));
      await tester.pumpAndSettle();

      expect(find.byKey(ChartKey.lifeMapScreen), findsNothing);
      expect(find.byKey(_homeMarker), findsOneWidget);
    });
  });

  group('layout', () {
    for (final planets in [false, true]) {
      testWidgets(
        'narrow 320 with text scale 1.5 does not overflow (planets=$planets)',
        (tester) async {
          _viewport(tester, size: const Size(320, 640));
          await tester.pumpWidget(
            _harness(
              chart: _signedVedicChart(),
              textScaler: const TextScaler.linear(1.5),
              locale: const Locale('vi'),
            ),
          );
          await tester.pump();
          if (planets) {
            await tester.tap(find.byKey(ChartKey.lifeMapPlanetsTab));
            await tester.pump();
          }
          await tester.drag(
            find.byKey(ChartKey.lifeMapScroll),
            const Offset(0, -600),
          );
          await tester.pump();

          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets('wide viewport renders without overflow', (tester) async {
      _viewport(tester, size: const Size(900, 700));
      await tester.pumpWidget(_harness(chart: _signedVedicChart()));
      await tester.pump();
      await tester.tap(find.byKey(ChartKey.lifeMapPlanetsTab));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.byKey(ChartKey.lifeMapPlanet('ketu')), findsOneWidget);
    });
  });
}

const _chartMarker = ValueKey<String>('test.chartMarker');
const _homeMarker = ValueKey<String>('test.homeMarker');

PartnerChartResult _signedVedicChart() => const VedicPartnerChartResult(
  houses: [
    VedicPartnerChartHouse(
      house: 1,
      sanskrit: 'House 1',
      meaning: 'Meaning 1',
      sign: ZodiacSign.leo,
      planets: [
        VedicPartnerChartPlanet(
          planet: AstrologyPlanet.sun,
          sign: ZodiacSign.leo,
          degree: '12°',
          nakshatra: 'Magha',
          pada: 2,
        ),
        VedicPartnerChartPlanet(
          planet: AstrologyPlanet.moon,
          sign: ZodiacSign.leo,
          degree: '3°',
          nakshatra: 'Magha',
          pada: 1,
        ),
      ],
    ),
    VedicPartnerChartHouse(
      house: 2,
      sanskrit: 'House 2',
      meaning: 'Meaning 2',
      sign: ZodiacSign.aries,
      planets: [
        VedicPartnerChartPlanet(planet: AstrologyPlanet.mercury),
        VedicPartnerChartPlanet(planet: AstrologyPlanet.venus),
        VedicPartnerChartPlanet(planet: AstrologyPlanet.mars),
        VedicPartnerChartPlanet(planet: AstrologyPlanet.jupiter),
        VedicPartnerChartPlanet(planet: AstrologyPlanet.saturn),
        VedicPartnerChartPlanet(planet: AstrologyPlanet.rahu),
        VedicPartnerChartPlanet(planet: AstrologyPlanet.ketu),
      ],
    ),
    VedicPartnerChartHouse(house: 3, sanskrit: 'House 3', meaning: 'Meaning 3'),
  ],
);

PartnerChartResult _westernChart() => const WesternPartnerChartResult(
  houses: [
    WesternPartnerChartHouse(
      house: 2,
      sign: ZodiacSign.leo,
      planets: [
        WesternPartnerChartPlanet(
          planet: AstrologyPlanet.rahu,
          sign: ZodiacSign.leo,
          degree: '3°',
          lunarMansion: 'Al-Zubana',
          mansionQuarter: 3,
        ),
        WesternPartnerChartPlanet(
          planet: AstrologyPlanet.ketu,
          sign: ZodiacSign.aquarius,
          degree: '3°',
        ),
      ],
    ),
  ],
);

Widget _harness({
  Locale locale = const Locale('en'),
  TextScaler textScaler = TextScaler.noScaling,
  FakeLifeMapChartRepository? repository,
  PartnerChartResult? chart,
  bool pushFromChart = false,
  void Function(GoRouter router)? onRouter,
}) {
  final repo = repository ?? FakeLifeMapChartRepository(chart: chart);
  final router = GoRouter(
    initialLocation: pushFromChart ? '/chart' : _lifeMapPath,
    routes: [
      GoRoute(
        path: Routes.home,
        builder: (_, _) => const SizedBox(key: _homeMarker),
      ),
      GoRoute(
        path: '/chart',
        builder: (_, _) => const SizedBox(key: _chartMarker),
      ),
      GoRoute(
        path: _lifeMapPath,
        builder: (_, _) => BlocProvider(
          create: (_) =>
              LifeMapChartBloc(repo)..add(const LifeMapChartEvent.started()),
          child: const LifeMapScreen(),
        ),
      ),
    ],
  );
  onRouter?.call(router);
  return ScreenUtilPlusInit(
    designSize: const Size(390, 844),
    builder: (context, _) => MaterialApp.router(
      routerConfig: router,
      theme: AppTheme.western,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: textScaler),
        child: child!,
      ),
    ),
  );
}

void _viewport(WidgetTester tester, {Size size = const Size(390, 844)}) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
