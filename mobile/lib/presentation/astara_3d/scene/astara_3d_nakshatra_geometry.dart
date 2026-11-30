import 'dart:math' as math;

import 'package:astara/presentation/astara_3d/scene/astara_3d_nakshatra_constellations.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_demo_layout.dart';
import 'package:thermion_dart/thermion_dart.dart';

/// Builds the 27 nakshatra divisions and their selection meshes.
abstract final class Astara3dNakshatraGeometry {
  static const focusPointGlowTextureAsset =
      'assets/astara_3d/nakshatra-point-glow.png';
  static const focusVignetteTextureAsset =
      'assets/astara_3d/nakshatra-focus-vignette.png';
  static const cameraFacingFocusVignetteMargin = 0.25;
  // These are native Filament world units. The touch ring fits between planet
  // positions (radius 3.25) and the zodiac wheel (inner radius 4.08).
  static const _dialHeight = 0.055;
  // Widen the touch stripe for phone input while stopping before the zodiac
  // wheel, whose inner edge is at radius 4.08.
  static const _pickInnerRadius = 3.84;
  static const _pickOuterRadius = 4.04;
  static const _pickArcSegments = 12;
  // Lift the invisible hit surface above the dial for oblique camera rays.
  static const _pickHeight = 0.058;
  static const _highlightOuterRadius = 4.06;
  static const _highlightHeight = _dialHeight - 0.002;
  // Illustrative diagrams sit outside the 5.2-unit zodiac wedge and inside the
  // 5.77-unit gyro ring. They do not encode measured stellar positions.
  static const _patternCenterRadius = 5.48;
  static const _patternHalfRadialSpan = 0.20;
  static const _patternHalfTangentialSpan = 0.46;
  static const constellationPickInnerRadius = 5.27;
  static const constellationPickOuterRadius = 5.72;
  static const constellationPickPlaneHeight = _patternHeight + 0.001;
  static const _signFocusRangeMarkerInnerRadius = 5.22;
  static const _signFocusRangeMarkerOuterRadius = 5.27;
  static const _signFocusRangeMarkerHeight = _patternHeight + 0.01;
  static const _signFocusPatternScale = 1.2;
  static const _signFocusLinkPulseSegments = 18;
  static const _signFocusLinkPulseCyclesPerSecond = 0.28;
  static const _signFocusLinkPulseSigma = 0.075;
  static const signFocusMiniDiagramSpacing = 1.7;
  static const signFocusLeaderAttachY = 0.7;
  static const signFocusMiniDiagramPickSlop = 0.12;
  static const signFocusLeaderCoreWidth = 0.008;
  static const _signFocusLeaderDepth = 0.02;
  // The selected diagram expands beyond its zodiac sector when brought into
  // focus, like the camera-facing Nakshatra close-up in the film reference.
  static const _focusedPatternScale = 3.0;
  static const _focusedPatternHeight = 0.105;
  // Keep the diagrams just above the zodiac dial while preserving their sector.
  static const overviewPatternHeight = 0.075;
  static const _patternHeight = overviewPatternHeight;
  static const _patternStarRadius = 0.024;
  static const _patternLineWidth = 0.006;
  static const _signFocusStarRadius = 0.046;
  static const _signFocusLineWidth = 0.018;
  static const _signFocusLineHaloWidth = 0.04;
  static const _signFocusNodeGlowRadius = 0.074;
  static const _focusedOverlayLineSegments = 12;
  static const _focusedOverlayCoreLineWidth = 0.012;
  static const _focusedOverlayHaloOuterWidth = 0.04;
  static const _focusedOverlayHaloInnerWidth = 0.021;
  static const _focusedOverlayPointGlowRadius = 0.045;
  static const cameraFacingFocusCoreStarRadius = 0.03;
  static const _focusedOverlayStarRadius = cameraFacingFocusCoreStarRadius;
  static const planetContextCoreStarRadius = 0.045;
  static const _focusedOverlayVignetteMargin = cameraFacingFocusVignetteMargin;
  static const _focusedPatternNodeGlowRadius = 0.027;
  static const _patternHaloLineWidth = 0.012;
  static const _patternNodeGlowRadius = 0.035;
  static const _patternNodeGlowSegments = 16;
  static const _patternNodeGlowRingRadii = [0.28, 0.64, 1.0];
  static const _patternNodeGlowRingAlphas = [0.14, 0.06, 0.0];
  static const _patternNodeGlowCoreAlpha = 0.18;
  static const _patternLineCurveSegments = 6;
  // These dimensions are Filament world units, not responsive Flutter sizes.
  static const _patternPulseHaloWidth = 0.015;
  static const _patternPulseHaloSegments = _patternLineCurveSegments;
  static const _patternPulseHaloLaneFalloff = [0.0, 1.0, 0.0];

  /// Resolves an index against the canonical Ashwini-to-Revati order.
  static Astara3dNakshatraPattern patternForIndex(int index) {
    RangeError.checkValueInInterval(
      index,
      0,
      Astara3dNakshatraConstellations.patterns.length - 1,
      'index',
    );
    return Astara3dNakshatraConstellations.patterns[index];
  }

  /// Returns the canonical name for a zero-based nakshatra index.
  static String nameForIndex(int index) => patternForIndex(index).name;

  /// A source-pattern star's position in the natal chart's Filament space.
  static (double, double, double) overviewStarPosition(
    int index,
    int pointIndex,
  ) {
    final pattern = patternForIndex(index);
    final source = pattern.spatialPoints[pointIndex];
    // The supplied glTF uses +X for zero longitude; the chart uses -Z.
    // Fit radial depth and height independently so the source remains 3D and
    // stays inside the existing ring without changing its angular direction.
    final angle = math.atan2(-source.$3, source.$1);
    final sourceRadius = math.sqrt(
      source.$1 * source.$1 + source.$3 * source.$3,
    );
    final radius =
        Astara3dDemoLayout.nakshatraRadius + (sourceRadius - 10) * 0.30;
    return (
      math.sin(angle) * radius,
      0.02 + source.$2 * 0.24,
      -math.cos(angle) * radius,
    );
  }

  static (double, double, double) _overviewPosition(
    int index,
    (double, double) point,
    double height,
  ) {
    final fraction = ((point.$1 + 0.9) / 1.8).clamp(0.0, 1.0);
    final angle =
        (index + fraction) *
        Astara3dNakshatraConstellations.spanDegrees *
        math.pi /
        180;
    final radius = (7.55 + point.$2 * 0.42) * Astara3dDemoLayout.scale;
    return (math.sin(angle) * radius, height, -math.cos(angle) * radius);
  }

  /// Returns an edge's real chart-space endpoints and any unlit bend.
  static List<(double, double, double)> overviewEdgePath(
    int index,
    int edgeIndex,
  ) {
    final pattern = patternForIndex(index);
    final edge = pattern.edges[edgeIndex];
    final start = overviewStarPosition(index, edge.$1);
    final end = overviewStarPosition(index, edge.$2);
    final bend = pattern.edgeBends[edgeIndex];
    return [
      start,
      if (bend != null) _overviewPosition(index, bend, (start.$2 + end.$2) / 2),
      end,
    ];
  }

  /// Returns the focus point at the center of one nakshatra diagram.
  ///
  /// The pick mesh and sector highlight keep their independent dial positions.
  static (double, double, double) selectionPositionForIndex(int index) {
    final pattern = patternForIndex(index);
    final points = _focusedPatternPoints(pattern);
    var x = 0.0;
    var y = 0.0;
    var z = 0.0;
    for (final point in points) {
      x += point.$1;
      y += point.$2;
      z += point.$3;
    }
    return (x / points.length, y / points.length, z / points.length);
  }

