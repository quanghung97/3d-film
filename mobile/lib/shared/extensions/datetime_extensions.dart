import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';

import 'package:astara/shared/extensions/num_extensions.dart';
import 'package:astara/shared/extensions/string_extensions.dart';

/// Central formatting extensions for [DateTime]. All display/wire date
/// formatting goes through here — never inline `padLeft`/manual
/// interpolation at a call site (see skill `flutter-apply-code-conventions`,
/// `date-time-formatting.md`).
extension DateTimeX on DateTime {
  /// Wire format `yyyy-MM-dd`, e.g. `DateTime(2026, 3, 5)` → `"2026-03-05"`.
  String toYYYYMMDD({String pattern = '-'}) {
    final y = year.toString().padLeft(4, '0');
    final m = month.toTwoDigits;
    final d = day.toTwoDigits;
    return '$y$pattern$m$pattern$d';
  }

  /// This date as `dd/MM/yyyy`, e.g. `DateTime(2026, 1, 2)` → `"02/01/2026"`.
  String get toDDMMYYYY {
    final d = day.toTwoDigits;
    final m = month.toTwoDigits;
    final y = year.toString();
    return '$d/$m/$y';
  }

  /// This date as `dd-MM-yyyy`, used by the lunar-mansion period cards.
  String get toDDMMYYYYHyphen => DateFormat('dd-MM-yyyy').format(this);

  /// This time-of-day as 24h `HH:mm`, e.g. `DateTime(..., 9, 7)` → `"09:07"`.
  String get toHHMM => '${hour.toTwoDigits}:${minute.toTwoDigits}';

  /// Localized long date, e.g. `"July 14, 2027"` in `en`. Used where a date
  /// is read as prose rather than scanned, such as a subscription renewal.
  String toLongDate(Locale locale) =>
      DateFormat.yMMMMd(locale.toString()).format(this);

  /// Device-local 12-hour display time with AM/PM in every app locale.
  String toAmPmTime() {
    final local = toLocal();
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final period = local.hour < 12 ? 'AM' : 'PM';
    return '${hour.toTwoDigits}:${local.minute.toTwoDigits} $period';
  }

  /// Localized device-local date and time, e.g. `"Mar 12 09:41 AM"` in `en`.
  String toLocalizedDateTime({required Locale locale}) {
    final local = toLocal();
    final date = DateFormat.MMMd(locale.toString()).format(local);
    return '$date ${local.toAmPmTime()}';
  }

  /// Full milestone date and time, including its year in the chosen locale.
  String toLocalizedMilestone({required Locale locale}) {
    final local = toLocal();
    return '${DateFormat.yMMMd(locale.toString()).format(local)}, '
        '${local.toAmPmTime()}';
  }

  /// Device-local event timestamp with its offset, including fractional zones.
  String toLocalizedEventDateTime({required Locale locale}) {
    final local = toLocal();
    final code = locale.toString();
    final date = locale.languageCode == 'en'
        ? DateFormat("MMM d,y 'at'", code).add_jm()
        : DateFormat.yMMMd(code).add_jm();
    final offset = local.timeZoneOffset;
    final minutes = offset.inMinutes.abs();
    final hours = minutes ~/ 60;
    final remainder = minutes % 60;
    final sign = offset.isNegative ? '-' : '+';
    final zone = remainder == 0
        ? '$sign$hours'
        : '$sign$hours:${remainder.toTwoDigits}';
    return '${date.format(local)} GMT$zone';
  }

  /// Localized abbreviated month, capitalized because it stands alone as a
  /// line: `"Mar"` (`en`), `"Tháng 3"` (`vi`).
  String toShortMonthLabel(Locale locale) =>
      DateFormat.MMM(locale.toString()).format(this).capitalizeFirstLetter;

  /// Two-digit day of the month, e.g. `"01"`.
  String get toDayLabel => day.toTwoDigits;

