import 'dart:math' as math;

import 'package:astara/presentation/astara_3d/scene/astara_3d_demo_layout.dart';
import 'package:thermion_dart/thermion_dart.dart';

/// Hand-authored zodiac figure paths ported from `core-vedic/demo_3d`.
/// The local XY strokes are illustrative artwork, not measured sky coordinates.
final class Astara3dZodiacSignature {
  const Astara3dZodiacSignature({
    required this.index,
    required this.name,
    required this.element,
    required this.accent,
    required this.strokes,
  });

  /// Zero-based order in the 12-sign zodiac.
  final int index;

  /// English sign name from the source signature table.
  final String name;

  /// Element used by the source to tint its secondary halo.
  final String element;

  /// Source accent color as a CSS hex string.
  final String accent;

  /// Hand-authored XY stroke paths in the source's local coordinates.
  final List<List<(double, double)>> strokes;
}

/// Creates the twelve source zodiac figures as inward-facing Filament meshes.
abstract final class Astara3dZodiacSignatureGeometry {
  // All spatial values here are Filament world units, not Flutter layout sizes.
  static const worldRadius = 6.75;
  static const centerElevationDegrees = 7.5;
  static const signatureScale = 0.9;
  static const defaultStrokeWidth = 0.007;
  static const glowStrokeWidth = 0.022;
  static const _curveSegmentsPerControlInterval = 9;
  static const _minimumCurveSegments = 18;

