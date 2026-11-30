import 'dart:math' as math;
import 'dart:ui';

import 'package:astara/presentation/astara_3d/scene/astara_3d_nakshatra_geometry.dart';
import 'package:thermion_dart/thermion_dart.dart';

/// Result of framing a natal planet with its symbolic Nakshatra pattern.
final class Astara3dNatalNakshatraFramingResult {
  const Astara3dNatalNakshatraFramingResult({
    required this.lookLongitudeDegrees,
    required this.patternScale,
    required this.visibleNodeCount,
    required this.totalNodeCount,
    required this.visibleFraction,
    required this.visibleSegmentFraction,
    required this.planetVisible,
    required this.signSignatureVisible,
    required this.meetsVisibilityTarget,
  });

  /// Camera aim longitude, normalized to [0, 360).
  final double lookLongitudeDegrees;

  /// Scale applied to the camera-facing pattern, between 0.5 and 1.
  final double patternScale;

  /// Number of node markers fitting the safe rectangle without planet occlusion.
  final int visibleNodeCount;

  /// Number of nodes in the Nakshatra pattern.
  final int totalNodeCount;

  /// Fraction of node markers fitting the safe rectangle without planet occlusion.
  final double visibleFraction;

  /// Fraction of the pattern's line length visible inside the safe rectangle.
  final double visibleSegmentFraction;

  /// Whether the projected planet sphere fits fully inside the safe rectangle.
  final bool planetVisible;

  /// Whether the sign signature's projected bounding box fits the safe rect.
  final bool signSignatureVisible;

  /// Whether both the planet and the 70% node visibility target fit.
  final bool meetsVisibilityTarget;
}

/// Selects a camera yaw and pattern scale using perspective projection.
abstract final class Astara3dNatalNakshatraFraming {
  static const eyeRadius = 0.25;
  static const cameraPitchDegrees = 15.0;
  static const focusRadius = 7.2;
  static const patternCenterRadius = 7.3;
  static const patternElevationDegrees = 22.5;
  static const minimumPatternScale = 0.5;
  static const _visibilityTarget = 0.7;
  static const _searchHalfSpanDegrees = 30.0;
  static const _searchStepDegrees = 0.5;
  static const _scaleStep = 0.05;
  static const _lineSamplesPerEdge = 16;
  static const _lineHalfWidth = 0.02;
  static const _signSignatureRadius = 6.75;
  static const _signSignatureElevationDegrees = 7.5;
  static const _signSignatureHalfSize = 0.6;
  static const _nakshatraCount = 27;

