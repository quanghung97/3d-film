/// RECTIFICATION_SESSION state machine, mirroring the backend's
/// `RectificationStatus` (`backend/src/modules/rectification/enums/rectification-status.enum.ts`).
enum RectificationStatus {
  collecting,
  processing,
  proposed,
  applied,
  abandoned,
}

/// Bidirectional wire mapping for [RectificationStatus].
///
/// Kept as a hand-written extension (rather than `@JsonValue`) so it stays
/// directly unit-testable before any data-layer model exists to drive
/// `json_serializable` codegen for this feature.
extension RectificationStatusWire on RectificationStatus {
  /// The exact backend enum value.
  String get wireValue => switch (this) {
    RectificationStatus.collecting => 'collecting',
    RectificationStatus.processing => 'processing',
    RectificationStatus.proposed => 'proposed',
    RectificationStatus.applied => 'applied',
    RectificationStatus.abandoned => 'abandoned',
  };
}

/// Parses a backend `RectificationStatus` wire value.
extension RectificationStatusParsing on String {
  RectificationStatus toRectificationStatus() => switch (this) {
    'collecting' => RectificationStatus.collecting,
    'processing' => RectificationStatus.processing,
    'proposed' => RectificationStatus.proposed,
    'applied' => RectificationStatus.applied,
    'abandoned' => RectificationStatus.abandoned,
    _ => throw ArgumentError('Unknown RectificationStatus wire value: $this'),
  };
}
