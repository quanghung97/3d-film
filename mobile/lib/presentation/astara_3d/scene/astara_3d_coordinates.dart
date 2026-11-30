import 'dart:math' as math;

import 'package:astara/domain/astrology/entities/zodiac_sign.dart';

/// Converts complete chart sign/degree data into its illustrative scene point.
abstract final class Astara3dCoordinates {
  /// Filament world-space orbit for the natal planets, scaled from ban-giao.
  static const natalOrbitRadius = 4.26;

  /// Small lift keeps planet surfaces above the dial, as in the source scene.
  static const natalPlanetHeight = 0.14;

  static (double, double, double)? planetPosition({
    required ZodiacSign? sign,
    required String? degree,
    double radius = natalOrbitRadius,
    double height = natalPlanetHeight,
  }) {
    if (sign == null || sign.index >= 12) return null;
    final longitude = parseDegree(degree);
    if (longitude == null) return null;
    final angle = (sign.index * 30 + longitude) * math.pi / 180;
    return (math.sin(angle) * radius, height, -math.cos(angle) * radius);
  }

  /// Parses decimal degrees or explicit degree/minute/second text.
  ///
  /// Ambiguous strings are omitted instead of being interpreted as a position.
  static double? parseDegree(String? value) {
    if (value == null) return null;
    final text = value.trim();
    final decimal = RegExp(r'^(\d{1,2}(?:[.,]\d+)?)$').firstMatch(text);
    if (decimal != null) {
      return _validDegrees(
        double.tryParse(decimal.group(1)!.replaceAll(',', '.')),
      );
    }

    final dms = RegExp(
      r'''^(\d{1,2}(?:[.,]\d+)?)\s*°(?:\s*(\d{1,2})\s*[′'](?:\s*(\d{1,2}(?:[.,]\d+)?)\s*[″"])?)?$''',
    ).firstMatch(text);
    if (dms == null) return null;
    final degrees = double.tryParse(dms.group(1)!.replaceAll(',', '.'));
    if (dms.group(2) != null &&
        (dms.group(1)!.contains('.') || dms.group(1)!.contains(','))) {
      return null;
    }
    final minutes = int.tryParse(dms.group(2) ?? '0');
    final seconds = double.tryParse((dms.group(3) ?? '0').replaceAll(',', '.'));
    if (minutes == null || minutes >= 60 || seconds == null || seconds >= 60) {
      return null;
    }
    return _validDegrees(
      degrees == null ? null : degrees + minutes / 60 + seconds / 3600,
    );
  }

  static double? _validDegrees(double? value) =>
      value != null && value >= 0 && value < 30 ? value : null;
}
