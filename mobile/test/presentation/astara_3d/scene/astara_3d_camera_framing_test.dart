import 'dart:math' as math;

import 'package:astara/presentation/astara_3d/scene/astara_3d_camera_framing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'overview distance fits the chart boundary inside the horizontal frame',
    () {
      const sceneRadius = Astara3dCameraFraming.chartSceneRadius;
      const horizontalFieldOfViewDegrees = 38.0;

      final distance = Astara3dCameraFraming.overviewDistance(
        sceneRadius: sceneRadius,
        horizontalFieldOfViewDegrees: horizontalFieldOfViewDegrees,
      );
      final halfFrameWidth =
          distance * math.tan(horizontalFieldOfViewDegrees * math.pi / 360);

      expect(
        halfFrameWidth / sceneRadius,
        greaterThanOrEqualTo(Astara3dCameraFraming.overviewFitMargin),
      );
    },
  );
}
