import 'package:json_annotation/json_annotation.dart';

/// Backend's closed three-way reading of how favourable a period or day is.
///
/// Shared by Synastry dasha periods and the Personalized Calendar's day
/// summary; the wire values are exactly `supportive`, `neutral`, `caution`.
enum AstrologyTag {
  @JsonValue('supportive')
  supportive,
  @JsonValue('neutral')
  neutral,
  @JsonValue('caution')
  caution,
}
