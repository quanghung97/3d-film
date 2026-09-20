import 'time_window.dart';

/// The six birth-period chips offered on the rectification screening screen
/// (SRS 0.2, Figma `chips-grid-time`: Morning · Afternoon · Evening · Noon ·
/// Late night · Dawn).
enum BirthPeriod { dawn, morning, noon, afternoon, evening, lateNight }

/// Maps a [BirthPeriod] chip selection to the concrete local "HH:MM"
/// [TimeWindow] sent to the backend as `estimatedWindow`.
///
/// ASSUMPTION: neither the Figma audit nor the SRS specifies exact hour
/// bounds for these chips — see the API contract note
/// (`docs/specs/planning/rectification/rectification-2026-09-19-api-contract.md`)
/// for the reasoning and for flagging this to design/product for
/// confirmation. The six windows below are a non-overlapping partition of
/// the full day, in common Vietnamese "buổi" usage. [lateNight] wraps past
/// midnight (`start` > `end`); callers that need a literal duration must
/// account for that wraparound.
extension BirthPeriodWindow on BirthPeriod {
  TimeWindow get window => switch (this) {
    BirthPeriod.dawn => const TimeWindow(start: '04:00', end: '06:00'),
    BirthPeriod.morning => const TimeWindow(start: '06:00', end: '11:00'),
    BirthPeriod.noon => const TimeWindow(start: '11:00', end: '13:00'),
    BirthPeriod.afternoon => const TimeWindow(start: '13:00', end: '18:00'),
    BirthPeriod.evening => const TimeWindow(start: '18:00', end: '22:00'),
    BirthPeriod.lateNight => const TimeWindow(start: '22:00', end: '04:00'),
  };
}