  /// Zodiac signatures in source order, including source accents and strokes.
  static const signatures = <Astara3dZodiacSignature>[
    Astara3dZodiacSignature(
      index: 0,
      name: 'Aries',
      element: 'fire',
      accent: '#f2ad78',
      strokes: <List<(double, double)>>[
        [(-0.42, 0.27), (-0.22, 0.33), (0.0, 0.18), (0.22, 0.33), (0.42, 0.27)],
        [
          (-0.22, 0.33),
          (-0.36, 0.48),
          (-0.48, 0.5),
          (-0.47, 0.35),
          (-0.34, 0.19),
          (-0.2, 0.17),
        ],
        [
          (0.22, 0.33),
          (0.36, 0.48),
          (0.48, 0.5),
          (0.47, 0.35),
          (0.34, 0.19),
          (0.2, 0.17),
        ],
        [(-0.2, 0.17), (-0.14, -0.02), (0.0, -0.1), (0.14, -0.02), (0.2, 0.17)],
        [
          (-0.14, -0.02),
          (-0.2, -0.2),
          (-0.12, -0.38),
          (0.0, -0.43),
          (0.12, -0.38),
          (0.2, -0.2),
          (0.14, -0.02),
        ],
        [(-0.12, -0.38), (-0.29, -0.48)],
        [(0.12, -0.38), (0.29, -0.48)],
      ],
    ),
    Astara3dZodiacSignature(
      index: 1,
      name: 'Taurus',
      element: 'earth',
      accent: '#d7c087',
      strokes: <List<(double, double)>>[
        [
          (-0.38, 0.34),
          (-0.25, 0.44),
          (-0.12, 0.39),
          (-0.05, 0.25),
          (0.0, 0.17),
          (0.05, 0.25),
          (0.12, 0.39),
          (0.25, 0.44),
          (0.38, 0.34),
        ],
        [
          (-0.37, 0.34),
          (-0.47, 0.43),
          (-0.48, 0.3),
          (-0.4, 0.15),
          (-0.28, 0.08),
        ],
        [(0.37, 0.34), (0.47, 0.43), (0.48, 0.3), (0.4, 0.15), (0.28, 0.08)],
        [
          (-0.23, 0.02),
          (-0.29, -0.16),
          (-0.25, -0.34),
          (-0.1, -0.46),
          (0.1, -0.46),
          (0.25, -0.34),
          (0.29, -0.16),
          (0.23, 0.02),
          (0.0, 0.12),
          (-0.23, 0.02),
        ],
        [(-0.1, -0.46), (-0.16, -0.53)],
        [(0.1, -0.46), (0.16, -0.53)],
      ],
    ),
    Astara3dZodiacSignature(
      index: 2,
      name: 'Gemini',
      element: 'air',
      accent: '#a9d7dd',
      strokes: <List<(double, double)>>[
        [
          (-0.3, 0.48),
          (-0.14, 0.46),
          (0.03, 0.38),
          (0.2, 0.22),
          (0.34, 0.02),
          (0.4, -0.22),
          (0.35, -0.43),
          (0.2, -0.5),
        ],
        [
          (0.3, 0.48),
          (0.14, 0.46),
          (-0.03, 0.38),
          (-0.2, 0.22),
          (-0.34, 0.02),
          (-0.4, -0.22),
          (-0.35, -0.43),
          (-0.2, -0.5),
        ],
        [(-0.24, 0.27), (0.24, 0.27)],
        [(-0.34, 0.02), (0.34, 0.02)],
        [(-0.35, -0.26), (0.35, -0.26)],
        [
          (-0.12, 0.47),
          (-0.05, 0.29),
          (0.0, 0.12),
          (0.0, -0.08),
          (0.05, -0.29),
          (0.12, -0.48),
        ],
      ],
    ),
    Astara3dZodiacSignature(
      index: 3,
      name: 'Cancer',
      element: 'water',
      accent: '#a8d2e2',
      strokes: <List<(double, double)>>[
        [
          (-0.36, 0.3),
          (-0.22, 0.43),
          (-0.05, 0.4),
          (0.02, 0.28),
          (-0.03, 0.16),
          (-0.19, 0.1),
          (-0.34, 0.2),
          (-0.36, 0.3),
        ],
        [
          (0.36, -0.3),
          (0.22, -0.43),
          (0.05, -0.4),
          (-0.02, -0.28),
          (0.03, -0.16),
          (0.19, -0.1),
          (0.34, -0.2),
          (0.36, -0.3),
        ],
        [(-0.28, 0.22), (-0.08, 0.02), (0.08, -0.02), (0.28, -0.22)],
        [
          (-0.34, -0.26),
          (-0.2, -0.4),
          (-0.02, -0.37),
          (0.05, -0.25),
          (0.0, -0.13),
          (-0.16, -0.07),
          (-0.31, -0.17),
          (-0.34, -0.26),
        ],
        [
          (0.34, 0.26),
          (0.2, 0.4),
          (0.02, 0.37),
          (-0.05, 0.25),
          (0.0, 0.13),
          (0.16, 0.07),
          (0.31, 0.17),
          (0.34, 0.26),
        ],
      ],
    ),
    Astara3dZodiacSignature(
      index: 4,
      name: 'Leo',
      element: 'fire',
      accent: '#f2bf74',
      strokes: <List<(double, double)>>[
        [
          (-0.12, 0.45),
          (0.08, 0.4),
          (0.28, 0.28),
          (0.35, 0.08),
          (0.27, -0.08),
          (0.1, -0.05),
          (-0.04, 0.1),
          (-0.15, 0.03),
          (-0.14, -0.14),
          (-0.02, -0.28),
          (0.18, -0.35),
          (0.37, -0.34),
          (0.46, -0.21),
          (0.45, -0.04),
        ],
        [
          (-0.12, 0.45),
          (-0.3, 0.34),
          (-0.4, 0.16),
          (-0.4, -0.02),
          (-0.29, -0.17),
          (-0.12, -0.2),
        ],
        [(-0.31, 0.15), (-0.1, 0.19), (0.04, 0.1)],
        [(-0.3, -0.16), (-0.17, -0.34), (-0.15, -0.48)],
        [(0.14, -0.35), (0.14, -0.49), (0.34, -0.5), (0.44, -0.4)],
      ],
    ),
    Astara3dZodiacSignature(
      index: 5,
      name: 'Virgo',
      element: 'earth',
      accent: '#c3d0a3',
      strokes: <List<(double, double)>>[
        [
          (-0.28, 0.48),
          (-0.18, 0.33),
          (-0.2, 0.12),
          (-0.11, -0.02),
          (-0.1, -0.24),
          (0.02, -0.39),
          (0.18, -0.45),
          (0.34, -0.39),
          (0.39, -0.25),
          (0.31, -0.13),
          (0.17, -0.12),
          (0.08, -0.22),
        ],
        [
          (-0.18, 0.33),
          (-0.02, 0.25),
          (0.12, 0.26),
          (0.23, 0.18),
          (0.25, 0.04),
          (0.16, -0.02),
          (0.07, 0.04),
        ],
        [(-0.03, 0.26), (-0.04, 0.43), (0.03, 0.52)],
        [(0.12, 0.26), (0.2, 0.42), (0.34, 0.47)],
        [(-0.22, 0.1), (-0.4, 0.03), (-0.45, -0.1)],
        [(-0.1, -0.24), (-0.27, -0.31), (-0.37, -0.45)],
      ],
    ),
    Astara3dZodiacSignature(
      index: 6,
      name: 'Libra',
      element: 'air',
      accent: '#d6c7a0',
      strokes: <List<(double, double)>>[
        [(-0.42, 0.2), (-0.2, 0.2), (0.0, 0.22), (0.2, 0.2), (0.42, 0.2)],
        [
          (-0.34, 0.2),
          (-0.34, -0.03),
          (-0.24, -0.2),
          (-0.14, -0.03),
          (-0.14, 0.2),
        ],
        [(0.14, 0.2), (0.14, -0.03), (0.24, -0.2), (0.34, -0.03), (0.34, 0.2)],
        [(0.0, 0.22), (0.0, -0.32)],
        [(-0.29, -0.34), (0.29, -0.34)],
        [
          (-0.4, -0.4),
          (-0.25, -0.48),
          (0.0, -0.51),
          (0.25, -0.48),
          (0.4, -0.4),
        ],
        [(-0.44, 0.38), (-0.2, 0.43), (0.0, 0.4), (0.2, 0.43), (0.44, 0.38)],
      ],
    ),
    Astara3dZodiacSignature(
      index: 7,
      name: 'Scorpio',
      element: 'water',
      accent: '#d58e91',
      strokes: <List<(double, double)>>[
        [
          (-0.43, 0.27),
          (-0.28, 0.36),
          (-0.15, 0.25),
          (-0.06, 0.34),
          (0.03, 0.23),
          (0.12, 0.27),
          (0.2, 0.15),
          (0.19, -0.02),
          (0.08, -0.15),
          (-0.1, -0.21),
          (-0.23, -0.13),
          (-0.26, 0.01),
        ],
        [
          (-0.24, 0.02),
          (-0.35, -0.05),
          (-0.39, -0.16),
          (-0.3, -0.24),
          (-0.17, -0.2),
        ],
        [(0.19, -0.02), (0.31, -0.02), (0.39, 0.1), (0.35, 0.23), (0.24, 0.28)],
        [
          (0.35, 0.23),
          (0.47, 0.28),
          (0.49, 0.43),
          (0.39, 0.51),
          (0.29, 0.47),
          (0.3, 0.37),
        ],
        [(-0.15, -0.21), (-0.19, -0.38), (-0.31, -0.48)],
        [(-0.04, -0.21), (-0.02, -0.4), (0.08, -0.5)],
        [(0.12, 0.27), (0.27, 0.3)],
      ],
    ),
    Astara3dZodiacSignature(
      index: 8,
      name: 'Sagittarius',
      element: 'fire',
      accent: '#e5aa78',
      strokes: <List<(double, double)>>[
        [(-0.44, 0.43), (0.4, -0.42)],
        [(-0.31, 0.5), (-0.12, 0.47), (0.02, 0.37)],
        [(-0.44, 0.43), (-0.41, 0.23), (-0.31, 0.07), (-0.18, -0.01)],
        [(0.4, -0.42), (0.2, -0.39), (0.04, -0.29), (-0.03, -0.16)],
        [(-0.33, 0.08), (0.08, 0.49)],
        [(-0.4, -0.06), (0.1, 0.44)],
        [(0.41, -0.42), (0.26, -0.45), (0.41, -0.59)],
      ],
    ),
    Astara3dZodiacSignature(
      index: 9,
      name: 'Capricorn',
      element: 'earth',
      accent: '#b5c4ce',
      strokes: <List<(double, double)>>[
        [
          (-0.44, 0.42),
          (-0.33, 0.47),
          (-0.22, 0.39),
          (-0.22, 0.22),
          (-0.12, 0.1),
          (0.02, 0.08),
          (0.12, 0.2),
          (0.12, 0.32),
          (0.04, 0.4),
        ],
        [
          (-0.22, 0.22),
          (-0.38, 0.17),
          (-0.44, 0.04),
          (-0.36, -0.05),
          (-0.19, 0.02),
        ],
        [
          (0.12, 0.2),
          (0.29, 0.26),
          (0.42, 0.18),
          (0.45, 0.04),
          (0.37, -0.07),
          (0.24, -0.03),
          (0.16, 0.08),
        ],
        [
          (0.24, -0.03),
          (0.17, -0.17),
          (0.23, -0.3),
          (0.39, -0.33),
          (0.48, -0.24),
          (0.43, -0.13),
        ],
        [(-0.19, 0.02), (-0.03, -0.07), (0.11, -0.05), (0.2, 0.03)],
        [
          (-0.18, 0.02),
          (-0.29, -0.14),
          (-0.22, -0.29),
          (-0.06, -0.36),
          (0.08, -0.29),
          (0.1, -0.17),
        ],
      ],
    ),
    Astara3dZodiacSignature(
      index: 10,
      name: 'Aquarius',
      element: 'air',
      accent: '#8fd3df',
      strokes: <List<(double, double)>>[
        [(-0.34, 0.42), (-0.18, 0.28), (0.0, 0.36), (0.2, 0.24), (0.38, 0.34)],
        [
          (-0.38, 0.17),
          (-0.2, 0.03),
          (-0.02, 0.11),
          (0.18, -0.01),
          (0.39, 0.08),
        ],
        [
          (-0.4, -0.08),
          (-0.2, -0.22),
          (-0.02, -0.14),
          (0.18, -0.26),
          (0.4, -0.16),
        ],
        [
          (-0.33, -0.34),
          (-0.17, -0.48),
          (0.0, -0.4),
          (0.2, -0.52),
          (0.37, -0.39),
        ],
        [(-0.38, 0.48), (-0.45, 0.4)],
        [(0.4, 0.3), (0.48, 0.34)],
        [(-0.42, -0.03), (-0.5, -0.11)],
        [(0.41, -0.1), (0.48, -0.02)],
      ],
    ),
    Astara3dZodiacSignature(
      index: 11,
      name: 'Pisces',
      element: 'water',
      accent: '#b5b7e6',
      strokes: <List<(double, double)>>[
        [
          (-0.45, 0.18),
          (-0.32, 0.34),
          (-0.12, 0.38),
          (0.06, 0.26),
          (0.12, 0.08),
          (0.03, -0.1),
          (-0.17, -0.2),
          (-0.36, -0.17),
          (-0.45, -0.02),
          (-0.45, 0.18),
        ],
        [
          (0.45, -0.18),
          (0.32, -0.34),
          (0.12, -0.38),
          (-0.06, -0.26),
          (-0.12, -0.08),
          (-0.03, 0.1),
          (0.17, 0.2),
          (0.36, 0.17),
          (0.45, 0.02),
          (0.45, -0.18),
        ],
        [
          (-0.38, 0.04),
          (-0.17, 0.03),
          (0.0, 0.0),
          (0.17, -0.03),
          (0.38, -0.04),
        ],
        [(-0.18, 0.03), (-0.28, -0.08), (-0.34, -0.22)],
        [(0.18, -0.03), (0.28, 0.08), (0.34, 0.22)],
      ],
    ),
  ];

