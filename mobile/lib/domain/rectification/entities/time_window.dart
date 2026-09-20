import 'package:freezed_annotation/freezed_annotation.dart';

part 'time_window.freezed.dart';

/// A local "HH:MM" bound pair, mirroring the backend's `TimeWindow`
/// (`backend/src/modules/rectification/interfaces/time-window.interface.ts`).
@freezed
abstract class TimeWindow with _$TimeWindow {
  const factory TimeWindow({
    /// Local start bound, "HH:MM".
    required String start,

    /// Local end bound, "HH:MM".
    required String end,
  }) = _TimeWindow;
}
