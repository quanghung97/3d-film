import 'package:json_annotation/json_annotation.dart';

/// Confidence tier for a [ProposedTime], mirroring the backend's
/// `ConfidenceTier` (`backend/src/modules/rectification/interfaces/proposed-time.interface.ts`).
///
/// Annotated with `@JsonValue` (in addition to the hand-written
/// [RectificationConfidenceTierWire] below) so `ProposedTimeResponse`'s
/// generated `json_serializable` code can decode this field directly.
enum RectificationConfidenceTier {
  @JsonValue('Very High')
  veryHigh,
  @JsonValue('High')
  high,
  @JsonValue('Moderate')
  moderate,
  @JsonValue('Low')
  low,
}

/// Bidirectional wire mapping for [RectificationConfidenceTier].
///
/// Kept as a hand-written extension (rather than `@JsonValue`) so it stays
/// directly unit-testable before any data-layer model exists to drive
/// `json_serializable` codegen for this feature.
extension RectificationConfidenceTierWire on RectificationConfidenceTier {
  /// The exact backend enum value, e.g. `'Very High'`.
  String get wireValue => switch (this) {
    RectificationConfidenceTier.veryHigh => 'Very High',
    RectificationConfidenceTier.high => 'High',
    RectificationConfidenceTier.moderate => 'Moderate',
    RectificationConfidenceTier.low => 'Low',
  };
}

/// Backend `CONFIDENCE_SCORE_BY_TIER` fallback, mirrored so mobile can
/// derive `ProposedTime.confidenceScore` when a response omits it (before
/// the backend's A1 change ships). A presentation convention, not an engine
/// measurement — see `rectification_constants.dart`'s sibling note.
extension RectificationConfidenceTierDefaultScore on RectificationConfidenceTier {
  int get defaultScore => switch (this) {
    RectificationConfidenceTier.veryHigh => 90,
    RectificationConfidenceTier.high => 65,
    RectificationConfidenceTier.moderate => 42,
    RectificationConfidenceTier.low => 20,
  };
}

/// Parses a backend `ConfidenceTier` wire value.
extension RectificationConfidenceTierParsing on String {
  RectificationConfidenceTier toRectificationConfidenceTier() => switch (this) {
    'Very High' => RectificationConfidenceTier.veryHigh,
    'High' => RectificationConfidenceTier.high,
    'Moderate' => RectificationConfidenceTier.moderate,
    'Low' => RectificationConfidenceTier.low,
    _ => throw ArgumentError(
      'Unknown RectificationConfidenceTier wire value: $this',
    ),
  };
}