  /// Builds a transparent-ready annular hit mesh for exactly 13°20′.
  ///
  /// Pair the returned geometry with the scene's transparent pick material and
  /// register it using a stable ID such as `nakshatra-$index`. This fine stripe
  /// follows the dial ticks; it is not a full phone-sized touch affordance.
  static Geometry createPickTarget(int index) {
    final pattern = patternForIndex(index);
    return _createAnnularSector(
      pattern.index,
      innerRadius: _pickInnerRadius,
      outerRadius: _pickOuterRadius,
      height: _pickHeight,
    );
  }

  /// Builds a translucent-ready selected-sector fill.
  static Geometry createHighlight(int index) {
    final pattern = patternForIndex(index);
    return _createAnnularSector(
      pattern.index,
      innerRadius: _pickInnerRadius,
      outerRadius: _highlightOuterRadius,
      height: _highlightHeight,
    );
  }

  /// Builds short radial boundary and pada marks without a rectangular grid.
  static Geometry createDial() {
    final vertices = <double>[];
    final indices = <int>[];
    const height = Astara3dDemoLayout.nakshatraHeight;
    const scale = Astara3dDemoLayout.scale;
    const outer = Astara3dDemoLayout.nakshatraOuterRadius;

    for (var nakshatra = 0; nakshatra < 27; nakshatra++) {
      final startDegrees =
          nakshatra * Astara3dNakshatraConstellations.spanDegrees;
      _addRadial(
        vertices,
        indices,
        startDegrees,
        outer - 0.30 * scale,
        outer,
        0.012 * scale,
        height: height,
      );

      for (var pada = 1; pada < 4; pada++) {
        _addRadial(
          vertices,
          indices,
          startDegrees + pada * Astara3dNakshatraConstellations.padaSpanDegrees,
          outer - 0.14 * scale,
          outer,
          0.006 * scale,
          height: height,
        );
      }
    }

    return _geometry(vertices, indices);
  }

  /// Builds the subdued, combined star diagrams for all 27 nakshatra sectors.
  static Geometry createConstellations({Set<int> natalIndices = const {}}) {
    final vertices = <double>[];
    final indices = <int>[];
    final colors = <double>[];
    for (final pattern in Astara3dNakshatraConstellations.patterns) {
      final firstVertex = vertices.length ~/ 3;
      final points = List.generate(
        pattern.points.length,
        (pointIndex) => overviewStarPosition(pattern.index, pointIndex),
      );
      for (var edgeIndex = 0; edgeIndex < pattern.edges.length; edgeIndex++) {
        final path = overviewEdgePath(pattern.index, edgeIndex);
        for (var segment = 0; segment < path.length - 1; segment++) {
          _addLineRibbon(
            vertices,
            indices,
            path[segment],
            path[segment + 1],
            _patternLineWidth,
          );
        }
      }
      for (var pointIndex = 0; pointIndex < points.length; pointIndex++) {
        if (pattern.hiddenPointIndices.contains(pointIndex)) continue;
        _addSparkleStar(
          vertices,
          indices,
          points[pointIndex],
          pattern.index,
          _patternStarRadius * (pattern.edges.isEmpty ? 1.25 : 1),
        );
      }
      final tint = _constellationTint(natalIndices.contains(pattern.index));
      for (var vertex = firstVertex; vertex < vertices.length ~/ 3; vertex++) {
        colors.addAll([tint.$1, tint.$2, tint.$3, 1]);
      }
    }
    return Geometry(
      Float32List.fromList(vertices),
      indices,
      colors: Float32List.fromList(colors),
    );
  }

  static (double, double, double) _constellationTint(bool hasNatal) =>
      hasNatal ? (1.0, 0.87, 0.64) : (0.72, 0.80, 0.95);

  /// Returns each illustrative Nakshatra pattern whose sidereal span overlaps
  /// the sign's half-open 30-degree interval. A boundary pattern can be shared.
  static List<int> nakshatraIndicesForSign(int signIndex) {
    RangeError.checkValueInInterval(signIndex, 0, 11, 'signIndex');
    const signSpanThirdDegrees = 90;
    const nakshatraSpanThirdDegrees = 40;
    final signStart = signIndex * signSpanThirdDegrees;
    final signEnd = (signIndex + 1) * signSpanThirdDegrees;
    return List<int>.unmodifiable([
      for (var index = 0; index < 27; index++)
        if (index * nakshatraSpanThirdDegrees < signEnd &&
            (index + 1) * nakshatraSpanThirdDegrees > signStart)
          index,
    ]);
  }

  /// Returns the camera-facing center X for one sign's Nakshatra mini-diagram.
  static double signFocusMiniDiagramCenterX(int signIndex, int patternIndex) {
    final indices = nakshatraIndicesForSign(signIndex);
    final position = indices.indexOf(patternIndex);
    if (position < 0) {
      throw ArgumentError.value(patternIndex, 'patternIndex');
    }
    return (position - (indices.length - 1) / 2) * signFocusMiniDiagramSpacing;
  }

  /// Returns the focused sign billboard's half extents in local camera space.
  static (double, double) signFocusBillboardHalfExtents(int signIndex) {
    final indices = nakshatraIndicesForSign(signIndex);
    return (
      (indices.length - 1) * signFocusMiniDiagramSpacing / 2 +
          _signFocusPatternScale / 2 +
          _signFocusNodeGlowRadius,
      math.max(
        _signFocusPatternScale / 2 + _signFocusNodeGlowRadius,
        signFocusLeaderAttachY + signFocusLeaderCoreWidth * 1.5,
      ),
    );
  }

  /// Returns one pattern's local hit bounds, including the phone touch margin.
  static (double, double) signFocusMiniDiagramHitHalfExtents(int index) {
    final extents = cameraFacingFocusHalfExtents(index);
    return (
      math.max(
        0.6,
        extents.$1 * _signFocusPatternScale + signFocusMiniDiagramPickSlop,
      ),
      math.max(
        0.36,
        extents.$2 * _signFocusPatternScale + signFocusMiniDiagramPickSlop,
      ),
    );
  }

  /// Returns each overlapping Nakshatra's exact overlap midpoint on the ring.
  /// The artwork is illustrative; only the midpoint's sidereal angle is data.
  static List<
    ({int index, double longitudeDegrees, (double, double, double) position})
  >
  signFocusLeaderAnchors(int signIndex) {
    RangeError.checkValueInInterval(signIndex, 0, 11, 'signIndex');
    final signStart = signIndex * 30.0;
    final signEnd = signStart + 30.0;
    const radius =
        (_signFocusRangeMarkerInnerRadius + _signFocusRangeMarkerOuterRadius) /
        2;
    return List.unmodifiable([
      for (final index in nakshatraIndicesForSign(signIndex))
        (() {
          final nakshatraStart =
              index * Astara3dNakshatraConstellations.spanDegrees;
          final overlapStart = math.max(signStart, nakshatraStart);
          final overlapEnd = math.min(
            signEnd,
            nakshatraStart + Astara3dNakshatraConstellations.spanDegrees,
          );
          final longitudeDegrees = (overlapStart + overlapEnd) / 2;
          final angle = longitudeDegrees * math.pi / 180;
          return (
            index: index,
            longitudeDegrees: longitudeDegrees,
            position: (
              math.sin(angle) * radius,
              _signFocusRangeMarkerHeight,
              -math.cos(angle) * radius,
            ),
          );
        })(),
    ]);
  }

