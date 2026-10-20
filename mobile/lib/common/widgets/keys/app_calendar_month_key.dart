import 'package:flutter/foundation.dart';

/// Stable widget keys for `AppCalendarMonth` and `AppCalendarDayCell`.
abstract final class AppCalendarMonthKey {
  /// The header row holding the chevrons and the month label.
  static const header = ValueKey<String>('common.appCalendarMonth.header');

  /// The localized month/year label.
  static const monthLabel = ValueKey<String>(
    'common.appCalendarMonth.monthLabel',
  );

  /// The day grid.
  static const grid = ValueKey<String>('common.appCalendarMonth.grid');

  /// Default previous-month chevron, used when the caller passes no key.
  static const prevMonth = ValueKey<String>('common.appCalendarMonth.prev');

  /// Default next-month chevron, used when the caller passes no key.
  static const nextMonth = ValueKey<String>('common.appCalendarMonth.next');

  /// The day number and its today/selection background, one per date.
  static ValueKey<String> dayNumber(DateTime day) => ValueKey<String>(
    'common.appCalendarMonth.dayNumber.${day.toIso8601String()}',
  );

  static ValueKey<String> todayMarker(DateTime day) => ValueKey<String>(
    'common.appCalendarMonth.todayMarker.${day.toIso8601String()}',
  );

  static ValueKey<String> selectedMarker(DateTime day) => ValueKey<String>(
    'common.appCalendarMonth.selectedMarker.${day.toIso8601String()}',
  );

  /// A day cell's status dot, one per date.
  static ValueKey<String> statusMarker(DateTime day) => ValueKey<String>(
    'common.appCalendarMonth.statusMarker.${day.toIso8601String()}',
  );

  /// A day cell's journal marker, one per date.
  static ValueKey<String> journalMarker(DateTime day) => ValueKey<String>(
    'common.appCalendarMonth.journalMarker.${day.toIso8601String()}',
  );
}
