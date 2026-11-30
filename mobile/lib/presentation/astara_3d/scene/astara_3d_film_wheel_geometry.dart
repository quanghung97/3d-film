import 'dart:math' as math;

import 'package:thermion_dart/thermion_dart.dart';

/// Decorative wheel geometry used by cinematic Filament cues.
///
/// Geometry is expressed in chart-local world units, with Y up and the wheel
/// lying in the X/Z plane. Callers can give each orrery ring its own tilt and
/// spin transform; neither mesh changes chart facts or interaction targets.
abstract final class Astara3dFilmWheelGeometry {
  /// Source-scaled orrery radii for zodiac, house, and Nakshatra guide rings.
  static const orreryRadii = <double>[5.2, 3.744, 6.136];

  /// W2's sign, house, and Nakshatra node counts.
  static const orreryNodeCounts = <int>[12, 12, 27];

  /// W2 glow sprite sizes before scaling from the source chart units.
  static const orreryNodeSourceSpriteSizes = <double>[1.8, 1.8, 1.1];

  /// Source angular velocities in radians per second for the three guide rings.
  static const orreryAngularSpeeds = <double>[0, 0.08, -0.05];

  /// Radius of the W5 spiral, matching the outer chart radius.
  static const spiralRadius = 5.2;

  /// Source W2 ring sprites are authored against ban-giao's 48-unit wheel.
  static const _sourceWheelRadius = 48.0;
  static const _sourceToChartScale = spiralRadius / _sourceWheelRadius;

  /// Vertical lift of one full W5 turn, scaled from the source's 22 units.
  static const spiralHeight = 22 * _sourceToChartScale;

  static const _circleSegments = 360;
  static const _spiralSegments = 360;
  static const _ringWidth = 0.009;
  static const _ringAccentExtension = 0.07;
  static const _ringAccentHalfAngle = math.pi / 180;
  static const _ringAccentVariantPhase = math.pi * 37 / 180;
  static const _ringAccentDegrees = <double>[11, 105, 247];

  /// Default W5 core width, in Filament world units.
  static const spiralCoreWidth = 0.03;

  /// Wider W5 halo width for a separate, lower-opacity render layer.
  static const spiralHaloWidth = 0.08;

  /// Peak vertex alpha across the feathered W5 halo strip.
  static const spiralHaloPeakAlpha = 0.16;
  static const _nodePlaneHeight = 0.075;
  static const _nodeInnerRadiusRatio = 0.16;
  static const _nodeVerticesPerStar = 9;
  static const _nodePulsePeriodSeconds = 2.8;
  static const _nodePulseMinimum = 0.62;
  static const _nodePulseRange = 0.38;

  /// Builds one thin guide ring with three quiet asymmetrical edge ticks.
  ///
  /// Pair it with an unlit translucent material and a caller-owned transform
  /// for the source orrery's independent tilt and slow axial spin. Set a
  /// different [accentVariant] for each ring so their moving details do not
  /// line up. The variant offsets the ticks by 37 degrees per step.
  static Geometry createOrreryRing(double radius, {int accentVariant = 0}) {
    final vertices = <double>[];
    final indices = <int>[];
    final innerRadius = radius - _ringWidth / 2;
    final outerRadius = radius + _ringWidth / 2;

    for (var segment = 0; segment < _circleSegments; segment++) {
      final startAngle = segment * math.pi * 2 / _circleSegments;
      final endAngle = (segment + 1) * math.pi * 2 / _circleSegments;
      final start = vertices.length ~/ 3;
      _addPoint(vertices, startAngle, innerRadius, 0);
      _addPoint(vertices, endAngle, innerRadius, 0);
      _addPoint(
        vertices,
        endAngle,
        outerRadius + _ringAccentAt(endAngle, accentVariant),
        0,
      );
      _addPoint(
        vertices,
        startAngle,
        outerRadius + _ringAccentAt(startAngle, accentVariant),
        0,
      );
      indices.addAll([
        start,
        start + 1,
        start + 2,
        start,
        start + 2,
        start + 3,
      ]);
    }

    return Geometry(Float32List.fromList(vertices), indices);
  }