  /// Builds brighter nodes and fine links for patterns overlapping one sign.
  /// These diagrams are illustrative, not measured stellar positions.
  static Geometry createSignFocusConstellations(int signIndex) {
    final vertices = <double>[];
    final indices = <int>[];
    final signStart = signIndex * 30.0;
    final signEnd = signStart + 30.0;
    final overlapBoundaries = <double>{};
    for (final index in nakshatraIndicesForSign(signIndex)) {
      final nakshatraStart =
          index * Astara3dNakshatraConstellations.spanDegrees;
      final nakshatraEnd =
          nakshatraStart + Astara3dNakshatraConstellations.spanDegrees;
      final overlapStart = math.max(signStart, nakshatraStart);
      final overlapEnd = math.min(signEnd, nakshatraEnd);
      _addSignFocusRangeArc(vertices, indices, overlapStart, overlapEnd);
      overlapBoundaries
        ..add(overlapStart)
        ..add(overlapEnd);
    }
    for (final boundary in overlapBoundaries) {
      _addSignFocusRangeBoundary(vertices, indices, boundary);
    }
    return _geometry(vertices, indices);
  }

  /// Builds bright, separated mini-diagrams in a camera-facing local XY plane.
  static Geometry createSignFocusCameraFacingConstellations(int signIndex) {
    final vertices = <double>[];
    final indices = <int>[];
    final colors = <double>[];
    for (final index in nakshatraIndicesForSign(signIndex)) {
      final pattern = patternForIndex(index);
      final centerX = signFocusMiniDiagramCenterX(signIndex, index);
      final points = _cameraFacingPatternLayout(pattern).points
          .map(
            (point) => (
              point.$1 * _signFocusPatternScale + centerX,
              point.$2 * _signFocusPatternScale,
            ),
          )
          .toList(growable: false);
      for (var edgeIndex = 0; edgeIndex < pattern.edges.length; edgeIndex++) {
        final edge = pattern.edges[edgeIndex];
        final addedVertices = _addCameraFacingSegmentedRibbon(
          vertices,
          indices,
          points[edge.$1],
          points[edge.$2],
          _signFocusLineWidth,
          0.028,
          segments: _signFocusLinkPulseSegments,
        );
        _appendAlphaColor(colors, addedVertices, 0.58, 0.84);
      }
      for (var pointIndex = 0; pointIndex < points.length; pointIndex++) {
        if (pattern.hiddenPointIndices.contains(pointIndex)) continue;
        _addCameraFacingStar(
          vertices,
          indices,
          points[pointIndex],
          _signFocusStarRadius,
          0.055,
        );
        _appendAlphaColor(colors, 9, 1, 1);
      }
    }
    return Geometry(
      Float32List.fromList(vertices),
      indices,
      colors: Float32List.fromList(colors),
    );
  }

  /// Writes phased, narrow light pulses along the sign's existing link mesh.
  /// Every edge keeps the same fixed segment and vertex count for buffer reuse.
  static void writeSignFocusConstellationCoreColors(
    int signIndex,
    double elapsedSeconds,
    Float32List colors,
  ) {
    var offset = 0;
    for (final index in nakshatraIndicesForSign(signIndex)) {
      final pattern = patternForIndex(index);
      for (var edgeIndex = 0; edgeIndex < pattern.edges.length; edgeIndex++) {
        final edge = pattern.edges[edgeIndex];
        final start = pattern.points[edge.$1];
        final end = pattern.points[edge.$2];
        if (start == end) continue;

        final phase = _phaseFor(pattern.index, edgeIndex);
        final speed =
            _signFocusLinkPulseCyclesPerSecond +
            _starBrightness(pattern.index, edgeIndex) * 0.12;
        final head = (elapsedSeconds * speed + phase) % 1;
        for (
          var segment = 0;
          segment < _signFocusLinkPulseSegments;
          segment++
        ) {
          final progress = (segment + 0.5) / _signFocusLinkPulseSegments;
          final distance = (progress - head) / _signFocusLinkPulseSigma;
          final endpointFade = math.sin(progress * math.pi);
          final pulse = math.exp(-distance * distance) * endpointFade;
          final intensity = 0.58 + pulse * 0.42;
          final alpha = 0.84 + pulse * 0.16;
          for (var vertex = 0; vertex < 4; vertex++) {
            colors[offset++] = intensity;
            colors[offset++] = intensity;
            colors[offset++] = intensity;
            colors[offset++] = alpha;
          }
        }
      }
      for (var point = 0; point < pattern.points.length; point++) {
        if (pattern.hiddenPointIndices.contains(point)) continue;
        for (var vertex = 0; vertex < 9; vertex++) {
          colors[offset++] = 1;
          colors[offset++] = 1;
          colors[offset++] = 1;
          colors[offset++] = 1;
        }
      }
    }
  }

  /// Writes independently phased glints into the selected sign's glow mesh.
  static void writeSignFocusConstellationNodeGlowColors(
    int signIndex,
    double elapsedSeconds,
    Float32List colors,
  ) {
    var offset = 0;
    for (final index in nakshatraIndicesForSign(signIndex)) {
      final pattern = patternForIndex(index);
      for (var point = 0; point < pattern.points.length; point++) {
        if (pattern.hiddenPointIndices.contains(point)) continue;
        final phase =
            _phaseFor(pattern.index, point + pattern.edges.length) *
            math.pi *
            2;
        final speed = 1.4 + _starBrightness(pattern.index, point) * 0.55;
        final wave = (math.sin(elapsedSeconds * speed + phase) + 1) / 2;
        offset = _writeRadialGlowColors(
          colors,
          offset,
          0.58 + wave * 0.42,
          opacityScale: 1.35,
        );
      }
    }
  }

  /// Builds two fine camera-facing leader ribbons per exact overlap midpoint.
  /// Anchor positions are local to the billboard; null omits an off-screen link.
  static Geometry createSignFocusCameraFacingLeaders(
    int signIndex,
    List<(double, double)?> anchorPoints, {
    required bool attachAtTop,
    required double width,
  }) {
    final indicesForSign = nakshatraIndicesForSign(signIndex);
    if (anchorPoints.length != indicesForSign.length) {
      throw ArgumentError.value(anchorPoints.length, 'anchorPoints');
    }
    final vertices = <double>[];
    final indices = <int>[];
    final targetY = attachAtTop
        ? -signFocusLeaderAttachY
        : signFocusLeaderAttachY;
    for (var item = 0; item < indicesForSign.length; item++) {
      final source = anchorPoints[item];
      final patternIndex = indicesForSign[item];
      final target = (
        signFocusMiniDiagramCenterX(signIndex, patternIndex),
        targetY,
      );
      _appendCameraFacingRibbonFixed(
        vertices,
        indices,
        source ?? target,
        target,
        width,
        _signFocusLeaderDepth,
      );
    }
    return Geometry(Float32List.fromList(vertices), indices);
  }

  /// Builds soft connection halos for the Nakshatras overlapping one sign.
  static Geometry createSignFocusConstellationHalos(int signIndex) {
    final vertices = <double>[];
    final indices = <int>[];
    for (final index in nakshatraIndicesForSign(signIndex)) {
      final pattern = patternForIndex(index);
      final centerX = signFocusMiniDiagramCenterX(signIndex, pattern.index);
      final points = _cameraFacingPatternLayout(pattern).points
          .map(
            (point) => (
              point.$1 * _signFocusPatternScale + centerX,
              point.$2 * _signFocusPatternScale,
            ),
          )
          .toList(growable: false);
      for (final edge in pattern.edges) {
        _addCameraFacingRibbon(
          vertices,
          indices,
          points[edge.$1],
          points[edge.$2],
          _signFocusLineHaloWidth,
          0.012,
        );
      }
    }
    return _geometry(vertices, indices);
  }