  /// Compact day range within a month; includes months/years when they differ.
  String toDayRangeLabel(DateTime end, Locale locale) {
    if (year == end.year && month == end.month) {
      return day == end.day ? toDayLabel : '$toDayLabel–${end.toDayLabel}';
    }
    final format = year == end.year
        ? DateFormat.MMMd(locale.toString())
        : DateFormat.yMMMd(locale.toString());
    return '${format.format(this)}–${format.format(end)}';
  }

  /// Calendar days from [now]'s date to this date, ignoring the time of day:
  /// `0` on the same day, negative once the date has passed.
  int calendarDaysFrom(DateTime now) {
    // UTC dates, so a daylight-saving shift cannot shorten a day.
    int dayNumber(DateTime date) =>
        DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay;
    return dayNumber(this) - dayNumber(now);
  }

  /// Calendar years, months and days from this date to [end], by date only.
  ///
  /// Whole years first, then months, then leftover days. A month step that
  /// lands past the target month's end clamps to its last day. Zeros when
  /// [end] is not after this date.
  ({int years, int months, int days}) calendarSpanUntil(DateTime end) {
    // UTC dates, so a daylight-saving shift cannot shorten a day.
    final start = DateTime.utc(year, month, day);
    final target = DateTime.utc(end.year, end.month, end.day);
    if (!target.isAfter(start)) return (years: 0, months: 0, days: 0);

    DateTime plusMonths(int count) {
      final index = start.month - 1 + count;
      final y = start.year + index ~/ 12;
      final m = index % 12 + 1;
      final lastDay = DateTime.utc(y, m + 1, 0).day;
      return DateTime.utc(y, m, start.day < lastDay ? start.day : lastDay);
    }

    var months = (target.year - start.year) * 12 + target.month - start.month;
    while (plusMonths(months).isAfter(target)) {
      months--;
    }
    return (
      years: months ~/ 12,
      months: months % 12,
      days: target.difference(plusMonths(months)).inDays,
    );
  }

  // Format with pattern date format
  String toStringWithPattern({
    required Locale locale,
    String patterns = 'yyyy-MM-dd HH:mm',
  }) {
    return DateFormat(patterns, locale.toString()).format(this);
  }

  /// Format to MMM d, yyyy
  String get toMMMDDYYYY => DateFormat('MMM d, yyyy').format(this);

  /// The tropical sun sign for [birthDate], derived from the calendar date alone.
  ///
  /// The boundaries are the fixed tropical dates used for display, not an
  /// ephemeris lookup: a birth within a few hours of a cusp can differ from an
  /// engine-computed sign, and a sidereal (Vedic) calculation differs by design.
  /// Use this for the chart-preview symbol only, never as a reading input.
  ZodiacSign tropicalSunSign() {
    final month = this.month;
    final day = this.day;
    for (final (spanMonth, spanDay, sign) in _spanEnds) {
      if (month < spanMonth || (month == spanMonth && day <= spanDay)) {
        return sign;
      }
    }
    return ZodiacSign.capricorn;
  }
}

/// Formatting extensions for [TimeOfDay] values sent to the API.
extension TimeOfDayX on TimeOfDay {
  /// Wire format `HH:mm:ss`, e.g. `TimeOfDay(hour: 9, minute: 7)` →
  /// `"09:07:00"`.
  String toHHMMSS({String pattern = ':'}) {
    final h = hour.toTwoDigits;
    final m = minute.toTwoDigits;
    return '$h$pattern$m${pattern}00';
  }

  /// Wire format `HH:mm`, e.g. `TimeOfDay(hour: 9, minute: 7)` → `"09:07"`.
  /// Used by rectification's `knownTime`/`estimatedWindow` bounds, which are
  /// second-less per `TimeWindow`.
  String toHHMM({String pattern = ':'}) {
    final h = hour.toTwoDigits;
    final m = minute.toTwoDigits;
    return '$h$pattern$m';
  }

  /// Birth-time field display as 12-hour AM/PM.
  /// Keeps this wall-clock value without timezone conversion.
  String get toBirthTimeDisplay =>
      DateTime(2000, 1, 1, hour, minute).toAmPmTime();
}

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
