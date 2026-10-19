import 'package:lifelight/shared/enums/astrology_tag.dart';
import 'package:meta/meta.dart';

/// One day of the month overview: its date and, when the engine could judge
/// it, how favourable the day is for the reader.
@immutable
final class CalendarDaySummary {
  const CalendarDaySummary({required this.date, this.tag});

  /// The calendar day at local midnight.
  final DateTime date;

  /// The day's reading; null when the engine had no personal factors for it
  /// or sent a value this build does not know. Never a stand-in for neutral.
  final AstrologyTag? tag;

  @override
  bool operator ==(Object other) =>
      other is CalendarDaySummary && other.date == date && other.tag == tag;

  @override
  int get hashCode => Object.hash(date, tag);

  @override
  String toString() => 'CalendarDaySummary(date: $date, tag: $tag)';
}
