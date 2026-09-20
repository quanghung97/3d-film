import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

void main() {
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
}
