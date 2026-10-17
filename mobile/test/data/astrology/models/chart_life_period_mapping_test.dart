import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/astrology/models/responses/chart_life_period_mapping.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/chart_life_period.dart';

import '../../../support/chart_life_period_fixtures.dart';

void main() {
  group('Western majorPeriods', () {
    final periods = westernLifePeriodsFromJson(westernPeriodsJson());

    test('keeps valid majors, drops ones with missing dates', () {
      expect(periods.map((p) => p.planet), [
        AstrologyPlanet.venus,
        AstrologyPlanet.ketu,
      ]);
      expect(periods.first.start, cycleDay(2010, 1, 1));
      expect(periods.first.end, cycleDay(2030, 1, 1));
    });

    test('maps sub-periods, normalizes nodes, skips unknown and bad dates', () {
      expect(periods.first.children.map((p) => p.planet), [
        AstrologyPlanet.sun,
        AstrologyPlanet.rahu,
      ]);
      expect(periods.first.children[1].start, cycleDay(2026, 1, 1));
      expect(periods.first.children.every((c) => c.children.isEmpty), isTrue);
    });

    test('null or malformed input yields no periods', () {
      expect(westernLifePeriodsFromJson(null), isEmpty);
      expect(westernLifePeriodsFromJson({'majorPeriods': 'x'}), isEmpty);
    });
  });

  group('Vedic mahadashas', () {
    test('reads startDate/endDate/planet', () {
      final periods = vedicLifePeriodsFromJson([
        {'planet': 'Rahu', 'startDate': '2000-02-03', 'endDate': '2018-02-03'},
      ]);
      expect(periods.single.planet, AstrologyPlanet.rahu);
      expect(periods.single.end, cycleDay(2018, 2, 3));
    });

    test('accepts legacy lord/start/end and skips records missing an end', () {
      final periods = vedicLifePeriodsFromJson([
        {'lord': 'Saturn', 'start': '2000-01-01', 'end': '2019-01-01'},
        {'lord': 'Mercury', 'start': '2019-01-01'},
        {'lord': 'Pluto?', 'start': '2000-01-01', 'end': '2001-01-01'},
      ]);
      expect(periods.map((p) => p.planet), [AstrologyPlanet.saturn]);
    });
  });

  group('Vedic antardasas', () {
    test('parses nested antardasas as children of each mahadasha', () {
      final periods = vedicLifePeriodsFromJson([
        {
          'planet': 'Saturn',
          'startDate': '2000-01-01',
          'endDate': '2019-01-01',
          'antardasas': [
            {
              'planet': 'Saturn',
              'startDate': '2000-01-01',
              'endDate': '2003-01-01',
            },
            {
              'planet': 'North Node',
              'startDate': '2003-01-01',
              'endDate': '2006-01-01',
            },
            {
              'planet': 'Pluto?',
              'startDate': '2006-01-01',
              'endDate': '2007-01-01',
            },
            {
              'planet': 'Mars',
              'startDate': '2007-02-31',
              'endDate': '2008-01-01',
            },
          ],
        },
      ]);
      expect(periods.single.children.map((p) => p.planet), [
        AstrologyPlanet.saturn,
        AstrologyPlanet.rahu,
      ]);
      expect(periods.single.children.first.end, cycleDay(2003, 1, 1));
      expect(periods.single.children.every((c) => c.children.isEmpty), isTrue);
    });
  });

  group('localized meaning', () {
    final parsers =
        <String, List<ChartLifePeriod> Function(Map<String, Object?>)>{
          'Western': (row) => westernLifePeriodsFromJson({
            'majorPeriods': [row],
          }),
          'Vedic': (row) => vedicLifePeriodsFromJson([row]),
        };

    for (final entry in parsers.entries) {
      final parse = entry.value;
      final childrenKey = entry.key == 'Western' ? 'subPeriods' : 'antardasas';
      Map<String, Object?> row() => {
        'planet': 'Venus',
        'startDate': '2020-01-01',
        'endDate': '2030-01-01',
      };

      test('${entry.key} retains exact major and sub-period meaning', () {
        const majorMeaning = {'vi': '  **Giai đoạn**\n\n- Nội dung.  '};
        const subMeaning = {
          'en': 'Plain text\nwith a second line.',
          'vi': '# Tiểu vận\n\nNội dung.',
        };
        final period = parse({
          ...row(),
          'meaning': majorMeaning,
          childrenKey: [
            {...row(), 'meaning': subMeaning},
          ],
        }).single;
        expect(period.meaning, majorMeaning);
        expect(period.children.single.meaning, subMeaning);
        expect(period.id, parse(row()).single.id);
      });

      test('${entry.key} accepts missing, null and empty meaning', () {
        for (final fields in <Map<String, Object?>>[
          {},
          {'meaning': null},
          {'meaning': <String, String>{}},
        ]) {
          final period = parse({
            ...row(),
            ...fields,
            childrenKey: [
              {...row(), ...fields},
            ],
          }).single;
          final expected = fields['meaning'];
          expect(period.meaning, expected);
          expect(period.children.single.meaning, expected);
        }
      });

      test('${entry.key} meaning is copied and unmodifiable at both tiers', () {
        final majorMeaning = {'en': 'Major original'};
        final subMeaning = {'vi': 'Tiểu vận gốc'};
        final period = parse({
          ...row(),
          'meaning': majorMeaning,
          childrenKey: [
            {...row(), 'meaning': subMeaning},
          ],
        }).single;
        majorMeaning['en'] = 'Changed source';
        subMeaning.clear();
        expect(period.meaning, {'en': 'Major original'});
        expect(period.children.single.meaning, {'vi': 'Tiểu vận gốc'});
        expect(() => period.meaning!.clear(), throwsUnsupportedError);
        expect(
          () => period.children.single.meaning!['vi'] = 'Changed entity',
          throwsUnsupportedError,
        );
      });

      test('${entry.key} does not stringify unexpected meaning values', () {
        final period = parse({
          ...row(),
          'meaning': {
            'en': 42,
            'vi': '**Nội dung hợp lệ**',
            'other': {'text': 'not a string'},
            'missing': null,
            1: 'not a language key',
          },
        }).single;
        expect(period.meaning, {'vi': '**Nội dung hợp lệ**'});
        expect(
          parse({...row(), 'meaning': 'not a map'}).single.meaning,
          isNull,
        );
      });
    }
  });

  group('date parsing', () {
    List<Object?> parse(String start, String end) => vedicLifePeriodsFromJson([
      {'planet': 'Saturn', 'startDate': start, 'endDate': end},
    ]).map((p) => [p.start, p.end]).expand((e) => e).toList();

    test('rejects impossible calendar dates instead of rolling them', () {
      expect(parse('2026-02-31', '2027-01-01'), isEmpty);
      expect(parse('2026-01-01', '2026-13-01'), isEmpty);
      expect(parse('2025-02-29', '2027-01-01'), isEmpty);
    });

    test('accepts a leap day', () {
      expect(parse('2024-02-29', '2025-01-01'), [
        cycleDay(2024, 2, 29),
        cycleDay(2025, 1, 1),
      ]);
    });

    test('keeps the written calendar day of an offset timestamp', () {
      expect(parse('2026-01-01T23:30:00-05:00', '2027-01-01T00:30:00+09:00'), [
        cycleDay(2026, 1, 1),
        cycleDay(2027, 1, 1),
      ]);
    });

    test('rejects non-ISO shapes', () {
      expect(parse('20260101', '2027-01-01'), isEmpty);
      expect(parse('2026-1-1', '2027-01-01'), isEmpty);
      expect(parse('', '2027-01-01'), isEmpty);
    });
  });
}
