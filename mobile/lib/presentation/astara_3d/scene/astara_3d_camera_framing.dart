import 'dart:math' as math;

/// Camera bounds shared by chart overview and exploration framing.
abstract final class Astara3dCameraFraming {
  /// Outer reach of the zodiac spokes and gyro in the Filament scene.
  static const chartSceneRadius = 6.21;

  /// Keeps the radius-90 sky dome in view from the opening camera shot.
  static const minimumCullingFar = 200.0;

  /// Keeps the full outer chart marks inside the overview viewport.
  static const overviewFitMargin = 1.02;

  /// Leaves a visible margin around a focused object.
  static const focusFitMargin = 1.15;

  static double overviewDistance({
    required double sceneRadius,
    required double horizontalFieldOfViewDegrees,
  }) {
    if (!sceneRadius.isFinite || sceneRadius <= 0) {
      throw ArgumentError.value(sceneRadius, 'sceneRadius');
    }
    if (!horizontalFieldOfViewDegrees.isFinite ||
        horizontalFieldOfViewDegrees <= 0 ||
        horizontalFieldOfViewDegrees >= 180) {
      throw ArgumentError.value(
        horizontalFieldOfViewDegrees,
        'horizontalFieldOfViewDegrees',
      );
    }
    return sceneRadius *
        overviewFitMargin /
        math.tan(horizontalFieldOfViewDegrees * math.pi / 360);
  }

  /// Fits a bounding sphere inside the narrower dimension of the camera view.
  static double fitSphereDistance({
    required double radius,
    required double horizontalFieldOfViewDegrees,
    required double verticalFieldOfViewDegrees,
  }) {
    if (!radius.isFinite || radius <= 0) {
      throw ArgumentError.value(radius, 'radius');
    }
    if (!horizontalFieldOfViewDegrees.isFinite ||
        horizontalFieldOfViewDegrees <= 0 ||
        horizontalFieldOfViewDegrees >= 180) {
      throw ArgumentError.value(
        horizontalFieldOfViewDegrees,
        'horizontalFieldOfViewDegrees',
      );
    }
    if (!verticalFieldOfViewDegrees.isFinite ||
        verticalFieldOfViewDegrees <= 0 ||
        verticalFieldOfViewDegrees >= 180) {
      throw ArgumentError.value(
        verticalFieldOfViewDegrees,
        'verticalFieldOfViewDegrees',
      );
    }
    final narrowestHalfFieldOfView =
        math.min(horizontalFieldOfViewDegrees, verticalFieldOfViewDegrees) *
        math.pi /
        360;
    return radius * focusFitMargin / math.sin(narrowestHalfFieldOfView);
  }
}
