import 'package:json_annotation/json_annotation.dart';
import 'package:lifelight/core/i18n/l10n.dart';

/// Astrology calculation system shared by readings, transits and Synastry.
///
/// The mode is business data; individual screens can still choose the same
/// visual layout for both systems.
enum AstrologyMode {
  @JsonValue('western')
  western,

  @JsonValue('vedic')
  vedic,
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
