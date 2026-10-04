import 'package:meta/meta.dart';

/// Whether a time window favours the reader or warns them off.
enum CalendarWindowPolarity { lucky, badLuck }

/// One window of the reader's day on the Personalized Calendar: when it runs,
/// whether it is lucky, and what it is good or bad for.
@immutable
final class CalendarTimeWindow {
  const CalendarTimeWindow({
    required this.id,
    required this.start,
    required this.end,
    required this.polarity,
    required this.description,
  });

  /// Stable identity within its day.
  final String id;

  /// Local start and end of the window.
  final DateTime start;
  final DateTime end;

  final CalendarWindowPolarity polarity;

  /// What the window is good or bad for, already in the reader's language.
  final String description;
}