  /// Mid-sector longitude for a zero-based sign index.
  static double centerLongitudeDegrees(int index) {
    RangeError.checkValueInInterval(index, 0, signatures.length - 1, 'index');
    return index * 30 + 15;
  }

  /// Builds curved ribbon strokes centered on the sign belt at 7.5° elevation.
  ///
  /// Pass [glowStrokeWidth] to create a wider additive glow layer over the core.
  static Geometry createSign(
    int index, {
    double strokeWidth = defaultStrokeWidth,
  }) {
    RangeError.checkValueInInterval(index, 0, signatures.length - 1, 'index');
    final sign = signatures[index];
    if (!strokeWidth.isFinite || strokeWidth <= 0) {
      throw ArgumentError.value(strokeWidth, 'strokeWidth');
    }

    final vertices = <double>[];
    final normals = <double>[];
    final indices = <int>[];
    for (final stroke in sign.strokes) {
      final points = _sampleCentripetalCurve(stroke);
      for (var segment = 0; segment < points.length - 1; segment++) {
        _addRibbonSegment(
          vertices,
          normals,
          indices,
          points[segment],
          points[segment + 1],
          index,
          strokeWidth,
        );
      }
    }

    return Geometry(
      Float32List.fromList(vertices),
      indices,
      normals: Float32List.fromList(normals),
    );
  }

