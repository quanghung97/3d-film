import 'package:json_annotation/json_annotation.dart';

/// Astrology calculation system shared by readings, transits and Synastry.
///
/// The mode is business data; individual screens can still choose the same
/// visual layout for both systems.
enum AstrologyMode {
  @JsonValue('western')
  western('western'),

  @JsonValue('vedic')
  vedic('vedic');

  const AstrologyMode(this.wireValue);

  /// Exact value used by backend contracts and local caches.
  final String wireValue;

  /// Parses a persisted wire value or rejects the corrupt cache record.
  static AstrologyMode fromWireValue(String value) {
    for (final mode in values) {
      if (mode.wireValue == value) return mode;
    }
    throw FormatException('Unknown astrology mode: $value');
  }
}
