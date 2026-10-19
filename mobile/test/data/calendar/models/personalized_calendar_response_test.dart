import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/calendar/models/requests/personalized_calendar_request.dart';
import 'package:lifelight/data/calendar/models/responses/personalized_calendar_response.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/calendar/entities/calendar_day_summary.dart';
import 'package:lifelight/shared/enums/astrology_tag.dart';

PersonalizedCalendarResponse _parse(List<Map<String, dynamic>> days) =>
    PersonalizedCalendarResponse.fromJson({'days': days});

void main() {
  test('reads the three known tags exactly', () {
    final days = _parse([
      {
        'date': '2026-10-01',
        'personal': {'tag': 'supportive'},
      },
      {
        'date': '2026-10-02',
        'personal': {'tag': 'neutral'},
      },
      {
        'date': '2026-10-03',
        'personal': {'tag': 'caution'},
      },
    ]).toEntities();

    expect(days, [
      CalendarDaySummary(
        date: DateTime(2026, 10),
        tag: AstrologyTag.supportive,
      ),
      CalendarDaySummary(
        date: DateTime(2026, 10, 2),
        tag: AstrologyTag.neutral,
      ),
      CalendarDaySummary(
        date: DateTime(2026, 10, 3),
        tag: AstrologyTag.caution,
      ),
    ]);
  });

  test(
    'missing personal, missing tag, null tag and unknown tag stay absent',
    () {
      final days = _parse([
        {'date': '2026-10-01'},
        {'date': '2026-10-02', 'personal': null},
        {'date': '2026-10-03', 'personal': <String, dynamic>{}},
        {
          'date': '2026-10-04',
          'personal': {'tag': null},
        },
        {
          'date': '2026-10-05',
          'personal': {'tag': 'ecstatic'},
        },
      ]).toEntities();

      expect(days.map((d) => d.date.day), [1, 2, 3, 4, 5]);
      expect(days.map((d) => d.tag), everyElement(isNull));
    },
  );

  test('ignores unmodelled day fields and tolerates no days', () {
    final days = _parse([
      {
        'date': '2028-02-29',
        'panchanga': {'x': 1},
        'personal': {'tag': 'caution', 'tara': 'Vipat'},
      },
    ]).toEntities();

    expect(days.single.date, DateTime(2028, 2, 29));
    expect(days.single.tag, AstrologyTag.caution);
    expect(PersonalizedCalendarResponse.fromJson({}).toEntities(), isEmpty);
  });

  test('maps date-only strings to local midnight at month bounds', () {
    final days = _parse([
      {'date': '2028-02-29'},
      {'date': '2026-12-31'},
    ]).toEntities();

    expect(days.map((d) => d.date), [
      DateTime(2028, 2, 29),
      DateTime(2026, 12, 31),
    ]);
  });

  test('request serializes the contract and omits an unknown timezone', () {
    const withZone = PersonalizedCalendarRequest(
      from: '2026-10-01',
      to: '2026-10-31',
      mode: AstrologyMode.vedic,
      language: 'vi',
      currentTimezone: 'Asia/Tokyo',
    );
    expect(withZone.toJson(), {
      'from': '2026-10-01',
      'to': '2026-10-31',
      'mode': 'vedic',
      'language': 'vi',
      'currentTimezone': 'Asia/Tokyo',
    });
    expect(withZone.copyWith(currentTimezone: null).toJson().keys, [
      'from',
      'to',
      'mode',
      'language',
    ]);
  });

  test('shared tag keeps the exact wire values and the Synastry alias', () {
    expect(AstrologyTag.values.map((t) => t.name), [
      'supportive',
      'neutral',
      'caution',
    ]);
  });

  for (final bad in [
    '2026-02-29',
    '2026-02-31',
    '2026-13-01',
    '2026-10-03T10:00:00Z',
    '2026-10-03 10:00',
    '20261003',
    '2026-1-3',
    'tomorrow',
    '',
  ]) {
    test('rejects the non date-only value "$bad"', () {
      expect(
        () => _parse([
          {'date': bad},
        ]).toEntities(),
        throwsFormatException,
      );
    });
  }
}
