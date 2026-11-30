import 'dart:math' as math;

import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:thermion_flutter/thermion_flutter.dart';

/// Source-space bounds measured from each bundled GLB scene graph.
typedef Astara3dGltfBounds = ({
  double minX,
  double minY,
  double minZ,
  double maxX,
  double maxY,
  double maxZ,
});

/// Fits bundled GLB source bounds to the shared scene-world radius.
abstract final class Astara3dAssetFit {
  /// The shared planet model used for both natal and transit renderings.
  static String? planetModelPath(AstrologyPlanet planet) => switch (planet) {
    AstrologyPlanet.moon => 'assets/astara_3d/moon.glb',
    AstrologyPlanet.mercury => 'assets/astara_3d/mercury.glb',
    AstrologyPlanet.venus => 'assets/astara_3d/venus.glb',
    AstrologyPlanet.mars => 'assets/astara_3d/mars.glb',
    AstrologyPlanet.jupiter => 'assets/astara_3d/jupiter.glb',
    AstrologyPlanet.saturn => 'assets/astara_3d/saturn.glb',
    _ => null,
  };

  /// Bounds include nested node transforms and position accessor bounds.
  static const sourceBounds = <String, Astara3dGltfBounds>{
    'moon.glb': (
      minX: 0.000002,
      minY: -0.169374,
      minZ: -0.075631,
      maxX: 2.000004,
      maxY: 1.830626,
      maxZ: 1.924370,
    ),
    'venus.glb': (
      minX: 0.000002,
      minY: -0.169374,
      minZ: -0.075631,
      maxX: 2.000004,
      maxY: 1.830626,
      maxZ: 1.924370,
    ),
    'mars.glb': (
      minX: -99.99986,
      minY: -100.00002,
      minZ: -99.99984,
      maxX: 99.99995,
      maxY: 100.00002,
      maxZ: 99.99991,
    ),
    'mercury.glb': (minX: -1, minY: -1, minZ: -1, maxX: 1, maxY: 1, maxZ: 1),
    'jupiter.glb': (minX: -1, minY: -1, minZ: -1, maxX: 1, maxY: 1, maxZ: 1),
    'saturn.glb': (
      minX: -467.84926,
      minY: -182.00276,
      minZ: -463.75991,
      maxX: 466.88924,
      maxY: 182.00264,
      maxZ: 470.97715,
    ),
    'sun-hero.glb': (
      minX: -10.1,
      minY: -10.1,
      minZ: -10.1,
      maxX: 10.1,
      maxY: 10.1,
      maxZ: 10.1,
    ),
    'milky-way-dome.glb': (
      minX: -1.3646,
      minY: -1.3646,
      minZ: -1,
      maxX: 1.3646,
      maxY: 1.3646,
      maxZ: 1,
    ),
  };

  /// Returns a transform that centers the source bounds and fits its longest
  /// dimension to twice [radius] at [position].
  static Matrix4 transformForGltf({
    required String filename,
    required Vector3 position,
    required double radius,
  }) {
    final bounds = sourceBounds[filename];
    if (bounds == null) throw ArgumentError.value(filename, 'filename');
    final sizeX = bounds.maxX - bounds.minX;
    final sizeY = bounds.maxY - bounds.minY;
    final sizeZ = bounds.maxZ - bounds.minZ;
    final sourceDiameter = math.max(sizeX, math.max(sizeY, sizeZ));
    if (!sourceDiameter.isFinite || sourceDiameter <= 0) {
      throw ArgumentError.value(bounds, 'bounds', 'must have finite size');
    }
    if (!radius.isFinite || radius <= 0) {
      throw ArgumentError.value(
        radius,
        'radius',
        'must be positive and finite',
      );
    }

    final scale = radius * 2 / sourceDiameter;
    final center = Vector3(
      (bounds.minX + bounds.maxX) / 2,
      (bounds.minY + bounds.maxY) / 2,
      (bounds.minZ + bounds.maxZ) / 2,
    );
    return Matrix4.diagonal3Values(scale, scale, scale)
      ..setTranslation(position - center * scale);
  }
}
