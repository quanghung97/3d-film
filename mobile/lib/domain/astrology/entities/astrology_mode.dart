import 'package:json_annotation/json_annotation.dart';
import 'package:lifelight/core/i18n/l10n.dart';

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

  /// Serializes a Retrofit query parameter with the canonical wire value.
  String toJson() => wireValue;

  /// Parses a persisted wire value or rejects the corrupt cache record.
  static AstrologyMode fromWireValue(String value) {
    for (final mode in values) {
      if (mode.wireValue == value) return mode;
    }
    throw FormatException('Unknown astrology mode: $value');
  }
}

extension AstrologyModeExtension on AstrologyMode {
  String get description {
    switch (this) {
      case AstrologyMode.western:
        return l10n.westernDescription;
      case AstrologyMode.vedic:
        return l10n.vedicDescription;
    }
  }
}