  /// Builds one ring's compact star nodes as a separately materialized mesh.
  ///
  /// The caller supplies the source ring count and radius, then gives this
  /// asset the same local tilt/spin transform as its ring. [sourceSpriteSize]
  /// is the W2 glow sprite size before scaling the 48-unit source wheel to 5.2.
  /// The tiny local Y offset lifts the stars above the ring ribbon.
  static Geometry createOrreryNodes({
    required int count,
    required double radius,
    required double sourceSpriteSize,
    int ringIndex = 0,
    double timeSeconds = 0,
    double reveal = 1,
  }) {
    final vertices = <double>[];
    final indices = <int>[];
    final starRadius = sourceSpriteSize * _sourceToChartScale / 2;

    for (var node = 0; node < count; node++) {
      final angle = node * math.pi * 2 / count;
      final centerX = math.sin(angle) * radius;
      final centerZ = -math.cos(angle) * radius;
      final centerIndex = vertices.length ~/ 3;
      vertices.addAll([centerX, _nodePlaneHeight, centerZ]);

      for (var vertex = 0; vertex < 8; vertex++) {
        final pointAngle = vertex * math.pi / 4;
        final pointRadius = vertex.isEven
            ? starRadius
            : starRadius * _nodeInnerRadiusRatio;
        vertices.addAll([
          centerX + math.cos(pointAngle) * pointRadius,
          _nodePlaneHeight,
          centerZ + math.sin(pointAngle) * pointRadius,
        ]);
      }

      for (var vertex = 0; vertex < 8; vertex++) {
        indices.addAll([
          centerIndex,
          centerIndex + 1 + (vertex + 1) % 8,
          centerIndex + 1 + vertex,
        ]);
      }
    }

    return Geometry(
      Float32List.fromList(vertices),
      indices,
      colors: createOrreryNodeColors(
        count: count,
        ringIndex: ringIndex,
        timeSeconds: timeSeconds,
        reveal: reveal,
      ),
    );
  }

  /// Returns the node star RGBA values for a combined geometry color buffer.
  ///
  /// Every star's pulse is deterministic from [timeSeconds], [ringIndex], and
  /// its sector index, so Film scrubbing changes the whole ring coherently.
  /// Each star color is repeated for its center and eight perimeter vertices.
  static Float32List createOrreryNodeColors({
    required int count,
    required int ringIndex,
    required double timeSeconds,
    required double reveal,
  }) {
    final colors = Float32List(count * _nodeVerticesPerStar * 4);
    final visible = reveal.clamp(0.0, 1.0);
    final ringPhase = ringIndex * math.pi * 0.61;
    final pulseProgress = timeSeconds * math.pi * 2 / _nodePulsePeriodSeconds;

    for (var node = 0; node < count; node++) {
      final nodePhase = node * math.pi * 2 / count;
      final pulse = (math.sin(pulseProgress + nodePhase + ringPhase) + 1) / 2;
      final brightness = _nodePulseMinimum + _nodePulseRange * pulse;
      final alpha = visible * brightness;
      final firstComponent = node * _nodeVerticesPerStar * 4;

      for (var vertex = 0; vertex < _nodeVerticesPerStar; vertex++) {
        final color = firstComponent + vertex * 4;
        colors[color] = brightness;
        colors[color + 1] = brightness;
        colors[color + 2] = brightness;
        colors[color + 3] = alpha;
      }
    }

    return colors;
  }

