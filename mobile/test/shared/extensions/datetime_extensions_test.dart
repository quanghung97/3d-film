import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('vi');
  });

  test('formats a date as YYYY-MM-DD by default', () {
    expect(DateTime(2026, 3, 5).toYYYYMMDD(), '2026-03-05');
  });

  test('uses the provided date separator', () {
    expect(DateTime(2026, 3, 5).toYYYYMMDD(pattern: '/'), '2026/03/05');
  });

  test('formats a time as HH:MM:SS by default', () {
    expect(const TimeOfDay(hour: 9, minute: 7).toHHMMSS(), '09:07:00');
  });

  test('uses the provided time separator', () {
    expect(
      const TimeOfDay(hour: 9, minute: 7).toHHMMSS(pattern: '.'),
      '09.07.00',
    );
  });

  test('formats a time as HH:MM (no seconds)', () {
    expect(const TimeOfDay(hour: 9, minute: 7).toHHMM(), '09:07');
  });

  for (final (time, enDisplay, viDisplay, wire) in const [
    (TimeOfDay(hour: 0, minute: 0), '12:00 AM', '12:00 SA', '00:00:00'),
    (TimeOfDay(hour: 12, minute: 0), '12:00 PM', '12:00 CH', '12:00:00'),
    (TimeOfDay(hour: 13, minute: 5), '01:05 PM', '01:05 CH', '13:05:00'),
    (TimeOfDay(hour: 23, minute: 59), '11:59 PM', '11:59 CH', '23:59:00'),
  ]) {
    test(
      'localized birth-time display for $time leaves wire value unchanged',
      () {
        expect(time.toBirthTimeDisplay(locale: const Locale('en')), enDisplay);
        expect(time.toBirthTimeDisplay(locale: const Locale('vi')), viDisplay);
        expect(time.toHHMMSS(), wire);
      },
    );
  }

  test('formats a timestamp in the requested localized device time', () {
    expect(
      DateTime(
        2026,
        3,
        5,
        9,
        7,
      ).toLocalizedTime(locale: const Locale('en', 'US')),
      matches(RegExp(r'0?9:07\s?(AM|am)')),
    );
  });

  group('transit moment labels', () {
    final event = DateTime(2026, 3, 12, 9, 41);

    test('uses Vietnamese SA and CH for localized time-of-day labels', () {
      expect(
        event.toLocaleTimeWithPeriod(locale: const Locale('vi')),
        '09:41 SA',
      );
      expect(
        DateTime(
          2026,
          3,
          12,
          13,
          41,
        ).toLocaleTimeWithPeriod(locale: const Locale('vi')),
        '01:41 CH',
      );
      expect(event.toLocalizedTime(locale: const Locale('vi')), '09:41 SA');
      expect(
        DateTime(
          2026,
          3,
          12,
          13,
          41,
        ).toLocalizedTime(locale: const Locale('vi')),
        '01:41 CH',
      );
    });

    test('uses Vietnamese day periods in localized date-time labels', () {
      expect(
        event.toLocalizedDateTime(locale: const Locale('vi')),
        endsWith('09:41 SA'),
      );
      expect(
        DateTime(
          2026,
          3,
          12,
          13,
          41,
        ).toLocalizedDateTime(locale: const Locale('vi')),
        endsWith('01:41 CH'),
      );
    });

    test('names the month on its own, capitalized', () {
      expect(event.toShortMonthLabel(const Locale('en')), 'Mar');
      expect(event.toShortMonthLabel(const Locale('vi')), 'Tháng 3');
    });

    test('pads the day to two digits', () {
      expect(DateTime(2026, 3).toDayLabel, '01');
      expect(event.toDayLabel, '12');
    });

    test('formats the detail window without repeating the same day', () {
      expect(
        event.toDayRangeLabel(DateTime(2026, 3, 23), const Locale('en')),
        '12–23',
      );
      expect(
        event.toDayRangeLabel(DateTime(2026, 3, 12, 18), const Locale('en')),
        '12',
      );
    });

    test('keeps months and years visible when the window crosses them', () {
      expect(
        event.toDayRangeLabel(DateTime(2026, 4, 2), const Locale('en')),
        'Mar 12–Apr 2',
      );
      expect(
        event.toDayRangeLabel(DateTime(2027, 3, 2), const Locale('en')),
        'Mar 12, 2026–Mar 2, 2027',
      );
    });

    test('counts calendar days to the date, ignoring the time of day', () {
      expect(event.calendarDaysFrom(DateTime(2026, 3, 7, 23, 59)), 5);
      expect(event.calendarDaysFrom(DateTime(2026, 3, 11, 23, 59)), 1);
      expect(event.calendarDaysFrom(DateTime(2026, 3, 12, 23)), 0);
      expect(event.calendarDaysFrom(DateTime(2026, 3, 14)), -2);
    });

    test('counts across a year end, a leap day and a short DST day', () {
      expect(DateTime(2027, 1, 2).calendarDaysFrom(DateTime(2026, 12, 30)), 3);
      expect(DateTime(2028, 3).calendarDaysFrom(DateTime(2028, 2, 28)), 2);
      // 2026-03-08 has 23 hours where daylight saving starts that day.
      expect(DateTime(2026, 3, 9).calendarDaysFrom(DateTime(2026, 3, 8)), 1);
    });

    test('formats a localized date with its time', () {
      expect(
        event.toLocalizedDateTime(locale: const Locale('en', 'US')),
        matches(RegExp(r'^Mar 12,? 0?9:41\s?AM$')),
      );
    });

    test('includes the year in a milestone timestamp', () {
      expect(
        event.toLocalizedMilestone(locale: const Locale('en')),
        matches(RegExp(r'^Mar 12, 2026, 0?9:41\s?AM$')),
      );
      expect(
        event.toLocalizedMilestone(locale: const Locale('vi')),
        '12 thg 3, 2026, 09:41 SA',
      );
    });
  });

  group('calendarSpanUntil', () {
    ({int years, int months, int days}) span(int y, int m, int d, DateTime e) =>
        DateTime(y, m, d).calendarSpanUntil(e);

    test('ignores time of day and is zero on the same day', () {
      final start = DateTime(2026, 3, 12, 23, 59);
      expect(start.calendarSpanUntil(DateTime(2026, 3, 12, 0, 1)), (
        years: 0,
        months: 0,
        days: 0,
      ));
      expect(start.calendarSpanUntil(DateTime(2026, 3, 13, 0, 1)), (
        years: 0,
        months: 0,
        days: 1,
      ));
    });

    test('counts partial months as leftover days', () {
      expect(span(2026, 3, 12, DateTime(2026, 4, 11)), (
        years: 0,
        months: 0,
        days: 30,
      ));
      expect(span(2026, 3, 12, DateTime(2026, 5, 20)), (
        years: 0,
        months: 2,
        days: 8,
      ));
    });

    test('clamps the day to the target month end', () {
      expect(span(2026, 1, 31, DateTime(2026, 2, 28)), (
        years: 0,
        months: 1,
        days: 0,
      ));
    });

    test('handles leap years', () {
      expect(span(2024, 2, 29, DateTime(2025, 2, 28)), (
        years: 1,
        months: 0,
        days: 0,
      ));
      expect(span(2024, 2, 28, DateTime(2024, 3)), (
        years: 0,
        months: 0,
        days: 2,
      ));
    });

    test('anchors months on the original start day across leap years', () {
      expect(span(2024, 2, 29, DateTime(2028, 2, 28)), (
        years: 3,
        months: 11,
        days: 30,
      ));
      expect(span(2024, 2, 29, DateTime(2028, 2, 29)), (
        years: 4,
        months: 0,
        days: 0,
      ));
    });

    test('splits years, months and days', () {
      expect(span(2026, 6, 15, DateTime(2030)), (
        years: 3,
        months: 6,
        days: 17,
      ));
    });

    test('returns zeros when the end is before the start', () {
      expect(span(2026, 6, 15, DateTime(2026, 6, 14)), (
        years: 0,
        months: 0,
        days: 0,
      ));
    });

    test('is not shifted by daylight saving or UTC inputs', () {
      expect(
        DateTime.utc(
          2026,
          3,
          7,
          23,
        ).calendarSpanUntil(DateTime.utc(2026, 3, 9, 1)),
        (years: 0, months: 0, days: 2),
      );
      expect(span(2026, 3, 1, DateTime(2026, 4)), (
        years: 0,
        months: 1,
        days: 0,
      ));
    });
  });
}