  /// Builds the source illustration in the corresponding flat annular sector.
  ///
  /// Local x follows the sector tangent and local y points radially outward.
  static Geometry createFlatSign(
    int index, {
    double centerRadius = (5.25 + 7.08) / 2 * Astara3dDemoLayout.scale,
    double scale = 0.72 * Astara3dDemoLayout.scale,
    double strokeWidth = 0.004,
    double height = Astara3dDemoLayout.zodiacArtworkHeight,
  }) {
    RangeError.checkValueInInterval(index, 0, signatures.length - 1, 'index');
    if (!centerRadius.isFinite || centerRadius <= 0) {
      throw ArgumentError.value(centerRadius, 'centerRadius');
    }
    if (!scale.isFinite || scale <= 0) {
      throw ArgumentError.value(scale, 'scale');
    }
    if (!strokeWidth.isFinite || strokeWidth <= 0) {
      throw ArgumentError.value(strokeWidth, 'strokeWidth');
    }
    if (!height.isFinite) throw ArgumentError.value(height, 'height');

    final vertices = <double>[];
    final normals = <double>[];
    final indices = <int>[];
    final longitude = centerLongitudeDegrees(index) * math.pi / 180;
    for (final stroke in signatures[index].strokes) {
      final points = _sampleCentripetalCurve(stroke);
      for (var segment = 0; segment < points.length - 1; segment++) {
        _addFlatRibbonSegment(
          vertices,
          normals,
          indices,
          points[segment],
          points[segment + 1],
          longitude,
          centerRadius,
          scale,
          strokeWidth,
          height,
        );
      }
    }

    return Geometry(
      Float32List.fromList(vertices),
      indices,
      normals: Float32List.fromList(normals),
    );
  }