  /// Builds the gently ascending W5 spiral as a render-only ribbon.
  ///
  /// The caller reveals it by scaling local Y from zero to one. The generated
  /// curve begins at zodiac longitude zero and rises one full turn by
  /// [spiralHeight]; [width] controls its visible ribbon thickness. Chart
  /// planets and their pick positions stay in place.
  static Geometry createSpiral({double width = spiralCoreWidth}) {
    final vertices = <double>[];
    final indices = <int>[];
    final innerRadius = spiralRadius - width / 2;
    final outerRadius = spiralRadius + width / 2;

    for (var segment = 0; segment < _spiralSegments; segment++) {
      final startAngle = segment * math.pi * 2 / _spiralSegments;
      final endAngle = (segment + 1) * math.pi * 2 / _spiralSegments;
      final start = vertices.length ~/ 3;
      _addSpiralPoint(vertices, startAngle, outerRadius);
      _addSpiralPoint(vertices, startAngle, innerRadius);
      _addSpiralPoint(vertices, endAngle, innerRadius);
      _addSpiralPoint(vertices, endAngle, outerRadius);
      indices.addAll([
        start,
        start + 1,
        start + 2,
        start,
        start + 2,
        start + 3,
      ]);
    }

    return Geometry(Float32List.fromList(vertices), indices);
  }

  /// Builds the feathered W5 halo as a separate vertex-colored ribbon.
  ///
  /// Alpha fades linearly from zero at either edge to
  /// [spiralHaloPeakAlpha] at the center rail. Tint with a separate unlit,
  /// blended, vertex-color material that disables depth writes; keep the
  /// sharper spiral core in its own asset and material.
  static Geometry createSpiralHalo({double width = spiralHaloWidth}) {
    final vertices = <double>[];
    final indices = <int>[];
    final colors = <double>[];
    final innerRadius = spiralRadius - width / 2;
    final outerRadius = spiralRadius + width / 2;
    final railRadii = [outerRadius, spiralRadius, innerRadius];
    const railAlphas = [0.0, spiralHaloPeakAlpha, 0.0];

    void addVertex(double angle, double radius, double alpha) {
      _addSpiralPoint(vertices, angle, radius);
      colors.addAll([1, 1, 1, alpha]);
    }

    for (var segment = 0; segment < _spiralSegments; segment++) {
      final startAngle = segment * math.pi * 2 / _spiralSegments;
      final endAngle = (segment + 1) * math.pi * 2 / _spiralSegments;

      for (var band = 0; band < 2; band++) {
        final start = vertices.length ~/ 3;
        final outerBandRadius = railRadii[band];
        final innerBandRadius = railRadii[band + 1];
        final outerBandAlpha = railAlphas[band];
        final innerBandAlpha = railAlphas[band + 1];

        addVertex(startAngle, outerBandRadius, outerBandAlpha);
        addVertex(startAngle, innerBandRadius, innerBandAlpha);
        addVertex(endAngle, innerBandRadius, innerBandAlpha);
        addVertex(endAngle, outerBandRadius, outerBandAlpha);
        indices.addAll([
          start,
          start + 1,
          start + 2,
          start,
          start + 2,
          start + 3,
        ]);
      }
    }

    return Geometry(
      Float32List.fromList(vertices),
      indices,
      colors: Float32List.fromList(colors),
    );
  }

  static double _ringAccentAt(double angle, int variant) {
    final phase = variant * _ringAccentVariantPhase;
    for (final degrees in _ringAccentDegrees) {
      var distance = (angle - degrees * math.pi / 180 - phase) % (math.pi * 2);
      if (distance > math.pi) distance -= math.pi * 2;
      if (distance < -math.pi) distance += math.pi * 2;
      final normalizedDistance = distance.abs() / _ringAccentHalfAngle;
      if (normalizedDistance <= 1) {
        return _ringAccentExtension * (1 - normalizedDistance);
      }
    }
    return 0;
  }

  static void _addSpiralPoint(
    List<double> vertices,
    double angle,
    double radius,
  ) {
    final progress = angle / (math.pi * 2);
    _addPoint(vertices, angle, radius, spiralHeight * progress);
  }

  static void _addPoint(
    List<double> vertices,
    double angle,
    double radius,
    double height,
  ) {
    vertices.addAll([
      math.sin(angle) * radius,
      height,
      -math.cos(angle) * radius,
    ]);
  }
}
