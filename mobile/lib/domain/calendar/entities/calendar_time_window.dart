import 'package:meta/meta.dart';

/// The five purpose-specific Muhurta ratings, distinct from day-level status.
enum CalendarWindowPolarity { veryLucky, lucky, neutral, caution, badLuck }

/// One window of the reader's day on the Personalized Calendar: when it runs,
/// its purpose-specific quality, and what it is good or bad for.
@immutable
final class CalendarTimeWindow {
  const CalendarTimeWindow({
    required this.id,
    required this.start,
    required this.end,
    required this.polarity,
    required this.description,
    this.startTime,
    this.endTime,
    this.supportiveReasons = const [],
    this.cautionReasons = const [],
    this.infoTags = const [],
  });

  /// Stable identity within its day.
  final String id;

  /// Local start and end of the window.
  final DateTime start;
  final DateTime end;

  /// Original local HH:mm labels, including 24:00 for the final endpoint.
  final String? startTime;
  final String? endTime;

  /// Every localized reason and named hour, in the engine's original order.
  final List<String> supportiveReasons;
  final List<String> cautionReasons;
  final List<String> infoTags;

  final CalendarWindowPolarity polarity;

  /// What the window is good or bad for, already in the reader's language.
  final String description;
}
