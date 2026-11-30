import 'dart:typed_data';

import 'package:thermion_dart/thermion_dart.dart';

/// Geometry and material constants for the camera-facing lunar-node rim glow.
abstract final class Astara3dNodeGlowGeometry {
  static const surfaceTextureAsset =
      'assets/astara_3d/node-black-hole-surface.png';
  static const rimGlowTextureAsset = 'assets/astara_3d/node-rim-glow.png';
  static const planetGlowTextureAsset = 'assets/astara_3d/planet-soft-glow.png';
  static const outerRadiusScale = 1.3;
  static const materialOpacity = 0.16;

  /// Creates a UV-mapped local XY quad. Rotate it to face the active camera.
  ///
  /// The material supplies the glow alpha; this geometry intentionally has no
  /// vertex-alpha colors.
  static Geometry createBillboard({required double radius}) {
    final vertices = Float32List.fromList([
      -radius,
      -radius,
      0,
      radius,
      -radius,
      0,
      radius,
      radius,
      0,
      -radius,
      radius,
      0,
    ]);
    final normals = Float32List.fromList([0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1]);
    final uvs = Float32List.fromList([0, 0, 1, 0, 1, 1, 0, 1]);

    return Geometry(vertices, [0, 1, 2, 0, 2, 3], normals: normals, uvs: uvs);
  }

  /// Orients the quad with the camera and places it just behind the node.
  static Matrix4 billboardTransform({
    required Matrix4 cameraModelMatrix,
    required Vector3 position,
    required double depthOffset,
  }) {
    final cameraPosition = cameraModelMatrix.getTranslation();
    final directionToCamera = cameraPosition - position;
    if (directionToCamera.length2 > 1e-8) {
      directionToCamera.normalize();
    } else {
      directionToCamera.setValues(0, 0, 1);
    }
    final billboardPosition = position - directionToCamera * depthOffset;
    return Matrix4.copy(cameraModelMatrix)..setTranslation(billboardPosition);
  }

  /// Keeps textured surfaces clear while allowing a soft core on dark nodes.
  static Matrix4 planetBillboardTransform({
    required Matrix4 cameraModelMatrix,
    required Vector3 position,
    required double radius,
    required double scale,
    bool luminousCore = false,
  }) => billboardTransform(
    cameraModelMatrix: cameraModelMatrix,
    position: position,
    depthOffset: radius * (luminousCore ? -1.04 : 0.08) * scale,
  )..scaleByDouble(scale, scale, scale, 1);
}
