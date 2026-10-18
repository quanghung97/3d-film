import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/astrology/models/responses/life_map_chart_response.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/chart_content_equality.dart';
import 'package:lifelight/domain/astrology/entities/chart_life_period.dart';

import 'life_map_chart_cache_fixtures.dart';

Map<String, dynamic> _firstHouse(Map<String, dynamic> chart) =>
    (chart['houses'] as List).first as Map<String, dynamic>;

void main() {
  test('fresh chart objects compare by all semantic content in both modes', () {
    for (final mode in ['vedic', 'western']) {
      final a = LifeMapChartResponse.fromJson(
        chartCacheFixture(mode),
      ).toEntity();
      final b = LifeMapChartResponse.fromJson(
        chartCacheFixture(mode),
      ).toEntity();
      expect(identical(a, b), isFalse);
      expect(chartContentEquals(a, b), isTrue);
      expect(chartContentEquals(a, null), isFalse);
    }
    expect(chartContentEquals(null, null), isTrue);
  });

  test('meaning and opaque map insertion order is not a content change', () {
    Object? reverse(Object? value) => switch (value) {
      final Map map => {
        for (final key in map.keys.toList().reversed) key: reverse(map[key]),
      },
      final List list => list.map(reverse).toList(),
      _ => value,
    };
    for (final mode in ['vedic', 'western']) {
      final fixture = chartCacheFixture(mode);
      final reversed =
          jsonDecode(jsonEncode(reverse(fixture))) as Map<String, dynamic>;
      expect(
        chartContentEquals(
          LifeMapChartResponse.fromJson(fixture).toEntity(),
          LifeMapChartResponse.fromJson(reversed).toEntity(),
        ),
        isTrue,
      );
    }
  });

  test(
    'chart semantic differences include nested raw maps, houses and birth data',
    () {
      final changes = <void Function(Map<String, dynamic>)>[
        (chart) => chart['moonLongitude'] = 33.0,
        (chart) => chart['isEnrichment'] = true,
        (chart) => (chart['birthInfo'] as Map<String, dynamic>)['place'] =
            'Different city',
        (chart) =>
            (chart['ascendant'] as Map<String, dynamic>)['degree'] = '44',
        (chart) => _firstHouse(chart)['meaning'] = 'Changed house',
        (chart) =>
            ((_firstHouse(chart)['planets'] as List).first
                    as Map<String, dynamic>)['speed'] =
                '22',
        (chart) =>
            ((_firstHouse(chart)['aspectedBy'] as List).first
                    as Map<String, dynamic>)['strength'] =
                'partial',
        (chart) => chart['houses'] = [],
      ];
      for (final mode in ['vedic', 'western']) {
        for (final change in changes) {
          final a = chartCacheFixture(mode);
          final b = chartCacheFixture(mode);
          change(b['chartResult'] as Map<String, dynamic>);
          expect(
            chartContentEquals(
              LifeMapChartResponse.fromJson(a).toEntity(),
              LifeMapChartResponse.fromJson(b).toEntity(),
            ),
            isFalse,
          );
        }
        final a = chartCacheFixture(mode);
        final b = chartCacheFixture(mode, meaning: 'Different nested meaning');
        expect(
          chartContentEquals(
            LifeMapChartResponse.fromJson(a).toEntity(),
            LifeMapChartResponse.fromJson(b).toEntity(),
          ),
          isFalse,
        );
      }
      expect(
        chartContentEquals(
          LifeMapChartResponse.fromJson(chartCacheFixture('vedic')).toEntity(),
          LifeMapChartResponse.fromJson(
            chartCacheFixture('western'),
          ).toEntity(),
        ),
        isFalse,
      );
    },
  );

  test(
    'recursive period comparison retains list order, dates, planets and meanings',
    () {
      ChartLifePeriod period({
        DateTime? start,
        DateTime? end,
        AstrologyPlanet planet = AstrologyPlanet.sun,
        Map<String, String>? meaning = const {'en': 'text', 'vi': 'nội dung'},
        List<ChartLifePeriod> children = const [],
      }) => ChartLifePeriod(
        planet: planet,
        start: start ?? DateTime.utc(2026),
        end: end ?? DateTime.utc(2027),
        meaning: meaning,
        children: children,
      );
      final a = period(children: [period()]);
      expect(
        lifePeriodsContentEquals(
          [a],
          [
            period(
              children: [
                period(meaning: {'vi': 'nội dung', 'en': 'text'}),
              ],
            ),
          ],
        ),
        isTrue,
      );
      for (final changed in [
        period(start: DateTime.utc(2026, 2)),
        period(end: DateTime.utc(2028)),
        period(planet: AstrologyPlanet.moon),
        period(meaning: {'en': 'changed'}),
        period(meaning: null),
        period(meaning: {}),
      ]) {
        expect(
          lifePeriodsContentEquals(
            [a],
            [
              period(children: [changed]),
            ],
          ),
          isFalse,
        );
      }
      final b = period(planet: AstrologyPlanet.moon);
      expect(lifePeriodsContentEquals([a, b], [b, a]), isFalse);
      expect(lifePeriodsContentEquals([a], []), isFalse);
    },
  );
}