  static Astara3dNatalNakshatraFramingResult frame({
    required double planetLongitudeDegrees,
    required double planetOrbitRadius,
    required double planetHeight,
    required double planetVisualRadius,
    required int nakshatraIndex,
    required double horizontalFieldOfViewDegrees,
    required double verticalFieldOfViewDegrees,
    Rect safeRectNormalized = const Rect.fromLTRB(0, 0, 1, 1),
  }) {
    _validateInput(
      planetLongitudeDegrees: planetLongitudeDegrees,
      planetOrbitRadius: planetOrbitRadius,
      planetHeight: planetHeight,
      planetVisualRadius: planetVisualRadius,
      horizontalFieldOfViewDegrees: horizontalFieldOfViewDegrees,
      verticalFieldOfViewDegrees: verticalFieldOfViewDegrees,
      safeRect: safeRectNormalized,
    );
    final pattern = Astara3dNakshatraGeometry.patternForIndex(nakshatraIndex);
    final points = _normalizedPatternPoints(pattern.points);
    final totalNodeCount = points.length;
    final requiredNodeCount = (totalNodeCount * _visibilityTarget).ceil();
    final planetLongitude = _normalizeLongitude(planetLongitudeDegrees);
    final signCenterLongitude = (planetLongitude / 30).floor() * 30 + 15.0;
    final nakshatraCenterLongitude =
        (nakshatraIndex + 0.5) * 360 / _nakshatraCount;
    final signMidpointLongitude = _normalizeLongitude(
      (planetLongitude + signCenterLongitude) / 2,
    );
    final looks = _candidateLongitudes(
      preferredLongitude: signMidpointLongitude,
      planetLongitude: planetLongitude,
      nakshatraCenterLongitude: nakshatraCenterLongitude,
      signCenterLongitude: signCenterLongitude,
    );
    final cameraPitch = _radians(cameraPitchDegrees);
    final tangentPitch = math.tan(cameraPitch);
    final eyeHeight =
        planetHeight - tangentPitch * (planetOrbitRadius - eyeRadius);
    final cameraContexts = [
      for (final lookLongitude in looks)
        _cameraContext(
          lookLongitudeDegrees: lookLongitude,
          planetLongitudeDegrees: planetLongitude,
          eyeHeight: eyeHeight,
          horizontalFieldOfViewDegrees: horizontalFieldOfViewDegrees,
          verticalFieldOfViewDegrees: verticalFieldOfViewDegrees,
          safeRect: safeRectNormalized,
        ),
    ];
    final planetCenter = _pointAtLongitude(
      longitudeDegrees: planetLongitude,
      horizontalRadius: planetOrbitRadius,
      height: planetHeight,
    );
    final patternCenter = _patternCenter(nakshatraCenterLongitude);
    final signSignatureCorners = _signSignatureCorners(signCenterLongitude);
    final patternVisibilityPoints = _patternVisibilityPoints(
      normalizedPoints: points,
      patternLongitudeDegrees: nakshatraCenterLongitude,
      center: patternCenter,
    );
    final candidates = <_FramingCandidate>[];

    for (final context in cameraContexts) {
      final planetVisible = context.sphereFitsInside(
        planetCenter,
        planetVisualRadius,
      );
      final signSignatureVisible = context.pointsFitInside(
        signSignatureCorners,
      );
      for (var scaleStep = 0; scaleStep <= 10; scaleStep++) {
        final patternScale = 1 - scaleStep * _scaleStep;
        final visibility = _patternVisibility(
          context: context,
          points: patternVisibilityPoints,
          edges: pattern.edges,
          patternScale: patternScale,
          planetCenter: planetCenter,
          planetRadius: planetVisualRadius,
          patternCenter: patternCenter,
        );
        candidates.add(
          _FramingCandidate(
            lookLongitudeDegrees: context.lookLongitudeDegrees,
            patternScale: patternScale,
            visibleNodeCount: visibility.visibleNodeCount,
            visibleSegmentFraction: visibility.visibleSegmentFraction,
            totalNodeCount: totalNodeCount,
            planetVisible: planetVisible,
            signSignatureVisible: signSignatureVisible,
          ),
        );
      }
    }

    final visibleWithSign = candidates.where(
      (candidate) =>
          candidate.planetVisible &&
          candidate.visibleNodeCount >= requiredNodeCount &&
          candidate.visibleSegmentFraction >= _visibilityTarget &&
          candidate.signSignatureVisible,
    );
    final visibleWithPlanet = candidates.where(
      (candidate) =>
          candidate.planetVisible &&
          candidate.visibleNodeCount >= requiredNodeCount &&
          candidate.visibleSegmentFraction >= _visibilityTarget,
    );
    final best = visibleWithSign.isNotEmpty
        ? _bestSolution(
            visibleWithSign,
            preferredLongitude: signMidpointLongitude,
          )
        : visibleWithPlanet.isNotEmpty
        ? _bestSolution(
            visibleWithPlanet,
            preferredLongitude: signMidpointLongitude,
          )
        : _bestFallback(candidates, preferredLongitude: signMidpointLongitude);

    return Astara3dNatalNakshatraFramingResult(
      lookLongitudeDegrees: best.lookLongitudeDegrees,
      patternScale: best.patternScale,
      visibleNodeCount: best.visibleNodeCount,
      totalNodeCount: best.totalNodeCount,
      visibleFraction: best.visibleFraction,
      visibleSegmentFraction: best.visibleSegmentFraction,
      planetVisible: best.planetVisible,
      signSignatureVisible: best.signSignatureVisible,
      meetsVisibilityTarget: best.meetsVisibilityTarget,
    );
  }