  /// Builds larger radial glows behind each focused sign's star nodes.
  static Geometry createSignFocusConstellationNodeGlows(int signIndex) {
    final vertices = <double>[];
    final indices = <int>[];
    final colors = <double>[];
    for (final index in nakshatraIndicesForSign(signIndex)) {
      final pattern = patternForIndex(index);
      final centerX = signFocusMiniDiagramCenterX(signIndex, pattern.index);
      final points = _cameraFacingPatternLayout(pattern).points;
      for (var pointIndex = 0; pointIndex < points.length; pointIndex++) {
        if (pattern.hiddenPointIndices.contains(pointIndex)) continue;
        final point = points[pointIndex];
        _addCameraFacingRadialGlow(
          vertices,
          indices,
          colors,
          (
            point.$1 * _signFocusPatternScale + centerX,
            point.$2 * _signFocusPatternScale,
            0.038,
          ),
          _signFocusNodeGlowRadius,
          opacityScale: 1.35,
        );
      }
    }
    return Geometry(
      Float32List.fromList(vertices),
      indices,
      colors: Float32List.fromList(colors),
    );
  }

  static void _appendCameraFacingRibbonFixed(
    List<double> vertices,
    List<int> indices,
    (double, double) start,
    (double, double) end,
    double width,
    double depth,
  ) {
    final dx = end.$1 - start.$1;
    final dy = end.$2 - start.$2;
    final length = math.sqrt(dx * dx + dy * dy);
    final perpendicularX = length < 0.000001
        ? width / 2
        : -dy / length * width / 2;
    final perpendicularY = length < 0.000001 ? 0.0 : dx / length * width / 2;
    final first = vertices.length ~/ 3;
    vertices.addAll([
      start.$1 + perpendicularX,
      start.$2 + perpendicularY,
      depth,
      end.$1 + perpendicularX,
      end.$2 + perpendicularY,
      depth,
      end.$1 - perpendicularX,
      end.$2 - perpendicularY,
      depth,
      start.$1 - perpendicularX,
      start.$2 - perpendicularY,
      depth,
    ]);
    indices.addAll([first, first + 1, first + 2, first, first + 2, first + 3]);
  }

  static void _addCameraFacingRadialGlow(
    List<double> vertices,
    List<int> indices,
    List<double> colors,
    (double, double, double) center,
    double radius, {
    double opacityScale = 1,
  }) {
    final first = vertices.length ~/ 3;
    vertices.addAll([center.$1, center.$2, center.$3]);
    final coreAlpha = (_patternNodeGlowCoreAlpha * opacityScale).clamp(
      0.0,
      1.0,
    );
    colors.addAll(List.filled(4, coreAlpha));
    final ringStarts = <int>[];
    for (var ring = 0; ring < _patternNodeGlowRingRadii.length; ring++) {
      ringStarts.add(vertices.length ~/ 3);
      for (var segment = 0; segment < _patternNodeGlowSegments; segment++) {
        final angle = segment * math.pi * 2 / _patternNodeGlowSegments;
        final ringRadius = radius * _patternNodeGlowRingRadii[ring];
        vertices.addAll([
          center.$1 + math.cos(angle) * ringRadius,
          center.$2 + math.sin(angle) * ringRadius,
          center.$3,
        ]);
        final alpha = (_patternNodeGlowRingAlphas[ring] * opacityScale).clamp(
          0.0,
          1.0,
        );
        colors.addAll([alpha, alpha, alpha, alpha]);
      }
    }
    for (var segment = 0; segment < _patternNodeGlowSegments; segment++) {
      final next = (segment + 1) % _patternNodeGlowSegments;
      indices.addAll([
        first,
        ringStarts.first + segment,
        ringStarts.first + next,
      ]);
      for (var ring = 1; ring < ringStarts.length; ring++) {
        final innerStart = ringStarts[ring - 1];
        final outerStart = ringStarts[ring];
        indices.addAll([
          innerStart + segment,
          outerStart + segment,
          outerStart + next,
          innerStart + segment,
          outerStart + next,
          innerStart + next,
        ]);
      }
    }
  }

  /// Builds one faint halo ribbon for the connections in all 27 diagrams.
  ///
  /// Node glows use a separate vertex-color mesh so these line ribbons retain
  /// their own low-alpha material and connecting geometry.
  static Geometry createConstellationHalos({Set<int> natalIndices = const {}}) {
    final vertices = <double>[];
    final indices = <int>[];
    final colors = <double>[];
    for (final pattern in Astara3dNakshatraConstellations.patterns) {
      final firstVertex = vertices.length ~/ 3;
      for (var edgeIndex = 0; edgeIndex < pattern.edges.length; edgeIndex++) {
        final path = overviewEdgePath(pattern.index, edgeIndex);
        for (var segment = 0; segment < path.length - 1; segment++) {
          _addLineRibbon(
            vertices,
            indices,
            path[segment],
            path[segment + 1],
            _patternHaloLineWidth,
          );
        }
      }
      final tint = natalIndices.contains(pattern.index)
          ? (1.0, 0.82, 0.53)
          : (0.4, 0.58, 0.92);
      for (var vertex = firstVertex; vertex < vertices.length ~/ 3; vertex++) {
        colors.addAll([tint.$1, tint.$2, tint.$3, 1]);
      }
    }
    return Geometry(
      Float32List.fromList(vertices),
      indices,
      colors: Float32List.fromList(colors),
    );
  }

  /// Builds one feathered, animated line halo for all 27 Nakshatra diagrams.
  ///
  /// Each edge uses six curved segments and a three-lane feather profile. The
  /// shared mesh has no per-edge drawables; upload
  /// [constellationPulseHaloColors] to vertex-color buffer 3 every animation
  /// tick. All positions and widths are native Filament world units.
  static Geometry createConstellationPulseHalos({
    Set<int> natalIndices = const {},
  }) {
    final vertices = <double>[];
    final indices = <int>[];

    for (final pattern in Astara3dNakshatraConstellations.patterns) {
      for (var edgeIndex = 0; edgeIndex < pattern.edges.length; edgeIndex++) {
        final path = _patternPulseEdgePath(
          overviewEdgePath(pattern.index, edgeIndex),
        );
        final firstVertex = vertices.length ~/ 3;
        for (var sample = 0; sample < path.length; sample++) {
          final previous = path[sample == 0 ? 0 : sample - 1];
          final next = path[sample == path.length - 1 ? sample : sample + 1];
          final tangentX = next.$1 - previous.$1;
          final tangentZ = next.$3 - previous.$3;
          final tangentLength = math.sqrt(
            tangentX * tangentX + tangentZ * tangentZ,
          );
          final perpendicularX = tangentLength == 0
              ? 0.0
              : -tangentZ / tangentLength;
          final perpendicularZ = tangentLength == 0
              ? 1.0
              : tangentX / tangentLength;

          for (
            var lane = 0;
            lane < _patternPulseHaloLaneFalloff.length;
            lane++
          ) {
            final offset = (lane - 1) * _patternPulseHaloWidth / 2;
            vertices.addAll([
              path[sample].$1 + perpendicularX * offset,
              path[sample].$2,
              path[sample].$3 + perpendicularZ * offset,
            ]);
          }
        }

        for (var segment = 0; segment < _patternPulseHaloSegments; segment++) {
          for (
            var lane = 0;
            lane < _patternPulseHaloLaneFalloff.length - 1;
            lane++
          ) {
            final current =
                firstVertex +
                segment * _patternPulseHaloLaneFalloff.length +
                lane;
            final next = current + _patternPulseHaloLaneFalloff.length;
            indices.addAll([
              current + 1,
              next + 1,
              next,
              current + 1,
              next,
              current,
            ]);
          }
        }
      }
    }

    return Geometry(
      Float32List.fromList(vertices),
      indices,
      colors: constellationPulseHaloColors(0, natalIndices: natalIndices),
    );
  }