  /// Small animated stars on the source figure's stroke intersections.
  static Geometry createFlatStars() {
    final vertices = <double>[];
    final indices = <int>[];
    const centerRadius = (5.25 + 7.08) / 2 * Astara3dDemoLayout.scale;
    const scale = 0.72 * Astara3dDemoLayout.scale;
    for (final sign in signatures) {
      final angle = centerLongitudeDegrees(sign.index) * math.pi / 180;
      final nodes = _uniqueNodes(sign);
      for (var nodeIndex = 0; nodeIndex < nodes.length; nodeIndex++) {
        final node = nodes[nodeIndex];
        final tangent = node.$1 * scale;
        final radius = centerRadius + node.$2 * scale;
        final x = math.sin(angle) * radius + math.cos(angle) * tangent;
        final z = -math.cos(angle) * radius + math.sin(angle) * tangent;
        final y =
            Astara3dDemoLayout.zodiacArtworkStarHeight +
            (nodeIndex % 3) * 0.006 * scale;
        final first = vertices.length ~/ 3;
        vertices.addAll([x, y, z]);
        final size = nodeIndex % 4 == 0 ? 0.026 : 0.015;
        for (var corner = 0; corner < 8; corner++) {
          final a = corner * math.pi / 4;
          final r = corner.isEven ? size : size * 0.3;
          vertices.addAll([x + math.cos(a) * r, y, z + math.sin(a) * r]);
        }
        for (var corner = 0; corner < 8; corner++) {
          indices.addAll([
            first,
            first + 1 + corner,
            first + 1 + (corner + 1) % 8,
          ]);
        }
      }
    }
    final colors = Float32List(vertices.length ~/ 3 * 4);
    writeFlatStarColors(colors, 0);
    return Geometry(Float32List.fromList(vertices), indices, colors: colors);
  }

