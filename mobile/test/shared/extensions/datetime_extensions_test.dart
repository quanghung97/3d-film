import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

void main() {
  setUpAll(() => initializeDateFormatting('en'));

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

  for (final (time, display, wire) in const [
    (TimeOfDay(hour: 0, minute: 0), '12:00 AM', '00:00:00'),
    (TimeOfDay(hour: 12, minute: 0), '12:00 PM', '12:00:00'),
    (TimeOfDay(hour: 13, minute: 5), '01:05 PM', '13:05:00'),
    (TimeOfDay(hour: 23, minute: 59), '11:59 PM', '23:59:00'),
  ]) {
    test('birth-time display for $time leaves its wire value unchanged', () {
      expect(time.toBirthTimeDisplay, display);
      expect(time.toHHMMSS(), wire);
    });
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
      matches(RegExp(r'9:07\s?(AM|am)')),
    );
  });

  group('transit moment labels', () {
    setUpAll(() => initializeDateFormatting('vi'));

    final event = DateTime(2026, 3, 12, 9, 41);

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
        matches(RegExp(r'^Mar 12,? 9:41\s?AM$')),
      );
    });

    test('includes the year in a milestone timestamp', () {
      expect(
        event.toLocalizedMilestone(locale: const Locale('en')),
        matches(RegExp(r'^Mar 12, 2026, 9:41\s?AM$')),
      );
      expect(
        event.toLocalizedMilestone(locale: const Locale('vi')),
        '12 thg 3, 2026, 9:41',
      );
    });
  });
}