  /// Returns softly tinted RGBA values for [createConstellationPulseHalos].
  ///
  /// The narrow alpha peak travels back and forth independently on each
  /// connection. RGB stays fixed so alpha blending controls its brightness
  /// without whitening the chart or multiplying the pulse energy twice.
  static Float32List constellationPulseHaloColors(
    double elapsedSeconds, {
    Set<int> natalIndices = const {},
  }) {
    var edgeCount = 0;
    for (final pattern in Astara3dNakshatraConstellations.patterns) {
      edgeCount += pattern.edges.length;
    }
    final laneCount = _patternPulseHaloLaneFalloff.length;
    final colors = Float32List(
      edgeCount * (_patternPulseHaloSegments + 1) * laneCount * 4,
    );
    writeConstellationPulseHaloColors(
      colors,
      elapsedSeconds,
      natalIndices: natalIndices,
    );
    return colors;
  }

  /// Writes the existing pulse waveform into a caller-owned RGBA buffer.
  static void writeConstellationPulseHaloColors(
    Float32List colors,
    double elapsedSeconds, {
    Set<int> natalIndices = const {},
  }) {
    var offset = 0;

    for (final pattern in Astara3dNakshatraConstellations.patterns) {
      for (var edge = 0; edge < pattern.edges.length; edge++) {
        final phase = _phaseFor(pattern.index, edge);
        final speed = 0.38 + _starBrightness(pattern.index, edge) * 0.1;
        final cycle = (elapsedSeconds * speed + phase * 2) % 2;
        final head = cycle <= 1 ? cycle : 2 - cycle;
        final shimmer =
            0.94 + 0.06 * math.sin(elapsedSeconds * 1.4 + phase * 40);

        for (var sample = 0; sample <= _patternPulseHaloSegments; sample++) {
          final progress = sample / _patternPulseHaloSegments;
          final distance = (progress - head) / 0.17;
          final pulse = math.exp(-distance * distance);
          final alpha = (0.028 + pulse * 0.232) * shimmer;
          for (final falloff in _patternPulseHaloLaneFalloff) {
            final tint = natalIndices.contains(pattern.index)
                ? (1.0, 0.84, 0.58)
                : (0.52, 0.76, 1.0);
            colors[offset++] = tint.$1;
            colors[offset++] = tint.$2;
            colors[offset++] = tint.$3;
            colors[offset++] = alpha * falloff;
          }
        }
      }
    }
  }

  /// Builds one shared radial-glow mesh for every Nakshatra node.
  ///
  /// The footprint and height are native Filament world units. Vertex alpha
  /// fades across the small disc so no per-node spheres or drawables are needed.
  static Geometry createConstellationNodeGlows({
    Set<int> natalIndices = const {},
  }) {
    final vertices = <double>[];
    final indices = <int>[];
    final colors = <double>[];
    for (final pattern in Astara3dNakshatraConstellations.patterns) {
      for (
        var pointIndex = 0;
        pointIndex < pattern.points.length;
        pointIndex++
      ) {
        if (pattern.hiddenPointIndices.contains(pointIndex)) continue;
        final position = overviewStarPosition(pattern.index, pointIndex);
        _addRadialGlow(vertices, indices, colors, (
          position.$1,
          position.$2 - 0.001,
          position.$3,
        ), _patternNodeGlowRadius);
      }
    }
    final geometry = Geometry(
      Float32List.fromList(vertices),
      indices,
      colors: Float32List.fromList(colors),
    );
    writeConstellationNodeGlowColors(
      geometry.colors,
      0,
      natalIndices: natalIndices,
    );
    return geometry;
  }

  /// Writes phased RGB twinkles for every node in the shared overview mesh.
  ///
  /// Vertex alpha stays fixed for the radial falloff; pulse energy is carried
  /// by RGB so the visible blend does not depend on animating alpha.
  /// [colors] is the caller-owned COLOR stream from that geometry.
  static void writeConstellationNodeGlowColors(
    Float32List colors,
    double elapsedSeconds, {
    Set<int> natalIndices = const {},
  }) {
    var offset = 0;
    for (final pattern in Astara3dNakshatraConstellations.patterns) {
      for (
        var pointIndex = 0;
        pointIndex < pattern.points.length;
        pointIndex++
      ) {
        if (pattern.hiddenPointIndices.contains(pointIndex)) continue;
        final firstColor = offset;
        final phase =
            _phaseFor(pattern.index, pointIndex + pattern.edges.length) *
            math.pi *
            2;
        final speed = 1.55 + _starBrightness(pattern.index, pointIndex) * 0.42;
        final wave = (math.sin(elapsedSeconds * speed + phase) + 1) / 2;
        final intensity = 0.58 + wave * 0.42;
        offset = _writeRadialGlowColors(colors, offset, intensity);
        final tint = natalIndices.contains(pattern.index)
            ? (1.0, 0.85, 0.61)
            : (0.42, 0.58, 0.92);
        for (var color = firstColor; color < offset; color += 4) {
          colors[color] *= tint.$1;
          colors[color + 1] *= tint.$2;
          colors[color + 2] *= tint.$3;
        }
      }
    }
  }

  /// Builds the bright, compact links and star cores in a local XY plane.
  static Geometry createCameraFacingFocusCore(
    int index, {
    double starRadius = _focusedOverlayStarRadius,
    double revealOpacity = 1,
  }) {
    final pattern = patternForIndex(index);
    final points = _cameraFacingPatternLayout(pattern).points;
    final vertices = <double>[];
    final indices = <int>[];
    final colors = <double>[];

    for (final edge in pattern.edges) {
      final firstVertex = vertices.length ~/ 3;
      _addCameraFacingRibbon(
        vertices,
        indices,
        points[edge.$1],
        points[edge.$2],
        _focusedOverlayCoreLineWidth,
        0.028,
      );
      _appendAlphaColor(
        colors,
        vertices.length ~/ 3 - firstVertex,
        1,
        revealOpacity,
      );
    }
    for (var pointIndex = 0; pointIndex < points.length; pointIndex++) {
      if (pattern.hiddenPointIndices.contains(pointIndex)) continue;
      final point = points[pointIndex];
      final firstVertex = vertices.length ~/ 3;
      _addCameraFacingStar(vertices, indices, point, starRadius, 0.055);
      _appendAlphaColor(
        colors,
        vertices.length ~/ 3 - firstVertex,
        1,
        revealOpacity,
      );
    }

    return Geometry(
      Float32List.fromList(vertices),
      indices,
      colors: Float32List.fromList(colors),
    );
  }

  /// Builds a camera-facing textured shadow behind the focused star map.
  static Geometry createCameraFacingFocusVignette(int index) {
    final layout = _cameraFacingPatternLayout(patternForIndex(index));
    final halfWidth = layout.halfWidth + _focusedOverlayVignetteMargin;
    final halfHeight = layout.halfHeight + _focusedOverlayVignetteMargin;
    return Geometry(
      Float32List.fromList([
        -halfWidth,
        -halfHeight,
        -0.035,
        halfWidth,
        -halfHeight,
        -0.035,
        halfWidth,
        halfHeight,
        -0.035,
        -halfWidth,
        halfHeight,
        -0.035,
      ]),
      [0, 1, 2, 0, 2, 3],
      uvs: Float32List.fromList([0, 0, 1, 0, 1, 1, 0, 1]),
    );
  }

