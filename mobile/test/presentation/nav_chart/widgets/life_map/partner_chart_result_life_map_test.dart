import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_map/extensions/partner_chart_result_life_map.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final vi = lookupAppLocalizations(const Locale('vi'));

  test(
    'Vedic rows keep original house facts and every occupant after sorting',
    () {
      const sun = VedicPartnerChartPlanet(
        planet: AstrologyPlanet.sun,
        sign: ZodiacSign.leo,
        degree: '12°',
        nakshatra: 'Magha',
        pada: 2,
        status: 'Original status',
      );
      const outer = VedicPartnerChartPlanet(
        planet: AstrologyPlanet.uranus,
        degree: '19°',
      );
      const unknown = VedicPartnerChartPlanet(degree: '27°');
      const chart = VedicPartnerChartResult(
        houses: [
          VedicPartnerChartHouse(
            house: 9,
            sanskrit: 'Dharma',
            meaning: 'Original ninth meaning',
            sign: ZodiacSign.leo,
            planets: [sun, outer, unknown],
          ),
          VedicPartnerChartHouse(house: 2, planets: []),
          VedicPartnerChartHouse(meaning: 'Unnumbered source'),
        ],
      );

      final rows = chart.lifeMapHouseRows(en);
      expect(rows.map((row) => row.number), [null, 2, 9]);
      final detail = rows.last.detail;
      expect(detail, isNotNull);
      expect(detail.mode, AstrologyMode.vedic);
      expect(detail.number, 9);
      expect(detail.sign, ZodiacSign.leo);
      expect(detail.meaning, 'Original ninth meaning');
      expect(detail.planets, [sun, outer, unknown]);
      expect(detail.planets![0], same(sun));
      expect(detail.planets![1], same(outer));
      expect(detail.planets![2], same(unknown));
      expect(chart.houses!.map((house) => house.house), [9, 2, null]);
      expect(chart.lifeMapHouseRows(vi).last.detail.meaning, detail.meaning);
    },
  );

  test('Western rows retain all original occupants and subtype metadata', () {
    const pluto = WesternPartnerChartPlanet(
      planet: AstrologyPlanet.pluto,
      sign: ZodiacSign.scorpio,
      degree: '23°',
      lunarMansion: 'Original mansion',
      mansionQuarter: 3,
      maturityStage: 'Original maturity',
    );
    const unknown = WesternPartnerChartPlanet(status: 'Unidentified body');
    const chart = WesternPartnerChartResult(
      houses: [
        WesternPartnerChartHouse(
          house: 11,
          sign: ZodiacSign.aquarius,
          meaning: 'Original eleventh meaning',
          planets: [pluto, unknown],
        ),
        WesternPartnerChartHouse(house: 3, planets: []),
      ],
    );

    final rows = chart.lifeMapHouseRows(en);
    expect(rows.map((row) => row.number), [3, 11]);
    final detail = rows.last.detail;
    expect(detail, isNotNull);
    expect(detail.mode, AstrologyMode.western);
    expect(detail.number, 11);
    expect(detail.sign, ZodiacSign.aquarius);
    expect(detail.meaning, 'Original eleventh meaning');
    expect(detail.planets, [pluto, unknown]);
    expect(detail.planets![0], same(pluto));
    expect(detail.planets![1], same(unknown));
  });

  for (final chart in <PartnerChartResult>[
    const VedicPartnerChartResult(
      houses: [
        VedicPartnerChartHouse(),
        VedicPartnerChartHouse(house: 1, planets: []),
        VedicPartnerChartHouse(house: 1, meaning: 'Duplicate source'),
      ],
    ),
    const WesternPartnerChartResult(
      houses: [
        WesternPartnerChartHouse(),
        WesternPartnerChartHouse(house: 1, planets: []),
        WesternPartnerChartHouse(house: 1, meaning: 'Duplicate source'),
      ],
    ),
  ]) {
    test(
      '${chart.mode.name} preserves missing facts, null and empty occupants',
      () {
        final rows = chart.lifeMapHouseRows(en);
        expect(rows.first.detail, isNotNull);
        final unavailable = rows.first.detail;
        expect(unavailable.number, isNull);
        expect(unavailable.sign, isNull);
        expect(unavailable.meaning, isNull);
        expect(unavailable.planets, isNull);
        final empty = rows.singleWhere(
          (row) => row.detail.meaning == null && row.number == 1,
        );
        expect(empty.detail, isNotNull);
        expect(empty.detail.planets, isEmpty);
        final duplicate = rows.singleWhere(
          (row) => row.detail.meaning == 'Duplicate source',
        );
        expect(duplicate.detail, isNotNull);
        expect(duplicate.detail.number, 1);
        expect(duplicate.detail.meaning, 'Duplicate source');
        expect(duplicate.detail.planets, isNull);
      },
    );
  }

  test('snapshot occupants cannot change when a source list is mutated', () {
    const sun = VedicPartnerChartPlanet(planet: AstrologyPlanet.sun);
    final planets = [sun];
    final chart = VedicPartnerChartResult(
      houses: [VedicPartnerChartHouse(house: 5, planets: planets)],
    );

    final detail = chart.lifeMapHouseRows(en).single.detail;
    expect(detail, isNotNull);
    planets.clear();
    expect(detail.planets, [sun]);
    expect(() => detail.planets!.clear(), throwsUnsupportedError);
  });
}
