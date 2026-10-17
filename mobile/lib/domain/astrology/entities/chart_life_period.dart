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
    Map<String, String>? meaning,
    // The public argument stays named meaning; the backing map stays private.
    // ignore: prefer_initializing_formals
  }) : _meaning = meaning;

  final AstrologyPlanet planet;
  final DateTime start;
  final DateTime end;
  final List<ChartLifePeriod> children;
  final Map<String, String>? _meaning;

  /// Optional localized Markdown or plain text, preserved verbatim.
  ///
  /// Returns an immutable snapshot while retaining const construction.
  Map<String, String>? get meaning {
    final value = _meaning;
    return value == null ? null : Map<String, String>.unmodifiable(value);
  }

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

  /// Latest-starting ongoing period, else earliest future, else latest past end.
  ///
  /// Ties prefer the latest other date for ongoing/past periods, the earliest
  /// end for future periods, then ascending [id]. Input order is unchanged.
  static ChartLifePeriod? pickDefault(
    List<ChartLifePeriod> periods,
    DateTime now,
  ) {
    final ranked = List<ChartLifePeriod>.of(periods)
      ..sort((a, b) {
        final phase = a.phaseAt(now);
        final otherPhase = b.phaseAt(now);
        int rank(ChartLifePeriodPhase value) => switch (value) {
          ChartLifePeriodPhase.current => 0,
          ChartLifePeriodPhase.upcoming => 1,
          ChartLifePeriodPhase.past => 2,
        };
        final byPhase = rank(phase).compareTo(rank(otherPhase));
        if (byPhase != 0) return byPhase;
        final byDate = switch (phase) {
          ChartLifePeriodPhase.current => b.start.compareTo(a.start),
          ChartLifePeriodPhase.upcoming => a.start.compareTo(b.start),
          ChartLifePeriodPhase.past => b.end.compareTo(a.end),
        };
        if (byDate != 0) return byDate;
        final byOtherDate = switch (phase) {
          ChartLifePeriodPhase.current => b.end.compareTo(a.end),
          ChartLifePeriodPhase.upcoming => a.end.compareTo(b.end),
          ChartLifePeriodPhase.past => b.start.compareTo(a.start),
        };
        return byOtherDate != 0 ? byOtherDate : a.id.compareTo(b.id);
      });
    return ranked.firstOrNull;
  }

  static DateTime _day(DateTime value) =>
      DateTime.utc(value.year, value.month, value.day);

  static String _iso(DateTime value) =>
      value.toIso8601String().split('T').first;
}