  /// Builds the thin, animated line halo beneath the selected core links.
  static Geometry createCameraFacingFocusHalo(int index) {
    final pattern = patternForIndex(index);
    final points = _cameraFacingPatternLayout(pattern).points;
    final vertices = <double>[];
    final indices = <int>[];
    for (final edge in pattern.edges) {
      final start = points[edge.$1];
      final end = points[edge.$2];
      for (var segment = 0; segment < _focusedOverlayLineSegments; segment++) {
        final from = segment / _focusedOverlayLineSegments;
        final to = (segment + 1) / _focusedOverlayLineSegments;
        final segmentStart = (
          start.$1 + (end.$1 - start.$1) * from,
          start.$2 + (end.$2 - start.$2) * from,
        );
        final segmentEnd = (
          start.$1 + (end.$1 - start.$1) * to,
          start.$2 + (end.$2 - start.$2) * to,
        );
        _addCameraFacingRibbon(
          vertices,
          indices,
          segmentStart,
          segmentEnd,
          _focusedOverlayHaloOuterWidth,
          0.012,
        );
        _addCameraFacingRibbon(
          vertices,
          indices,
          segmentStart,
          segmentEnd,
          _focusedOverlayHaloInnerWidth,
          0.014,
        );
      }
    }

    return Geometry(
      Float32List.fromList(vertices),
      indices,
      colors: constellationCameraFacingFocusHaloColors(index, 0),
    );
  }

  /// Builds one small alpha-textured glow quad for each selected star point.
  static Geometry createCameraFacingFocusPointGlows(int index) {
    final pattern = patternForIndex(index);
    final points = _cameraFacingPatternLayout(pattern).points;
    final vertices = <double>[];
    final indices = <int>[];
    final uvs = <double>[];
    const radius = _focusedOverlayPointGlowRadius;

    for (var pointIndex = 0; pointIndex < points.length; pointIndex++) {
      if (pattern.hiddenPointIndices.contains(pointIndex)) continue;
      final point = points[pointIndex];
      final first = vertices.length ~/ 3;
      vertices.addAll([
        point.$1 - radius,
        point.$2 - radius,
        0.038,
        point.$1 + radius,
        point.$2 - radius,
        0.038,
        point.$1 + radius,
        point.$2 + radius,
        0.038,
        point.$1 - radius,
        point.$2 + radius,
        0.038,
      ]);
      uvs.addAll([0, 0, 1, 0, 1, 1, 0, 1]);
      indices.addAll([
        first,
        first + 1,
        first + 2,
        first,
        first + 2,
        first + 3,
      ]);
    }

    return Geometry(
      Float32List.fromList(vertices),
      indices,
      colors: cameraFacingPointGlowColors(index, 0),
      uvs: Float32List.fromList(uvs),
    );
  }

  /// Returns the focus pattern's half-size in normalized camera-facing space.
  static (double, double) cameraFacingFocusHalfExtents(int index) {
    final layout = _cameraFacingPatternLayout(patternForIndex(index));
    return (layout.halfWidth, layout.halfHeight);
  }

  /// Returns animated vertex tint values for the selected line halo.
  static Float32List constellationCameraFacingFocusHaloColors(
    int index,
    double elapsedSeconds, {
    double revealOpacity = 1,
  }) {
    final pattern = patternForIndex(index);
    final colors = <double>[];

    for (var edge = 0; edge < pattern.edges.length; edge++) {
      final phase = _phaseFor(pattern.index, edge);
      final cycle = (elapsedSeconds * 0.55 + phase) % 2;
      final head = cycle <= 1 ? cycle : 2 - cycle;
      final shimmer =
          0.68 + 0.32 * math.sin(elapsedSeconds * 1.3 + phase * 6.28);
      for (var segment = 0; segment < _focusedOverlayLineSegments; segment++) {
        final progress = (segment + 0.5) / _focusedOverlayLineSegments;
        final distance = (progress - head) / 0.14;
        final pulse = math.exp(-distance * distance);
        final intensity = (0.1 + pulse * 0.9) * shimmer;
        _appendAlphaColor(colors, 4, intensity * 0.38, 0.3 * revealOpacity);
        _appendAlphaColor(colors, 4, intensity, 0.82 * revealOpacity);
      }
    }
    return Float32List.fromList(colors);
  }

  /// Writes one reveal opacity to each combined line and star core vertex.
  static void writeCameraFacingFocusCoreOpacity(
    Float32List colors,
    double opacity,
  ) {
    for (var offset = 3; offset < colors.length; offset += 4) {
      colors[offset] = opacity;
    }
  }

  /// Returns phased twinkle values for the selected alpha-textured points.
  static Float32List cameraFacingPointGlowColors(
    int index,
    double elapsedSeconds, {
    bool planetContext = false,
    double revealOpacity = 1,
  }) {
    final pattern = patternForIndex(index);
    final colors = <double>[];
    for (var point = 0; point < pattern.points.length; point++) {
      if (pattern.hiddenPointIndices.contains(point)) continue;
      final phase = _phaseFor(pattern.index, point + pattern.edges.length);
      final base = _starBrightness(pattern.index, point);
      final oscillation = math.sin(elapsedSeconds * 2.1 + phase * 40);
      final twinkle = planetContext
          ? 0.72 + 0.28 * oscillation
          : 0.64 + 0.36 * oscillation;
      final baseIntensity = planetContext
          ? 0.72 + base * 0.28
          : 0.54 + base * 0.4;
      final intensity = (baseIntensity * twinkle).clamp(0.0, 1.0);
      _appendRgbColor(colors, 4, intensity, revealOpacity);
    }
    return Float32List.fromList(colors);
  }

  /// Returns the bounding radius of the expanded diagram around its focus.
  static double constellationHighlightRadiusForIndex(int index) {
    final pattern = patternForIndex(index);
    final focus = selectionPositionForIndex(index);
    var radius = 0.0;
    for (final scaled in _focusedPatternPoints(pattern)) {
      final dx = scaled.$1 - focus.$1;
      final dz = scaled.$3 - focus.$3;
      radius = math.max(radius, math.sqrt(dx * dx + dz * dz));
    }
    return radius + _focusedPatternNodeGlowRadius;
  }

  static ({List<(double, double)> points, double halfWidth, double halfHeight})
  _cameraFacingPatternLayout(Astara3dNakshatraPattern pattern) {
    final minX = pattern.points.map((point) => point.$1).reduce(math.min);
    final maxX = pattern.points.map((point) => point.$1).reduce(math.max);
    final minY = pattern.points.map((point) => point.$2).reduce(math.min);
    final maxY = pattern.points.map((point) => point.$2).reduce(math.max);
    final width = maxX - minX;
    final height = maxY - minY;
    // Some catalogued Nakshatras have a single star and no connecting line.
    final longestSide = math.max(math.max(width, height), 0.000001);
    final centerX = (minX + maxX) / 2;
    final centerY = (minY + maxY) / 2;
    return (
      points: pattern.points
          .map(
            (point) => (
              (point.$1 - centerX) / longestSide,
              (point.$2 - centerY) / longestSide,
            ),
          )
          .toList(growable: false),
      halfWidth: width / longestSide / 2,
      halfHeight: height / longestSide / 2,
    );
  }

  static void _addCameraFacingRibbon(
    List<double> vertices,
    List<int> indices,
    (double, double) start,
    (double, double) end,
    double width,
    double depth,
  ) {
    final dx = end.$1 - start.$1;
    final dy = end.$2 - start.$2;
    final length = math.sqrt(dx * dx + dy * dy);
    if (length == 0) return;
    final perpendicularX = -dy / length * width / 2;
    final perpendicularY = dx / length * width / 2;
    final first = vertices.length ~/ 3;
    vertices.addAll([
      start.$1 + perpendicularX,
      start.$2 + perpendicularY,
      depth,
      end.$1 + perpendicularX,
      end.$2 + perpendicularY,
      depth,
      end.$1 - perpendicularX,
      end.$2 - perpendicularY,
      depth,
      start.$1 - perpendicularX,
      start.$2 - perpendicularY,
      depth,
    ]);
    indices.addAll([first, first + 1, first + 2, first, first + 2, first + 3]);
  }

