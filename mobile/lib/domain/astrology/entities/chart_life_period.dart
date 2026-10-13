import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';

/// Where a period sits relative to a reference day.
enum ChartLifePeriodPhase { past, current, upcoming }

/// One dated planetary period (a major period or one of its sub-periods).
///
/// Dates are date-only UTC values; [end] is exclusive. [children] holds the
/// next tier down, empty when the engine provides none.
final class ChartLifePeriod {
  const ChartLifePeriod({
    required this.planet,
    required this.start,
    required this.end,
    this.children = const [],
  });

  final AstrologyPlanet planet;
  final DateTime start;
  final DateTime end;
  final List<ChartLifePeriod> children;

  /// Stable identity; the dates keep a recurring lord from colliding.
  String get id => '${planet.name}-${_iso(start)}-${_iso(end)}';

  ChartLifePeriodPhase phaseAt(DateTime now) {
    final today = _day(now);
    if (today.isBefore(start)) return ChartLifePeriodPhase.upcoming;
    if (today.isBefore(end)) return ChartLifePeriodPhase.current;
    return ChartLifePeriodPhase.past;
  }

  /// Elapsed share of the period, clamped to 0..1.
  double progressAt(DateTime now) {
    final total = end.difference(start).inDays;
    if (total <= 0) return 1;
    final elapsed = _day(now).difference(start).inDays;
    return (elapsed / total).clamp(0.0, 1.0);
  }

  int elapsedPercentAt(DateTime now) => (progressAt(now) * 100).round();

  int remainingPercentAt(DateTime now) => 100 - elapsedPercentAt(now);

  /// Whole days left, never negative.
  int remainingDaysAt(DateTime now) {
    final days = end.difference(_day(now)).inDays;
    return days < 0 ? 0 : days;
  }

  /// Whole days until [start], never negative.
  int daysUntilStartAt(DateTime now) {
    final days = start.difference(_day(now)).inDays;
    return days < 0 ? 0 : days;
  }

  /// The period containing [now], else the next upcoming one, else the last.
  static ChartLifePeriod? pickDefault(
    List<ChartLifePeriod> periods,
    DateTime now,
  ) {
    if (periods.isEmpty) return null;
    for (final period in periods) {
      if (period.phaseAt(now) == ChartLifePeriodPhase.current) return period;
    }
    for (final period in periods) {
      if (period.phaseAt(now) == ChartLifePeriodPhase.upcoming) return period;
    }
    return periods.last;
  }

  static DateTime _day(DateTime value) =>
      DateTime.utc(value.year, value.month, value.day);

  static String _iso(DateTime value) =>
      value.toIso8601String().split('T').first;
}