  static void writeFlatStarColors(Float32List colors, double elapsedSeconds) {
    var offset = 0;
    for (final sign in signatures) {
      final nodes = _uniqueNodes(sign);
      for (var nodeIndex = 0; nodeIndex < nodes.length; nodeIndex++) {
        final phase = sign.index * 0.71 + nodeIndex * 0.93;
        final shimmer = 0.91 + 0.09 * math.sin(elapsedSeconds * 1.15 + phase);
        final brightness = (nodeIndex % 4 == 0 ? 0.96 : 0.58) * shimmer;
        for (var vertex = 0; vertex < 9; vertex++) {
          colors[offset++] = 0.94;
          colors[offset++] = 0.96;
          colors[offset++] = 1;
          colors[offset++] = brightness * (vertex == 0 ? 1 : 0.15);
        }
      }
    }
  }

  static List<(double, double)> _uniqueNodes(Astara3dZodiacSignature sign) =>
      {for (final stroke in sign.strokes) ...stroke}.toList(growable: false);

  static List<(double, double)> _sampleCentripetalCurve(
    List<(double, double)> controls,
  ) {
    final segmentCount = math.max(
      _minimumCurveSegments,
      (controls.length - 1) * _curveSegmentsPerControlInterval,
    );
    return List.generate(
      segmentCount + 1,
      (sample) => _centripetalCurvePoint(controls, sample / segmentCount),
      growable: false,
    );
  }

  static (double, double) _centripetalCurvePoint(
    List<(double, double)> controls,
    double progress,
  ) {
    final pointPosition = (controls.length - 1) * progress;
    final pointIndex = math.min(pointPosition.floor(), controls.length - 2);
    final weight = pointPosition - pointIndex;
    final point1 = controls[pointIndex];
    final point2 = controls[pointIndex + 1];
    final point0 = pointIndex == 0
        ? (2 * point1.$1 - point2.$1, 2 * point1.$2 - point2.$2)
        : controls[pointIndex - 1];
    final point3 = pointIndex + 2 >= controls.length
        ? (2 * point2.$1 - point1.$1, 2 * point2.$2 - point1.$2)
        : controls[pointIndex + 2];
    var dt0 = _centripetalInterval(point0, point1);
    var dt1 = _centripetalInterval(point1, point2);
    var dt2 = _centripetalInterval(point2, point3);
    if (dt1 < 0.0001) dt1 = 1;
    if (dt0 < 0.0001) dt0 = dt1;
    if (dt2 < 0.0001) dt2 = dt1;

    double interpolate(double p0, double p1, double p2, double p3) {
      final tangent1 =
          (p1 - p0) / dt0 - (p2 - p0) / (dt0 + dt1) + (p2 - p1) / dt1;
      final tangent2 =
          (p2 - p1) / dt1 - (p3 - p1) / (dt1 + dt2) + (p3 - p2) / dt2;
      final scaledTangent1 = tangent1 * dt1;
      final scaledTangent2 = tangent2 * dt1;
      final weightSquared = weight * weight;
      final weightCubed = weightSquared * weight;
      return (2 * p1 - 2 * p2 + scaledTangent1 + scaledTangent2) * weightCubed +
          (-3 * p1 + 3 * p2 - 2 * scaledTangent1 - scaledTangent2) *
              weightSquared +
          scaledTangent1 * weight +
          p1;
    }

    return (
      interpolate(point0.$1, point1.$1, point2.$1, point3.$1),
      interpolate(point0.$2, point1.$2, point2.$2, point3.$2),
    );
  }

  static double _centripetalInterval(
    (double, double) first,
    (double, double) second,
  ) {
    final dx = second.$1 - first.$1;
    final dy = second.$2 - first.$2;
    return math.sqrt(math.sqrt(dx * dx + dy * dy));
  }