  static int _addCameraFacingSegmentedRibbon(
    List<double> vertices,
    List<int> indices,
    (double, double) start,
    (double, double) end,
    double width,
    double depth, {
    required int segments,
  }) {
    final dx = end.$1 - start.$1;
    final dy = end.$2 - start.$2;
    if (dx == 0 && dy == 0) return 0;
    final firstVertex = vertices.length ~/ 3;
    for (var segment = 0; segment < segments; segment++) {
      final from = segment / segments;
      final to = (segment + 1) / segments;
      _addCameraFacingRibbon(
        vertices,
        indices,
        (start.$1 + dx * from, start.$2 + dy * from),
        (start.$1 + dx * to, start.$2 + dy * to),
        width,
        depth,
      );
    }
    return vertices.length ~/ 3 - firstVertex;
  }

  static void _addCameraFacingStar(
    List<double> vertices,
    List<int> indices,
    (double, double) center,
    double radius,
    double depth,
  ) {
    final first = vertices.length ~/ 3;
    vertices.addAll([center.$1, center.$2, depth]);
    for (var vertex = 0; vertex < 8; vertex++) {
      final angle = vertex * math.pi / 4;
      final vertexRadius = vertex.isEven ? radius : radius * 0.22;
      vertices.addAll([
        center.$1 + math.cos(angle) * vertexRadius,
        center.$2 + math.sin(angle) * vertexRadius,
        depth,
      ]);
    }
    for (var vertex = 0; vertex < 8; vertex++) {
      final current = first + 1 + vertex;
      final next = first + 1 + (vertex + 1) % 8;
      indices.addAll([first, current, next]);
    }
  }

  static void _appendAlphaColor(
    List<double> colors,
    int vertexCount,
    double intensity,
    double alpha,
  ) {
    for (var vertex = 0; vertex < vertexCount; vertex++) {
      colors.addAll([intensity, intensity, intensity, alpha]);
    }
  }

  static List<(double, double, double)> _focusedPatternPoints(
    Astara3dNakshatraPattern pattern,
  ) => pattern.points
      .map(
        (point) => _focusedPatternPoint(
          pattern.index,
          point.$1 * _focusedPatternScale,
          point.$2 * _focusedPatternScale,
        ),
      )
      .toList(growable: false);

  static (double, double, double) _focusedPatternPoint(
    int index,
    double diagramX,
    double diagramY,
  ) {
    final point = _patternPoint(index, diagramX, diagramY);
    return (point.$1, _focusedPatternHeight, point.$3);
  }

  static void _appendRgbColor(
    List<double> colors,
    int vertexCount,
    double intensity,
    double alpha,
  ) {
    for (var vertex = 0; vertex < vertexCount; vertex++) {
      colors.addAll([intensity, intensity, intensity, alpha]);
    }
  }

  static double _phaseFor(int patternIndex, int itemIndex) {
    final value = patternIndex * 0.61803398875 + itemIndex * 0.75487766625;
    return value - value.floorToDouble();
  }

  static double _starBrightness(int patternIndex, int pointIndex) {
    final seed = (patternIndex * 31 + pointIndex * 17 + 13) % 101;
    return 0.2 + seed / 125;
  }

  static (double, double, double) _patternPoint(
    int index,
    double diagramX,
    double diagramY, {
    double centerRadius = _patternCenterRadius,
    double halfRadialSpan = _patternHalfRadialSpan,
    double height = _patternHeight,
  }) {
    final angle =
        (index + 0.5) *
        Astara3dNakshatraConstellations.spanDegrees *
        math.pi /
        180;
    final tangent = diagramX * _patternHalfTangentialSpan;
    final radius = centerRadius + diagramY * halfRadialSpan;
    return (
      math.sin(angle) * radius + math.cos(angle) * tangent,
      height,
      -math.cos(angle) * radius + math.sin(angle) * tangent,
    );
  }

  static void _addSignFocusRangeArc(
    List<double> vertices,
    List<int> indices,
    double startDegrees,
    double endDegrees,
  ) {
    final span = endDegrees - startDegrees;
    if (span <= 0) return;
    final segments = math.max(1, (span * 2).ceil());
    for (var segment = 0; segment < segments; segment++) {
      final startAngle =
          (startDegrees + span * segment / segments) * math.pi / 180;
      final endAngle =
          (startDegrees + span * (segment + 1) / segments) * math.pi / 180;
      _addQuad(
        vertices,
        indices,
        _point(
          startAngle,
          _signFocusRangeMarkerInnerRadius,
          _signFocusRangeMarkerHeight,
        ),
        _point(
          endAngle,
          _signFocusRangeMarkerInnerRadius,
          _signFocusRangeMarkerHeight,
        ),
        _point(
          endAngle,
          _signFocusRangeMarkerOuterRadius,
          _signFocusRangeMarkerHeight,
        ),
        _point(
          startAngle,
          _signFocusRangeMarkerOuterRadius,
          _signFocusRangeMarkerHeight,
        ),
      );
    }
  }

  static void _addSignFocusRangeBoundary(
    List<double> vertices,
    List<int> indices,
    double longitude,
  ) {
    final angle = longitude * math.pi / 180;
    final inner = _point(
      angle,
      _signFocusRangeMarkerInnerRadius - 0.018,
      _signFocusRangeMarkerHeight,
    );
    final outer = _point(
      angle,
      _signFocusRangeMarkerOuterRadius + 0.018,
      _signFocusRangeMarkerHeight,
    );
    const width = 0.009;
    final tangentX = math.cos(angle) * width / 2;
    final tangentZ = math.sin(angle) * width / 2;
    _addQuad(
      vertices,
      indices,
      (inner.$1 - tangentX, inner.$2, inner.$3 - tangentZ),
      (inner.$1 + tangentX, inner.$2, inner.$3 + tangentZ),
      (outer.$1 + tangentX, outer.$2, outer.$3 + tangentZ),
      (outer.$1 - tangentX, outer.$2, outer.$3 - tangentZ),
    );
  }

  static void _addLineRibbon(
    List<double> vertices,
    List<int> indices,
    (double, double, double) start,
    (double, double, double) end,
    double width,
  ) {
    final dx = end.$1 - start.$1;
    final dz = end.$3 - start.$3;
    final length = math.sqrt(dx * dx + dz * dz);
    if (length == 0) return;
    final perpendicularX = -dz / length * width / 2;
    final perpendicularZ = dx / length * width / 2;
    _addQuad(
      vertices,
      indices,
      (start.$1 + perpendicularX, start.$2, start.$3 + perpendicularZ),
      (end.$1 + perpendicularX, end.$2, end.$3 + perpendicularZ),
      (end.$1 - perpendicularX, end.$2, end.$3 - perpendicularZ),
      (start.$1 - perpendicularX, start.$2, start.$3 - perpendicularZ),
    );
  }

  static List<(double, double, double)> _patternPulseEdgePath(
    List<(double, double, double)> points,
  ) {
    return List<(double, double, double)>.generate(
      _patternPulseHaloSegments + 1,
      (sample) {
        final progress =
            sample / _patternPulseHaloSegments * (points.length - 1);
        final segment = progress.floor().clamp(0, points.length - 2);
        final t = progress - segment;
        final start = points[segment];
        final end = points[segment + 1];
        return (
          start.$1 + (end.$1 - start.$1) * t,
          // Keep the animated halo just above its matching line.
          start.$2 + (end.$2 - start.$2) * t + 0.001,
          start.$3 + (end.$3 - start.$3) * t,
        );
      },
      growable: false,
    );
  }

