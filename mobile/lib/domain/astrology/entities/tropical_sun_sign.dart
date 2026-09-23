import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';

/// Inclusive last (month, day) of each sign's tropical span, in calendar order.
///
/// Capricorn spans the year boundary, so it appears once at the start of
/// January and again from 22 December; a date after the last entry belongs to
/// that same Capricorn span.
const _spanEnds = <(int month, int day, ZodiacSign sign)>[
  (1, 19, ZodiacSign.capricorn),
  (2, 18, ZodiacSign.aquarius),
  (3, 20, ZodiacSign.pisces),
  (4, 19, ZodiacSign.aries),
  (5, 20, ZodiacSign.taurus),
  (6, 20, ZodiacSign.gemini),
  (7, 22, ZodiacSign.cancer),
  (8, 22, ZodiacSign.leo),
  (9, 22, ZodiacSign.virgo),
  (10, 22, ZodiacSign.libra),
  (11, 21, ZodiacSign.scorpio),
  (12, 21, ZodiacSign.sagittarius),
];

/// The tropical sun sign for [birthDate], derived from the calendar date alone.
///
/// The boundaries are the fixed tropical dates used for display, not an
/// ephemeris lookup: a birth within a few hours of a cusp can differ from an
/// engine-computed sign, and a sidereal (Vedic) calculation differs by design.
/// Use this for the chart-preview symbol only, never as a reading input.
ZodiacSign tropicalSunSign(DateTime birthDate) {
  final month = birthDate.month;
  final day = birthDate.day;
  for (final (spanMonth, spanDay, sign) in _spanEnds) {
    if (month < spanMonth || (month == spanMonth && day <= spanDay)) {
      return sign;
    }
  }
  return ZodiacSign.capricorn;
}