  static _FramingCandidate _bestSolution(
    Iterable<_FramingCandidate> candidates, {
    required double preferredLongitude,
  }) {
    final values = candidates.toList(growable: false);
    values.sort((first, second) {
      final scaleOrder = second.patternScale.compareTo(first.patternScale);
      if (scaleOrder != 0) return scaleOrder;
      final countOrder = second.visibleNodeCount.compareTo(
        first.visibleNodeCount,
      );
      if (countOrder != 0) return countOrder;
      final lineOrder = second.visibleSegmentFraction.compareTo(
        first.visibleSegmentFraction,
      );
      if (lineOrder != 0) return lineOrder;
      if (first.signSignatureVisible != second.signSignatureVisible) {
        return first.signSignatureVisible ? -1 : 1;
      }
      return _angularDistance(
        first.lookLongitudeDegrees,
        preferredLongitude,
      ).compareTo(
        _angularDistance(second.lookLongitudeDegrees, preferredLongitude),
      );
    });
    return values.first;
  }

  static _FramingCandidate _bestFallback(
    Iterable<_FramingCandidate> candidates, {
    required double preferredLongitude,
  }) {
    final values = candidates.toList(growable: false);
    final hasVisiblePlanet = values.any((candidate) => candidate.planetVisible);
    values.sort((first, second) {
      if (hasVisiblePlanet && first.planetVisible != second.planetVisible) {
        return first.planetVisible ? -1 : 1;
      }
      final countOrder = second.visibleNodeCount.compareTo(
        first.visibleNodeCount,
      );
      if (countOrder != 0) return countOrder;
      final lineOrder = second.visibleSegmentFraction.compareTo(
        first.visibleSegmentFraction,
      );
      if (lineOrder != 0) return lineOrder;
      if (first.signSignatureVisible != second.signSignatureVisible) {
        return first.signSignatureVisible ? -1 : 1;
      }
      final scaleOrder = second.patternScale.compareTo(first.patternScale);
      if (scaleOrder != 0) return scaleOrder;
      return _angularDistance(
        first.lookLongitudeDegrees,
        preferredLongitude,
      ).compareTo(
        _angularDistance(second.lookLongitudeDegrees, preferredLongitude),
      );
    });
    return values.first;
  }

  static List<double> _candidateLongitudes({
    required double preferredLongitude,
    required double planetLongitude,
    required double nakshatraCenterLongitude,
    required double signCenterLongitude,
  }) {
    final candidates = <double>{
      _normalizeLongitude(preferredLongitude),
      _normalizeLongitude(planetLongitude),
      _normalizeLongitude(nakshatraCenterLongitude),
      _normalizeLongitude(signCenterLongitude),
      _normalizeLongitude(
        (2 * planetLongitude +
                2 * _normalizeNear(nakshatraCenterLongitude, planetLongitude) +
                _normalizeNear(signCenterLongitude, planetLongitude)) /
            5,
      ),
    };
    final stepCount = (_searchHalfSpanDegrees / _searchStepDegrees).round();
    for (var step = -stepCount; step <= stepCount; step++) {
      candidates.add(
        _normalizeLongitude(preferredLongitude + step * _searchStepDegrees),
      );
    }
    return candidates.toList(growable: false);
  }

  static _CameraProjection _cameraContext({
    required double lookLongitudeDegrees,
    required double planetLongitudeDegrees,
    required double eyeHeight,
    required double horizontalFieldOfViewDegrees,
    required double verticalFieldOfViewDegrees,
    required Rect safeRect,
  }) {
    final eye = _pointAtLongitude(
      longitudeDegrees: planetLongitudeDegrees,
      horizontalRadius: eyeRadius,
      height: eyeHeight,
    );
    final targetHorizontalDistance = _horizontalDistance(
      eye,
      _pointAtLongitude(
        longitudeDegrees: lookLongitudeDegrees,
        horizontalRadius: focusRadius,
        height: eyeHeight,
      ),
    );
    final target = _pointAtLongitude(
      longitudeDegrees: lookLongitudeDegrees,
      horizontalRadius: focusRadius,
      height:
          eyeHeight +
          math.tan(_radians(cameraPitchDegrees)) * targetHorizontalDistance,
    );
    final forward = target - eye;
    forward.normalize();
    final right = forward.cross(Vector3(0, 1, 0))..normalize();
    final up = right.cross(forward)..normalize();
    return _CameraProjection(
      eye: eye,
      forward: forward,
      right: right,
      up: up,
      tangentHalfHorizontalFov: math.tan(
        _radians(horizontalFieldOfViewDegrees) / 2,
      ),
      tangentHalfVerticalFov: math.tan(
        _radians(verticalFieldOfViewDegrees) / 2,
      ),
      safeRect: safeRect,
      lookLongitudeDegrees: lookLongitudeDegrees,
    );
  }

