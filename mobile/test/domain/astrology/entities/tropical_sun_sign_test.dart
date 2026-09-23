import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/astrology/entities/tropical_sun_sign.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';

void main() {
  group('tropical sun sign from a birth date', () {
    test('resolves every sign at its first and last tropical day', () {
      const boundaries = <(int month, int firstDay, int lastMonth, int lastDay,
          ZodiacSign sign)>[
        (3, 21, 4, 19, ZodiacSign.aries),
        (4, 20, 5, 20, ZodiacSign.taurus),
        (5, 21, 6, 20, ZodiacSign.gemini),
        (6, 21, 7, 22, ZodiacSign.cancer),
        (7, 23, 8, 22, ZodiacSign.leo),
        (8, 23, 9, 22, ZodiacSign.virgo),
        (9, 23, 10, 22, ZodiacSign.libra),
        (10, 23, 11, 21, ZodiacSign.scorpio),
        (11, 22, 12, 21, ZodiacSign.sagittarius),
        (12, 22, 1, 19, ZodiacSign.capricorn),
        (1, 20, 2, 18, ZodiacSign.aquarius),
        (2, 19, 3, 20, ZodiacSign.pisces),
      ];

      for (final (month, firstDay, lastMonth, lastDay, sign) in boundaries) {
        expect(
          tropicalSunSign(DateTime(2001, month, firstDay)),
          sign,
          reason: 'first day $month/$firstDay belongs to $sign',
        );
        expect(
          tropicalSunSign(DateTime(2001, lastMonth, lastDay)),
          sign,
          reason: 'last day $lastMonth/$lastDay belongs to $sign',
        );
      }
    });

    test('covers every day of a leap year with a known sign', () {
      var day = DateTime(2024);
      final seen = <ZodiacSign>{};
      while (day.year == 2024) {
        final sign = tropicalSunSign(day);
        expect(
          sign,
          isNot(ZodiacSign.unknown),
          reason: '${day.month}/${day.day} resolved to unknown',
        );
        seen.add(sign);
        day = DateTime(day.year, day.month, day.day + 1);
      }
      expect(seen.length, 12);
    });

    test('29 February resolves to Pisces rather than falling through', () {
      expect(tropicalSunSign(DateTime(2024, 2, 29)), ZodiacSign.pisces);
    });

    test('ignores the time of day', () {
      expect(
        tropicalSunSign(DateTime(1998, 4, 12, 23, 59)),
        tropicalSunSign(DateTime(1998, 4, 12)),
      );
    });
  });
}