  static void _addRibbonSegment(
    List<double> vertices,
    List<double> normals,
    List<int> indices,
    (double, double) start,
    (double, double) end,
    int signIndex,
    double strokeWidth,
  ) {
    final dx = end.$1 - start.$1;
    final dy = end.$2 - start.$2;
    final length = math.sqrt(dx * dx + dy * dy);
    if (length < 0.000001) return;
    final perpendicularX = -dy / length;
    final perpendicularY = dx / length;
    final halfWidth = strokeWidth / (2 * signatureScale);
    final baseVertex = vertices.length ~/ 3;
    final corners = <(double, double)>[
      (
        start.$1 - perpendicularX * halfWidth,
        start.$2 - perpendicularY * halfWidth,
      ),
      (
        end.$1 - perpendicularX * halfWidth,
        end.$2 - perpendicularY * halfWidth,
      ),
      (
        end.$1 + perpendicularX * halfWidth,
        end.$2 + perpendicularY * halfWidth,
      ),
      (
        start.$1 + perpendicularX * halfWidth,
        start.$2 + perpendicularY * halfWidth,
      ),
    ];
    for (final corner in corners) {
      final point = _spherePoint(corner.$1, corner.$2, signIndex);
      vertices.addAll([point.$1, point.$2, point.$3]);
      normals.addAll([
        -point.$1 / worldRadius,
        -point.$2 / worldRadius,
        -point.$3 / worldRadius,
      ]);
    }
    indices.addAll([
      baseVertex,
      baseVertex + 1,
      baseVertex + 2,
      baseVertex,
      baseVertex + 2,
      baseVertex + 3,
    ]);
  }

  static void _addFlatRibbonSegment(
    List<double> vertices,
    List<double> normals,
    List<int> indices,
    (double, double) start,
    (double, double) end,
    double longitude,
    double centerRadius,
    double scale,
    double strokeWidth,
    double height,
  ) {
    final dx = end.$1 - start.$1;
    final dy = end.$2 - start.$2;
    final length = math.sqrt(dx * dx + dy * dy);
    if (length < 0.000001) return;
    final perpendicularX = -dy / length;
    final perpendicularY = dx / length;
    final halfWidth = strokeWidth / (2 * scale);
    final baseVertex = vertices.length ~/ 3;
    final corners = <(double, double)>[
      (
        start.$1 - perpendicularX * halfWidth,
        start.$2 - perpendicularY * halfWidth,
      ),
      (
        end.$1 - perpendicularX * halfWidth,
        end.$2 - perpendicularY * halfWidth,
      ),
      (
        end.$1 + perpendicularX * halfWidth,
        end.$2 + perpendicularY * halfWidth,
      ),
      (
        start.$1 + perpendicularX * halfWidth,
        start.$2 + perpendicularY * halfWidth,
      ),
    ];
    final radialX = math.sin(longitude);
    final radialZ = -math.cos(longitude);
    final tangentX = math.cos(longitude);
    final tangentZ = math.sin(longitude);
    for (final corner in corners) {
      final tangentOffset = corner.$1 * scale;
      final radius = centerRadius + corner.$2 * scale;
      vertices.addAll([
        radialX * radius + tangentX * tangentOffset,
        height,
        radialZ * radius + tangentZ * tangentOffset,
      ]);
      normals.addAll([0, 1, 0]);
    }
    indices.addAll([
      baseVertex,
      baseVertex + 1,
      baseVertex + 2,
      baseVertex,
      baseVertex + 2,
      baseVertex + 3,
    ]);
  }

  static (double, double, double) _spherePoint(
    double localX,
    double localY,
    int signIndex,
  ) {
    const centerLatitude = centerElevationDegrees * math.pi / 180;
    final longitude =
        centerLongitudeDegrees(signIndex) * math.pi / 180 +
        localX * signatureScale / (worldRadius * math.cos(centerLatitude));
    final latitude = centerLatitude + localY * signatureScale / worldRadius;
    final cosLatitude = math.cos(latitude);
    return (
      worldRadius * math.sin(longitude) * cosLatitude,
      worldRadius * math.sin(latitude),
      -worldRadius * math.cos(longitude) * cosLatitude,
    );
  }
}
