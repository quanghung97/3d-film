import 'package:json_annotation/json_annotation.dart';

/// Planetary motion marker emitted by `PartnerChartResult`.
enum PartnerChartPlanetMotion {
  @JsonValue('R')
  retrograde,
  @JsonValue('D')
  direct,
}