  static List<(double, double)> _normalizedPatternPoints(
    List<(double, double)> source,
  ) {
    final minX = source.map((point) => point.$1).reduce(math.min);
    final maxX = source.map((point) => point.$1).reduce(math.max);
    final minY = source.map((point) => point.$2).reduce(math.min);
    final maxY = source.map((point) => point.$2).reduce(math.max);
    final longestSide = math.max(maxX - minX, maxY - minY);
    if (longestSide <= 0) {
      return List.filled(source.length, (0.0, 0.0));
    }
    final centerX = (minX + maxX) / 2;
    final centerY = (minY + maxY) / 2;
    return [
      for (final point in source)
        (
          (point.$1 - centerX) / longestSide,
          (point.$2 - centerY) / longestSide,
        ),
    ];
  }

  static List<Vector3> _patternVisibilityPoints({
    required List<(double, double)> normalizedPoints,
    required double patternLongitudeDegrees,
    required Vector3 center,
  }) {
    final angle = _radians(patternLongitudeDegrees);
    final tangent = Vector3(math.cos(angle), 0, math.sin(angle));
    return [
      for (final point in normalizedPoints)
        center + tangent * point.$1 + Vector3(0, point.$2, 0),
    ];
  }

  static ({int visibleNodeCount, double visibleSegmentFraction})
  _patternVisibility({
    required _CameraProjection context,
    required List<Vector3> points,
    required List<(int, int)> edges,
    required double patternScale,
    required Vector3 planetCenter,
    required double planetRadius,
    required Vector3 patternCenter,
  }) {
    var visibleNodeCount = 0;
    for (final point in points) {
      final position = patternCenter + (point - patternCenter) * patternScale;
      final markerRadius =
          Astara3dNakshatraGeometry.planetContextCoreStarRadius * patternScale;
      if (context.markerFitsInside(position, markerRadius) &&
          !context.rayHitsSphere(
            position,
            planetCenter,
            planetRadius + markerRadius,
          )) {
        visibleNodeCount++;
      }
    }

    var totalLineLength = 0.0;
    var visibleLineLength = 0.0;
    for (final edge in edges) {
      final start =
          patternCenter + (points[edge.$1] - patternCenter) * patternScale;
      final end =
          patternCenter + (points[edge.$2] - patternCenter) * patternScale;
      final segment = end - start;
      final segmentLength = segment.length;
      if (segmentLength <= 0) continue;
      totalLineLength += segmentLength;
      final sampleLength = segmentLength / _lineSamplesPerEdge;
      for (var sample = 0; sample < _lineSamplesPerEdge; sample++) {
        final progress = (sample + 0.5) / _lineSamplesPerEdge;
        final position = start + segment * progress;
        final markerRadius = _lineHalfWidth * patternScale;
        if (context.markerFitsInside(position, markerRadius) &&
            !context.rayHitsSphere(
              position,
              planetCenter,
              planetRadius + markerRadius,
            )) {
          visibleLineLength += sampleLength;
        }
      }
    }
    return (
      visibleNodeCount: visibleNodeCount,
      visibleSegmentFraction: totalLineLength == 0
          ? 1
          : (visibleLineLength / totalLineLength).clamp(0.0, 1.0),
    );
  }

  static List<Vector3> _signSignatureCorners(double signCenterLongitude) {
    final center = _pointAtLongitude(
      longitudeDegrees: signCenterLongitude,
      horizontalRadius: _signSignatureRadius,
      height:
          _signSignatureRadius *
          math.tan(_radians(_signSignatureElevationDegrees)),
    );
    final angle = _radians(signCenterLongitude);
    final tangent = Vector3(math.cos(angle), 0, math.sin(angle));
    return [
      for (final x in [-_signSignatureHalfSize, _signSignatureHalfSize])
        for (final y in [-_signSignatureHalfSize, _signSignatureHalfSize])
          center + tangent * x + Vector3(0, y, 0),
    ];
  }

