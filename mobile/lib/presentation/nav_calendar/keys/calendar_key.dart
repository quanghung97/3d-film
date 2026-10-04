import 'package:flutter/foundation.dart';

/// Test keys for the Calendar tab.
abstract final class CalendarKey {
  /// The Calendar tab's scrolling body.
  static const screen = ValueKey<String>('calendar.screen');

  /// The top bar carrying the tab's title and subtitle.
  static const header = ValueKey<String>('calendar.header');

  //* Month Section keys.
  static const month = ValueKey<String>('calendar.month');
  static const prevMonth = ValueKey<String>('calendar.prevMonth');
  static const nextMonth = ValueKey<String>('calendar.nextMonth');

  /// One day cell, addressed by its date.
  static ValueKey<String> day(DateTime day) =>
      ValueKey<String>('calendar.day.${day.year}-${day.month}-${day.day}');

  /// The star marking a day that has journal entries.
  static ValueKey<String> journalMarker(DateTime day) => ValueKey<String>(
    'calendar.journalMarker.${day.year}-${day.month}-${day.day}',
  );

  //* View Selector Section keys.
  static const personalizedTab = ValueKey<String>('calendar.personalizedTab');
  static const journalTab = ValueKey<String>('calendar.journalTab');

  //* Personalized Calendar Section keys.
  /// One lucky or unlucky window, addressed by its id within the day.
  static ValueKey<String> timeWindow(String id) =>
      ValueKey<String>('calendar.timeWindow.$id');
  static ValueKey<String> timeWindowRange(String id) =>
      ValueKey<String>('calendar.timeWindowRange.$id');
  static ValueKey<String> timeWindowBadge(String id) =>
      ValueKey<String>('calendar.timeWindowBadge.$id');
  static const askPriest = ValueKey<String>('calendar.askPriest');

  /// The body under the selector for each sub-tab.
  static const personalizedView = ValueKey<String>('calendar.personalizedView');
  static const journalView = ValueKey<String>('calendar.journalView');
}
