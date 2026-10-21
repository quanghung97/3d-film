import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show PageStorageKey;

/// Test keys for the Calendar tab.
abstract final class CalendarKey {
  /// The Calendar tab's scrolling body.
  static const personalizedScroll = PageStorageKey<String>(
    'calendar.personalizedScroll',
  );
  static const screen = ValueKey<String>('calendar.screen');
  static const background = ValueKey<String>('calendar.background');
  static const backgroundShade = ValueKey<String>('calendar.backgroundShade');
  static const captureBoundary = ValueKey<String>('calendar.captureBoundary');

  /// The top bar carrying the tab's title and subtitle.
  static const header = ValueKey<String>('calendar.header');
  static const headerRegion = ValueKey<String>('calendar.headerRegion');

  //* Month Section keys.
  static const month = ValueKey<String>('calendar.month');
  static const prevMonth = ValueKey<String>('calendar.prevMonth');
  static const nextMonth = ValueKey<String>('calendar.nextMonth');
  static const monthLoading = ValueKey<String>('calendar.monthLoading');
  static const monthMessage = ValueKey<String>('calendar.monthMessage');
  static const monthRetry = ValueKey<String>('calendar.monthRetry');
  static const phaseNotes = ValueKey<String>('calendar.phaseNotes');
  static const statusLegend = ValueKey<String>('calendar.statusLegend');
  static const phaseOrderExplanation = ValueKey<String>(
    'calendar.phaseOrderExplanation',
  );
  static const personalReading = ValueKey<String>('calendar.personalReading');
  static ValueKey<String> phaseMarker(DateTime day, String startAt) =>
      ValueKey<String>('calendar.phaseMarker.$day.$startAt');
  static ValueKey<String> phaseLabel(String startAt) =>
      ValueKey<String>('calendar.phaseLabel.$startAt');
  static ValueKey<String> statusLegendItem(String status) =>
      ValueKey<String>('calendar.statusLegend.$status');
  static ValueKey<String> statusMarker(DateTime day) =>
      ValueKey<String>('calendar.status.${day.year}-${day.month}-${day.day}');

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
  static ValueKey<String> timeWindowDescription(String id) =>
      ValueKey<String>('calendar.timeWindowDescription.$id');
  static const askPriest = ValueKey<String>('calendar.askPriest');
  static const askPriestArt = ValueKey<String>('calendar.askPriestArt');
  static const askPriestCaption = ValueKey<String>('calendar.askPriestCaption');

  /// The scrolling row of muhurta purpose chips.
  static const purposeChips = ValueKey<String>('calendar.purposeChips');

  /// One purpose chip, addressed by its purpose name.
  static ValueKey<String> purposeChip(String purpose) =>
      ValueKey<String>('calendar.purposeChip.$purpose');

  /// The shimmering rows standing in for the selected purpose's hours while
  /// they load.
  static const muhurtaLoading = ValueKey<String>('calendar.muhurtaLoading');

  /// One placeholder row in [muhurtaLoading], by its position.
  static ValueKey<String> timeWindowPlaceholder(int index) =>
      ValueKey<String>('calendar.timeWindowPlaceholder.$index');

  /// Why the selected purpose's hours could not be shown.
  static const muhurtaEmpty = ValueKey<String>('calendar.muhurtaEmpty');
  static const muhurtaMessage = ValueKey<String>('calendar.muhurtaMessage');

  /// Reads the selected purpose's hours again.
  static const muhurtaRetry = ValueKey<String>('calendar.muhurtaRetry');

  /// The body under the selector for each sub-tab.
  static const personalizedView = ValueKey<String>('calendar.personalizedView');
  static const journalView = ValueKey<String>('calendar.journalView');
}
