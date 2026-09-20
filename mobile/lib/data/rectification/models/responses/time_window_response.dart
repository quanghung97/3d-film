import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/rectification/entities/time_window.dart';

part 'time_window_response.freezed.dart';
part 'time_window_response.g.dart';

/// Wire shape of the backend's `TimeWindow`
/// (`backend/src/modules/rectification/interfaces/time-window.interface.ts`),
/// reused for `timeRangeLimit`, `searchWindow`, `estimatedWindow`'s echo, and
/// a `result` frame's `narrowedWindow`.
@freezed
abstract class TimeWindowResponse with _$TimeWindowResponse {
  const factory TimeWindowResponse({
    /// Local start bound, "HH:MM", under `start`.
    required String start,

    /// Local end bound, "HH:MM", under `end`.
    required String end,
  }) = _TimeWindowResponse;

  factory TimeWindowResponse.fromJson(Map<String, dynamic> json) =>
      _$TimeWindowResponseFromJson(json);
}

extension TimeWindowResponseMapping on TimeWindowResponse {
  TimeWindow toEntity() => TimeWindow(start: start, end: end);
}
