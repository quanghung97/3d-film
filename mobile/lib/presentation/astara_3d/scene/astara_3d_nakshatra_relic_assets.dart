import 'dart:math' as math;

import 'package:astara/presentation/astara_3d/scene/astara_3d_nakshatra_constellations.dart';
import 'package:thermion_flutter/thermion_flutter.dart';

abstract final class Astara3dNakshatraRelicAssets {
  static const directory = 'assets/astara_3d/nakshatra_relic_v2';

  // Asset transforms use native scene units, not Flutter layout dimensions.
  static const overviewScale = 0.5;

  static String assetPathForIndex(int index) {
    RangeError.checkValidIndex(
      index,
      Astara3dNakshatraConstellations.patterns,
      'index',
    );
    final pattern = Astara3dNakshatraConstellations.patterns[index];
    final name = pattern.name.toLowerCase().replaceAll(' ', '_');
    final number = (index + 1).toString().padLeft(2, '0');
    return '$directory/${number}_$name.glb';
  }

  static Matrix4 transformFor({
    required Vector3 center,
    required double longitudeDegrees,
    required double scale,
  }) {
    if (!longitudeDegrees.isFinite) {
      throw ArgumentError.value(longitudeDegrees, 'longitudeDegrees');
    }
    if (!scale.isFinite || scale <= 0) {
      throw ArgumentError.value(scale, 'scale', 'must be positive and finite');
    }

    return Matrix4.identity()
      ..rotateY(-longitudeDegrees * math.pi / 180)
      ..scaleByVector3(Vector3.all(scale))
      ..setTranslation(center);
  }
}
