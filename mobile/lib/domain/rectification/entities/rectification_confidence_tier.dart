/// Confidence tier for a [ProposedTime], mirroring the backend's
/// `ConfidenceTier` (`backend/src/modules/rectification/interfaces/proposed-time.interface.ts`).
enum RectificationConfidenceTier { veryHigh, high, moderate, low }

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
