import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lifelight/shared/extensions/num_extensions.dart';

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

  /// This time-of-day as 24h `HH:mm`, e.g. `DateTime(..., 9, 7)` → `"09:07"`.
  String get toHHMM => '${hour.toTwoDigits}:${minute.toTwoDigits}';

  /// Localized long date, e.g. `"July 14, 2027"` in `en`. Used where a date
  /// is read as prose rather than scanned, such as a subscription renewal.
  String toLongDate(Locale locale) =>
      DateFormat.yMMMMd(locale.toString()).format(this);

  /// Localized device-local time for message metadata.
  String toLocalizedTime({required Locale locale}) =>
      DateFormat.jm(locale.toString()).format(toLocal());

  // Format with pattern date format
  String toStringWithPattern({
    required Locale locale,
    String patterns = 'yyyy-MM-dd HH:mm',
  }) {
    return DateFormat(patterns, locale.toString()).format(this);
  }

  /// Format to MMM d, yyyy 
  String get toMMMDDYYYY => DateFormat('MMM d, yyyy').format(this);

  /// Localized 12-hour time with day period.
  ///
  /// Examples:
  /// - en → "09:41 AM"
  /// - vi → "09:41 SA"
  String toLocaleTimeWithPeriod({required Locale locale}) =>
      DateFormat('hh:mm a', locale.toString()).format(toLocal());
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
}
