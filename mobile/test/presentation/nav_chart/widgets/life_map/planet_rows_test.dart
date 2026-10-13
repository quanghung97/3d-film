import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_map/extensions/partner_chart_result_life_map.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_map/widgets/life_map_planet_rows.dart';
import 'package:lifelight/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));

  group('lifeMapPlanetRows', () {
    test('keeps the classic nine in screenshot order and flattens houses', () {
      final rows = _vedicChart().lifeMapPlanetRows(en);

      expect(rows.map((row) => row.planet), [
        AstrologyPlanet.sun,
        AstrologyPlanet.moon,
        AstrologyPlanet.mercury,
        AstrologyPlanet.venus,
        AstrologyPlanet.mars,
        AstrologyPlanet.jupiter,
        AstrologyPlanet.saturn,
        AstrologyPlanet.rahu,
        AstrologyPlanet.ketu,
      ]);
      final sun = rows.first;
      expect(
        sun.position,
        en.chartLifeMapPlanetPosition(
          'Simha',
          '12°10′',
          en.lifeMapHouseNumber(9),
        ),
      );
      expect(sun.mansion, en.chartLifeMapNakshatra('Magha', '2'));
    });

    test('drops outer planets and unknown bodies', () {
      final rows = _vedicChart().lifeMapPlanetRows(en);
      expect(
        rows.map((row) => row.planet),
        isNot(contains(AstrologyPlanet.uranus)),
      );
      expect(
        rows.map((row) => row.planet),
        isNot(contains(AstrologyPlanet.unknown)),
      );
    });

    test('shows an em dash for every missing value, never a guess', () {
      const chart = VedicPartnerChartResult(
        houses: [
          VedicPartnerChartHouse(
            house: 4,
            planets: [VedicPartnerChartPlanet(planet: AstrologyPlanet.moon)],
          ),
        ],
      );
      final row = chart.lifeMapPlanetRows(en).single;

      expect(
        row.position,
        en.chartLifeMapPlanetPosition('—', '—', en.lifeMapHouseNumber(4)),
      );
      expect(row.mansion, '—');
    });

    test('uses node names and lunar mansions in Western mode', () {
      const chart = WesternPartnerChartResult(
        houses: [
          WesternPartnerChartHouse(
            house: 2,
            planets: [
              WesternPartnerChartPlanet(
                planet: AstrologyPlanet.rahu,
                sign: ZodiacSign.leo,
                degree: '3°',
                lunarMansion: 'Al-Zubana',
                mansionQuarter: 3,
              ),
            ],
          ),
        ],
      );
      final row = chart.lifeMapPlanetRows(en).single;

      expect(row.name, 'North Node');
      expect(
        row.position,
        en.chartLifeMapPlanetPosition('Leo', '3°', en.lifeMapHouseNumber(2)),
      );
      expect(row.mansion, en.chartLifeMapLunarMansion('Al-Zubana', '3'));
    });
  });

  group('LifeMapPlanetRows', () {
    testWidgets('renders one keyed row per known body', (tester) async {
      _viewport(tester);
      await tester.pumpWidget(
        _harness(
          LifeMapChartState(
            status: AppBlocStatus.success,
            chart: _vedicChart(),
          ),
        ),
      );
      await tester.pump();

      for (final planet in _classic) {
        expect(find.byKey(ChartKey.lifeMapPlanet(planet.name)), findsOneWidget);
      }
      expect(find.byKey(ChartKey.lifeMapPlanet('uranus')), findsNothing);
      expect(find.byKey(ChartKey.lifeMapPlanetEmpty), findsNothing);
    });

    testWidgets('shows the empty state when no known body is placed', (
      tester,
    ) async {
      _viewport(tester);
      await tester.pumpWidget(
        _harness(
          const LifeMapChartState(
            status: AppBlocStatus.success,
            chart: VedicPartnerChartResult(
              houses: [VedicPartnerChartHouse(house: 1, planets: [])],
            ),
          ),
        ),
      );
      await tester.pump();

      final empty = find.byKey(ChartKey.lifeMapPlanetEmpty);
      expect(empty, findsOneWidget);
      expect(tester.widget<Text>(empty).data, en.chartLifeMapPlanetsEmpty);
    });
  });
}

const _classic = [
  AstrologyPlanet.sun,
  AstrologyPlanet.moon,
  AstrologyPlanet.mercury,
  AstrologyPlanet.venus,
  AstrologyPlanet.mars,
  AstrologyPlanet.jupiter,
  AstrologyPlanet.saturn,
  AstrologyPlanet.rahu,
  AstrologyPlanet.ketu,
];

/// Planets are deliberately scattered out of canonical order across houses.
PartnerChartResult _vedicChart() => VedicPartnerChartResult(
  houses: [
    for (var number = 1; number <= 12; number++)
      VedicPartnerChartHouse(
        house: number,
        planets: [
          for (final entry in _placements.entries)
            if (entry.value == number)
              VedicPartnerChartPlanet(
                planet: entry.key,
                sign: entry.key == AstrologyPlanet.sun
                    ? ZodiacSign.leo
                    : ZodiacSign.aries,
                degree: entry.key == AstrologyPlanet.sun ? '12°10′' : '1°',
                nakshatra: entry.key == AstrologyPlanet.sun
                    ? 'Magha'
                    : 'Ashwini',
                pada: entry.key == AstrologyPlanet.sun ? 2 : 1,
              ),
          if (number == 5)
            const VedicPartnerChartPlanet(planet: AstrologyPlanet.uranus),
          if (number == 6) const VedicPartnerChartPlanet(),
        ],
      ),
  ],
);

const _placements = {
  AstrologyPlanet.ketu: 2,
  AstrologyPlanet.sun: 9,
  AstrologyPlanet.moon: 4,
  AstrologyPlanet.mars: 4,
  AstrologyPlanet.mercury: 10,
  AstrologyPlanet.venus: 11,
  AstrologyPlanet.jupiter: 7,
  AstrologyPlanet.saturn: 8,
  AstrologyPlanet.rahu: 12,
};

Widget _harness(LifeMapChartState state) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: SingleChildScrollView(
        child: LifeMapPlanetRows(chartState: state, onRetry: () {}),
      ),
    ),
  ),
);

void _viewport(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(390, 1200)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
