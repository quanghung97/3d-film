import 'package:json_annotation/json_annotation.dart';

/// Time horizon accepted by the life-map interpretation API.
enum InterpretationTimeScope {
  /// A single calendar day.
  @JsonValue('day')
  day,

  /// The week containing the requested date.
  @JsonValue('week')
  week,

  /// The month containing the requested date.
  @JsonValue('month')
  month,

  /// The year containing the requested date.
  @JsonValue('year')
  year,

  /// Date-independent reading that reuses the user's original stored
  /// topic content.
  @JsonValue('all_time')
  allTime,
}