  static Vector3 _patternCenter(double longitudeDegrees) => _pointAtLongitude(
    longitudeDegrees: longitudeDegrees,
    horizontalRadius: patternCenterRadius,
    height: patternCenterRadius * math.tan(_radians(patternElevationDegrees)),
  );

  static Vector3 _pointAtLongitude({
    required double longitudeDegrees,
    required double horizontalRadius,
    required double height,
  }) {
    final angle = _radians(longitudeDegrees);
    return Vector3(
      math.sin(angle) * horizontalRadius,
      height,
      -math.cos(angle) * horizontalRadius,
    );
  }

  static double _horizontalDistance(Vector3 first, Vector3 second) => math.sqrt(
    math.pow(first.x - second.x, 2) + math.pow(first.z - second.z, 2),
  );

  static void _validateInput({
    required double planetLongitudeDegrees,
    required double planetOrbitRadius,
    required double planetHeight,
    required double planetVisualRadius,
    required double horizontalFieldOfViewDegrees,
    required double verticalFieldOfViewDegrees,
    required Rect safeRect,
  }) {
    if (!planetLongitudeDegrees.isFinite) {
      throw ArgumentError.value(
        planetLongitudeDegrees,
        'planetLongitudeDegrees',
      );
    }
    if (!planetOrbitRadius.isFinite || planetOrbitRadius <= eyeRadius) {
      throw ArgumentError.value(planetOrbitRadius, 'planetOrbitRadius');
    }
    if (!planetHeight.isFinite) {
      throw ArgumentError.value(planetHeight, 'planetHeight');
    }
    if (!planetVisualRadius.isFinite || planetVisualRadius <= 0) {
      throw ArgumentError.value(planetVisualRadius, 'planetVisualRadius');
    }
    _validateFov(horizontalFieldOfViewDegrees, 'horizontalFieldOfViewDegrees');
    _validateFov(verticalFieldOfViewDegrees, 'verticalFieldOfViewDegrees');
    if (!safeRect.left.isFinite ||
        !safeRect.top.isFinite ||
        !safeRect.right.isFinite ||
        !safeRect.bottom.isFinite ||
        safeRect.left < 0 ||
        safeRect.top < 0 ||
        safeRect.right > 1 ||
        safeRect.bottom > 1 ||
        safeRect.width <= 0 ||
        safeRect.height <= 0) {
      throw ArgumentError.value(safeRect, 'safeRectNormalized');
    }
  }

  static void _validateFov(double value, String name) {
    if (!value.isFinite || value <= 0 || value >= 180) {
      throw ArgumentError.value(value, name);
    }
  }

  static double _normalizeNear(double longitude, double anchor) {
    var difference = _normalizeLongitude(longitude) - anchor;
    if (difference > 180) difference -= 360;
    if (difference < -180) difference += 360;
    return anchor + difference;
  }

  static double _normalizeLongitude(double longitude) =>
      (longitude % 360 + 360) % 360;

  static double _angularDistance(double first, double second) {
    final difference =
        (_normalizeLongitude(first) - _normalizeLongitude(second)).abs() % 360;
    return math.min(difference, 360 - difference);
  }

  static double _radians(double degrees) => degrees * math.pi / 180;
}

final class _CameraProjection {
  const _CameraProjection({
    required this.eye,
    required this.forward,
    required this.right,
    required this.up,
    required this.tangentHalfHorizontalFov,
    required this.tangentHalfVerticalFov,
    required this.safeRect,
    required this.lookLongitudeDegrees,
  });

  final Vector3 eye;
  final Vector3 forward;
  final Vector3 right;
  final Vector3 up;
  final double tangentHalfHorizontalFov;
  final double tangentHalfVerticalFov;
  final Rect safeRect;
  final double lookLongitudeDegrees;

