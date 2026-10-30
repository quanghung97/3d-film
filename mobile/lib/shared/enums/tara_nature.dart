import 'package:json_annotation/json_annotation.dart';

/// Canonical Tara nature supplied by the calendar engine.
enum TaraNature {
  @JsonValue('favorable')
  favorable,
  @JsonValue('unfavorable')
  unfavorable,
  @JsonValue('neutral')
  neutral,
}