  static void _addRadialGlow(
    List<double> vertices,
    List<int> indices,
    List<double> colors,
    (double, double, double) center,
    double radius, {
    double opacityScale = 1,
  }) {
    final first = vertices.length ~/ 3;
    vertices.addAll([center.$1, center.$2, center.$3]);
    final coreAlpha = (_patternNodeGlowCoreAlpha * opacityScale)
        .clamp(0.0, 1.0)
        .toDouble();
    colors.addAll(List.filled(4, coreAlpha));
    final ringStarts = <int>[];

    for (var ring = 0; ring < _patternNodeGlowRingRadii.length; ring++) {
      ringStarts.add(vertices.length ~/ 3);
      for (var segment = 0; segment < _patternNodeGlowSegments; segment++) {
        final angle = segment * math.pi * 2 / _patternNodeGlowSegments;
        final ringRadius = radius * _patternNodeGlowRingRadii[ring];
        vertices.addAll([
          center.$1 + math.cos(angle) * ringRadius,
          center.$2,
          center.$3 + math.sin(angle) * ringRadius,
        ]);
        final alpha = (_patternNodeGlowRingAlphas[ring] * opacityScale)
            .clamp(0.0, 1.0)
            .toDouble();
        colors.addAll([alpha, alpha, alpha, alpha]);
      }
    }

    for (var segment = 0; segment < _patternNodeGlowSegments; segment++) {
      final next = (segment + 1) % _patternNodeGlowSegments;
      indices.addAll([
        first,
        ringStarts.first + segment,
        ringStarts.first + next,
      ]);
      for (var ring = 1; ring < ringStarts.length; ring++) {
        final innerStart = ringStarts[ring - 1];
        final outerStart = ringStarts[ring];
        indices.addAll([
          innerStart + segment,
          outerStart + segment,
          outerStart + next,
          innerStart + segment,
          outerStart + next,
          innerStart + next,
        ]);
      }
    }
  }

  static int _writeRadialGlowColors(
    Float32List colors,
    int offset,
    double intensity, {
    double opacityScale = 1,
  }) {
    final coreAlpha = (_patternNodeGlowCoreAlpha * opacityScale).clamp(
      0.0,
      1.0,
    );
    // Keep the RGB falloff soft while retaining enough energy for the small
    // nodes to remain visible at overview scale.
    final coreIntensity = coreAlpha * intensity * 3.5;
    colors[offset++] = coreIntensity;
    colors[offset++] = coreIntensity;
    colors[offset++] = coreIntensity;
    colors[offset++] = coreAlpha;
    for (final alpha in _patternNodeGlowRingAlphas) {
      final ringAlpha = (alpha * opacityScale).clamp(0.0, 1.0);
      final ringIntensity = ringAlpha * intensity * 3.5;
      for (var vertex = 0; vertex < _patternNodeGlowSegments; vertex++) {
        colors[offset++] = ringIntensity;
        colors[offset++] = ringIntensity;
        colors[offset++] = ringIntensity;
        colors[offset++] = ringAlpha;
      }
    }
    return offset;
  }

  /// Adds chart-plane and perpendicular tangent/vertical star glints.
  ///
  /// The pair remains visible in radial camera orbits without per-frame
  /// billboarding. A view along the local tangent still sees both planes edge-on.
  static void _addSparkleStar(
    List<double> vertices,
    List<int> indices,
    (double, double, double) center,
    int index,
    double radius,
  ) {
    final angle =
        (index + 0.5) *
        Astara3dNakshatraConstellations.spanDegrees *
        math.pi /
        180;
    final tangent = (math.cos(angle), 0.0, math.sin(angle));
    final radial = (math.sin(angle), 0.0, -math.cos(angle));
    const up = (0.0, 1.0, 0.0);
    _addSparkleStarInPlane(vertices, indices, center, tangent, radial, radius);
    _addSparkleStarInPlane(vertices, indices, center, tangent, up, radius);
  }

  static void _addSparkleStarInPlane(
    List<double> vertices,
    List<int> indices,
    (double, double, double) center,
    (double, double, double) axisX,
    (double, double, double) axisY,
    double radius,
  ) {
    final first = vertices.length ~/ 3;
    vertices.addAll([center.$1, center.$2, center.$3]);
    for (var vertex = 0; vertex < 8; vertex++) {
      final localAngle = vertex * math.pi / 4;
      final vertexRadius = vertex.isEven ? radius : radius * 0.24;
      final offsetX = math.cos(localAngle) * vertexRadius;
      final offsetY = math.sin(localAngle) * vertexRadius;
      vertices.addAll([
        center.$1 + axisX.$1 * offsetX + axisY.$1 * offsetY,
        center.$2 + axisX.$2 * offsetX + axisY.$2 * offsetY,
        center.$3 + axisX.$3 * offsetX + axisY.$3 * offsetY,
      ]);
    }
    for (var vertex = 0; vertex < 8; vertex++) {
      final current = first + 1 + vertex;
      final next = first + 1 + (vertex + 1) % 8;
      indices.addAll([first, current, next]);
    }
  }

  static Geometry _geometry(List<double> vertices, List<int> indices) =>
      Geometry(Float32List.fromList(vertices), indices);

  static Geometry _createAnnularSector(
    int index, {
    required double innerRadius,
    required double outerRadius,
    required double height,
  }) {
    final vertices = <double>[];
    final indices = <int>[];
    final startDegrees = index * Astara3dNakshatraConstellations.spanDegrees;
    final endDegrees =
        startDegrees + Astara3dNakshatraConstellations.spanDegrees;

    for (var segment = 0; segment < _pickArcSegments; segment++) {
      final startAngle =
          (startDegrees +
              (endDegrees - startDegrees) * segment / _pickArcSegments) *
          math.pi /
          180;
      final endAngle =
          (startDegrees +
              (endDegrees - startDegrees) * (segment + 1) / _pickArcSegments) *
          math.pi /
          180;
      _addQuad(
        vertices,
        indices,
        _point(startAngle, innerRadius, height),
        _point(startAngle, outerRadius, height),
        _point(endAngle, outerRadius, height),
        _point(endAngle, innerRadius, height),
      );
    }

    return _geometry(vertices, indices);
  }

  static (double, double, double) _point(
    double angle,
    double radius,
    double height,
  ) => (math.sin(angle) * radius, height, -math.cos(angle) * radius);

  static void _addQuad(
    List<double> vertices,
    List<int> indices,
    (double, double, double) a,
    (double, double, double) b,
    (double, double, double) c,
    (double, double, double) d,
  ) {
    final first = vertices.length ~/ 3;
    vertices.addAll([
      a.$1,
      a.$2,
      a.$3,
      b.$1,
      b.$2,
      b.$3,
      c.$1,
      c.$2,
      c.$3,
      d.$1,
      d.$2,
      d.$3,
    ]);
    indices.addAll([first, first + 1, first + 2, first, first + 2, first + 3]);
  }

  static void _addRadial(
    List<double> vertices,
    List<int> indices,
    double longitude,
    double startRadius,
    double endRadius,
    double width, {
    double height = _dialHeight,
  }) {
    final angle = longitude * math.pi / 180;
    final tangentX = math.cos(angle) * width / 2;
    final tangentZ = math.sin(angle) * width / 2;
    final inner = _point(angle, startRadius, height);
    final outer = _point(angle, endRadius, height);
    _addQuad(
      vertices,
      indices,
      (inner.$1 - tangentX, height, inner.$3 - tangentZ),
      (inner.$1 + tangentX, height, inner.$3 + tangentZ),
      (outer.$1 + tangentX, height, outer.$3 + tangentZ),
      (outer.$1 - tangentX, height, outer.$3 - tangentZ),
    );
  }
}