  ({double x, double y, double depth})? _project(Vector3 point) {
    final offset = point - eye;
    final depth = offset.dot(forward);
    if (!depth.isFinite || depth <= 0) return null;
    final screenX =
        0.5 + offset.dot(right) / (2 * depth * tangentHalfHorizontalFov);
    final screenY = 0.5 - offset.dot(up) / (2 * depth * tangentHalfVerticalFov);
    if (!screenX.isFinite || !screenY.isFinite) return null;
    return (x: screenX, y: screenY, depth: depth);
  }

  bool projectInside(Vector3 point) {
    final projection = _project(point);
    return projection != null &&
        safeRect.contains(Offset(projection.x, projection.y));
  }

  bool markerFitsInside(Vector3 point, double worldRadius) {
    final projection = _project(point);
    if (projection == null) return false;
    final halfWidth =
        worldRadius / (2 * projection.depth * tangentHalfHorizontalFov);
    final halfHeight =
        worldRadius / (2 * projection.depth * tangentHalfVerticalFov);
    return projection.x - halfWidth >= safeRect.left &&
        projection.x + halfWidth <= safeRect.right &&
        projection.y - halfHeight >= safeRect.top &&
        projection.y + halfHeight <= safeRect.bottom;
  }

  bool pointsFitInside(List<Vector3> points) => points.every(projectInside);

  bool rayHitsSphere(Vector3 point, Vector3 center, double radius) {
    if ((center - eye).length <= radius) return true;
    final ray = point - eye;
    final rayLengthSquared = ray.length2;
    if (rayLengthSquared == 0) return false;
    final sphereOffset = center - eye;
    final projection = sphereOffset.dot(ray) / rayLengthSquared;
    if (projection <= 0 || projection >= 1) return false;
    final closestPoint = eye + ray * projection;
    return (closestPoint - center).length2 <= radius * radius;
  }

  bool sphereFitsInside(Vector3 center, double radius) {
    final offset = center - eye;
    final depth = offset.dot(forward);
    final distance = offset.length;
    if (!depth.isFinite || depth <= 0 || distance <= radius) return false;

    final angularRadius = math.asin(radius / distance);
    final horizontalAngle = math.atan2(offset.dot(right), depth);
    final verticalAngle = math.atan2(
      offset.dot(up),
      math.sqrt(depth * depth + math.pow(offset.dot(right), 2)),
    );
    final horizontalLow = horizontalAngle - angularRadius;
    final horizontalHigh = horizontalAngle + angularRadius;
    final verticalLow = verticalAngle - angularRadius;
    final verticalHigh = verticalAngle + angularRadius;
    if (horizontalLow <= -math.pi / 2 ||
        horizontalHigh >= math.pi / 2 ||
        verticalLow <= -math.pi / 2 ||
        verticalHigh >= math.pi / 2) {
      return false;
    }

    final left = 0.5 + math.tan(horizontalLow) / (2 * tangentHalfHorizontalFov);
    final screenRight =
        0.5 + math.tan(horizontalHigh) / (2 * tangentHalfHorizontalFov);
    final top = 0.5 - math.tan(verticalHigh) / (2 * tangentHalfVerticalFov);
    final bottom = 0.5 - math.tan(verticalLow) / (2 * tangentHalfVerticalFov);
    return left >= safeRect.left &&
        screenRight <= safeRect.right &&
        top >= safeRect.top &&
        bottom <= safeRect.bottom;
  }
}

final class _FramingCandidate {
  const _FramingCandidate({
    required this.lookLongitudeDegrees,
    required this.patternScale,
    required this.visibleNodeCount,
    required this.visibleSegmentFraction,
    required this.totalNodeCount,
    required this.planetVisible,
    required this.signSignatureVisible,
  });

  final double lookLongitudeDegrees;
  final double patternScale;
  final int visibleNodeCount;
  final double visibleSegmentFraction;
  final int totalNodeCount;
  final bool planetVisible;
  final bool signSignatureVisible;

  double get visibleFraction => visibleNodeCount / totalNodeCount;

  bool get meetsVisibilityTarget =>
      planetVisible && visibleFraction >= 0.7 && visibleSegmentFraction >= 0.7;
}
