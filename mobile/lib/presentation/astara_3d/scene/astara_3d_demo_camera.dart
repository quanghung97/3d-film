import 'dart:math' as math;
import 'dart:ui' show Rect;

import 'package:thermion_dart/thermion_dart.dart';

typedef Astara3dDemoCameraPose = ({
  Vector3 position,
  Vector3 focus,
  Vector3 up,
});

/// Frames chart subjects in the unobscured part of the mobile viewport.
abstract final class Astara3dDemoCamera {
  /// Look into each sign from its own side of the shared chart.
  static Vector3 signViewDirection(int index) =>
      _radialViewDirection((index + 0.5) * math.pi * 2 / 12);

  /// Reveal the catalog's vertical structure without changing chart north.
  static Vector3 nakshatraViewDirection(int index) =>
      _radialViewDirection((index + 0.5) * math.pi * 2 / 27);

  static Vector3 _radialViewDirection(double angle) {
    const tilt = math.pi / 6;
    return Vector3(
      math.sin(angle) * math.sin(tilt),
      math.cos(tilt),
      -math.cos(angle) * math.sin(tilt),
    );
  }

  static Astara3dDemoCameraPose frame({
    required List<({Vector3 position, double radius})> subjects,
    required double horizontalFovDegrees,
    required double verticalFovDegrees,
    required Rect safeRect,
    Vector3? viewDirection,
    Vector3? cameraUp,
    Vector3? focusPoint,
  }) {
    // The demo's 37° interactive pitch maps its XY chart into Filament's XZ.
    const pitch = 37 * math.pi / 180;
    final toward =
        viewDirection?.clone() ?? Vector3(0, math.cos(pitch), -math.sin(pitch));
    toward.normalize();
    final preferredUp = cameraUp?.clone() ?? Vector3(0, 0, 1);
    final right = preferredUp.cross(toward)..normalize();
    final up = toward.cross(right)..normalize();
    final center = focusPoint?.clone() ?? Vector3.zero();
    if (focusPoint == null) {
      for (final subject in subjects) {
        center.add(subject.position);
      }
      center.scale(1 / subjects.length);
    }
    final tanH = math.tan(horizontalFovDegrees * math.pi / 360);
    final tanV = math.tan(verticalFovDegrees * math.pi / 360);
    final left = safeRect.left * 2 - 1;
    final rightBound = safeRect.right * 2 - 1;
    final top = 1 - safeRect.top * 2;
    final bottom = 1 - safeRect.bottom * 2;
    final focusX = (left + rightBound) / 2;
    final focusY = (top + bottom) / 2;

    Vector3 focusAt(double distance) =>
        center -
        right * (focusX * distance * tanH) -
        up * (focusY * distance * tanV);

    bool fits(double distance) {
      final focus = focusAt(distance);
      for (final subject in subjects) {
        final relative = subject.position - focus;
        final depth = distance - relative.dot(toward);
        final near = depth - subject.radius;
        final far = depth + subject.radius;
        if (near <= 0) return false;
        final x = relative.dot(right);
        final y = relative.dot(up);
        final minX =
            math.min((x - subject.radius) / near, (x - subject.radius) / far) /
            tanH;
        final maxX =
            math.max((x + subject.radius) / near, (x + subject.radius) / far) /
            tanH;
        final minY =
            math.min((y - subject.radius) / near, (y - subject.radius) / far) /
            tanV;
        final maxY =
            math.max((y + subject.radius) / near, (y + subject.radius) / far) /
            tanV;
        if (minX < left || maxX > rightBound || minY < bottom || maxY > top) {
          return false;
        }
      }
      return true;
    }

    var high = 1.0;
    while (!fits(high)) {
      high *= 2;
    }
    var low = 0.0;
    for (var step = 0; step < 28; step++) {
      final middle = (low + high) / 2;
      if (fits(middle)) {
        high = middle;
      } else {
        low = middle;
      }
    }
    final distance = high * 1.025;
    final focus = focusAt(distance);
    return (position: focus + toward * distance, focus: focus, up: preferredUp);
  }
}
