import 'dart:math' as math;

import 'package:thermion_dart/thermion_dart.dart';

typedef _Point = (double, double);

/// Builds original vector zodiac marks as Filament meshes.
abstract final class Astara3dZodiacGlyphGeometry {
  static const glyphCount = 12;
  static const labelRadius = 3.39;

  /// Radius just inside the zodiac band, so radial wall glyphs face the hub.
  static const interiorLabelRadius = 3.97;

  /// Center of the zodiac band on its Y axis.
  static const interiorGlyphCenterHeight = -0.05;

  /// Scale for normalized strokes; the strokes fit inside the 0.6-unit band.
  static const interiorGlyphHeight = 1.1;
  static const interiorGlyphWidth = 0.64;

  static const _width = 0.674;
  static const _height = 0.674;
  // Stroke widths use normalized glyph-path coordinates before plane scaling.
  static const _coreStrokeWidth = 0.12;
  static const _haloStrokeWidth = 0.24;
  static const _planeHeight = 0.085;
  static const _haloPlaneHeight = _planeHeight - 0.002;

  /// Returns hand-built zodiac glyph strokes, independent of platform fonts.
  static Geometry create() {
    final vertices = <double>[];
    final indices = <int>[];

    for (var sign = 0; sign < glyphCount; sign++) {
      _appendSign(
        sign,
        vertices,
        indices,
        strokeWidth: _coreStrokeWidth,
        planeHeight: _planeHeight,
      );
    }

    return _geometry(vertices, indices);
  }

  /// Returns vertical glyph strokes on the inner-facing zodiac wall.
  ///
  /// Local glyph width follows the ring tangent, while local glyph height maps
  /// to world Y. Each stroke is curved onto the cylindrical wall and carries an
  /// inward radial normal for the scene's lit gold material.
  static Geometry createInterior({int? signIndex}) {
    final vertices = <double>[];
    final normals = <double>[];
    final indices = <int>[];

    if (signIndex == null) {
      for (var sign = 0; sign < glyphCount; sign++) {
        _appendInteriorSign(sign, vertices, normals, indices);
      }
    } else {
      RangeError.checkValueInInterval(
        signIndex,
        0,
        glyphCount - 1,
        'signIndex',
      );
      _appendInteriorSign(signIndex, vertices, normals, indices);
    }

    return Geometry(
      Float32List.fromList(vertices),
      indices,
      normals: Float32List.fromList(normals),
    );
  }

  /// Returns one pickable sign glyph at its 30-degree sector center.
  static Geometry createSign(int signIndex) {
    RangeError.checkValueInInterval(signIndex, 0, glyphCount - 1, 'signIndex');
    final vertices = <double>[];
    final indices = <int>[];
    _appendSign(
      signIndex,
      vertices,
      indices,
      strokeWidth: _coreStrokeWidth,
      planeHeight: _planeHeight,
    );
    return _geometry(vertices, indices);
  }

  /// Returns a broader translucent stroke mesh for the neon glyph halo.
  static Geometry createSignHalo(int signIndex) {
    RangeError.checkValueInInterval(signIndex, 0, glyphCount - 1, 'signIndex');
    final vertices = <double>[];
    final indices = <int>[];
    _appendSign(
      signIndex,
      vertices,
      indices,
      strokeWidth: _haloStrokeWidth,
      planeHeight: _haloPlaneHeight,
    );
    return _geometry(vertices, indices);
  }

  /// Returns an invisible world-space pick surface over one zodiac glyph.
  static Geometry createPickTarget(int signIndex) {
    RangeError.checkValueInInterval(signIndex, 0, glyphCount - 1, 'signIndex');
    final angle = (signIndex * 30 + 15) * math.pi / 180;
    final centerX = math.sin(angle) * labelRadius;
    final centerZ = -math.cos(angle) * labelRadius;
    // Native chart hit-area dimensions follow Filament world units, not UI pixels.
    const width = 0.92;
    const height = 1.1;
    final vertices = <double>[];
    for (final (x, y) in <(double, double)>[
      (-width / 2, -height / 2),
      (width / 2, -height / 2),
      (width / 2, height / 2),
      (-width / 2, height / 2),
    ]) {
      final xz = _worldPoint(centerX, centerZ, angle, x, y);
      vertices.addAll([xz.$1, _planeHeight + 0.002, xz.$2]);
    }
    return _geometry(vertices, [0, 1, 2, 0, 2, 3]);
  }

  static Geometry _geometry(List<double> vertices, List<int> indices) =>
      Geometry(Float32List.fromList(vertices), indices);

  static void _appendSign(
    int sign,
    List<double> vertices,
    List<int> indices, {
    required double strokeWidth,
    required double planeHeight,
  }) {
    final angle = (sign * 30 + 15) * math.pi / 180;
    final centerX = math.sin(angle) * labelRadius;
    final centerZ = -math.cos(angle) * labelRadius;
    for (final path in _glyphPaths(sign)) {
      for (var pointIndex = 0; pointIndex + 1 < path.length; pointIndex++) {
        _addStroke(
          vertices,
          indices,
          centerX,
          centerZ,
          angle,
          strokeWidth,
          planeHeight,
          path[pointIndex],
          path[pointIndex + 1],
        );
      }
    }
  }

  static void _appendInteriorSign(
    int sign,
    List<double> vertices,
    List<double> normals,
    List<int> indices,
  ) {
    final centerAngle = (sign * 30 + 15) * math.pi / 180;
    const strokeWidth = _coreStrokeWidth;

    ({double x, double y, double z, double nx, double ny, double nz})
    worldPoint(double glyphX, double glyphY) {
      final angle =
          centerAngle + glyphX * interiorGlyphWidth / 2 / interiorLabelRadius;
      final sinAngle = math.sin(angle);
      final cosAngle = math.cos(angle);
      return (
        x: interiorLabelRadius * sinAngle,
        y: interiorGlyphCenterHeight + glyphY * interiorGlyphHeight / 2,
        z: -interiorLabelRadius * cosAngle,
        nx: -sinAngle,
        ny: 0,
        nz: cosAngle,
      );
    }

    void addQuad(
      ({double x, double y, double z, double nx, double ny, double nz}) a,
      ({double x, double y, double z, double nx, double ny, double nz}) b,
      ({double x, double y, double z, double nx, double ny, double nz}) c,
      ({double x, double y, double z, double nx, double ny, double nz}) d,
    ) {
      final first = vertices.length ~/ 3;
      for (final point in [a, b, c, d]) {
        vertices.addAll([point.x, point.y, point.z]);
        normals.addAll([point.nx, point.ny, point.nz]);
      }
      indices.addAll([
        first,
        first + 1,
        first + 2,
        first,
        first + 2,
        first + 3,
      ]);
    }

    for (final path in _glyphPaths(sign)) {
      for (var pointIndex = 0; pointIndex + 1 < path.length; pointIndex++) {
        final start = path[pointIndex];
        final end = path[pointIndex + 1];
        final dx = end.$1 - start.$1;
        final dy = end.$2 - start.$2;
        final length = math.sqrt(dx * dx + dy * dy);
        if (length == 0) continue;

        final tangentX = -dy / length * strokeWidth / 2;
        final tangentY = dx / length * strokeWidth / 2;
        addQuad(
          worldPoint(start.$1 + tangentX, start.$2 + tangentY),
          worldPoint(start.$1 - tangentX, start.$2 - tangentY),
          worldPoint(end.$1 - tangentX, end.$2 - tangentY),
          worldPoint(end.$1 + tangentX, end.$2 + tangentY),
        );
      }
    }
  }

  static void _addStroke(
    List<double> vertices,
    List<int> indices,
    double centerX,
    double centerZ,
    double angle,
    double strokeWidth,
    double planeHeight,
    _Point start,
    _Point end,
  ) {
    final dx = end.$1 - start.$1;
    final dy = end.$2 - start.$2;
    final length = math.sqrt(dx * dx + dy * dy);
    if (length == 0) return;

    final halfWidth = strokeWidth / 2;
    final tangentX = -dy / length * halfWidth;
    final tangentY = dx / length * halfWidth;

    (double, double, double) worldPoint(double x, double y) {
      final xz = _worldPoint(
        centerX,
        centerZ,
        angle,
        x * _width / 2,
        y * _height / 2,
      );
      return (xz.$1, planeHeight, xz.$2);
    }

    final a = worldPoint(start.$1 + tangentX, start.$2 + tangentY);
    final b = worldPoint(start.$1 - tangentX, start.$2 - tangentY);
    final c = worldPoint(end.$1 - tangentX, end.$2 - tangentY);
    final d = worldPoint(end.$1 + tangentX, end.$2 + tangentY);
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

  static (double, double) _worldPoint(
    double centerX,
    double centerZ,
    double angle,
    double x,
    double y,
  ) => (
    centerX + math.cos(angle) * x + math.sin(angle) * y,
    centerZ + math.sin(angle) * x - math.cos(angle) * y,
  );

  static List<List<_Point>> _glyphPaths(int sign) {
    switch (sign) {
      case 0: // Aries: two horned branches.
        return [
          [
            (-0.06, -0.42),
            (-0.22, -0.12),
            (-0.40, 0.03),
            (-0.42, 0.25),
            (-0.30, 0.38),
            (-0.18, 0.34),
            (-0.12, 0.20),
          ],
          [
            (0.06, -0.42),
            (0.22, -0.12),
            (0.40, 0.03),
            (0.42, 0.25),
            (0.30, 0.38),
            (0.18, 0.34),
            (0.12, 0.20),
          ],
        ];
      case 1: // Taurus: head and two horns.
        return [
          _arc(0, -0.10, 0.26),
          [(-0.23, 0.04), (-0.32, 0.23), (-0.43, 0.38)],
          [(0.23, 0.04), (0.32, 0.23), (0.43, 0.38)],
        ];
      case 2: // Gemini: paired uprights with top and bottom bars.
        return [
          [(-0.42, 0.38), (-0.20, 0.38), (0, 0.25), (0.20, 0.38), (0.42, 0.38)],
          [
            (-0.42, -0.38),
            (-0.20, -0.38),
            (0, -0.25),
            (0.20, -0.38),
            (0.42, -0.38),
          ],
          [(-0.30, 0.34), (-0.30, -0.34)],
          [(0.30, 0.34), (0.30, -0.34)],
        ];
      case 3: // Cancer: two opposite curls.
        return [
          _arc(-0.20, 0.17, 0.16, start: -math.pi / 2, end: math.pi * 1.32),
          _arc(0.20, -0.17, 0.16, start: math.pi / 2, end: math.pi * 2.32),
          [(-0.08, 0.25), (0.08, 0.08), (0.24, -0.08)],
          [(0.08, -0.25), (-0.08, -0.08), (-0.24, 0.08)],
        ];
      case 4: // Leo: circle with a curling tail.
        return [
          _arc(-0.16, 0.23, 0.15),
          [
            (-0.02, 0.16),
            (0.18, 0.02),
            (0.28, -0.15),
            (0.24, -0.32),
            (0.10, -0.37),
            (0.02, -0.29),
            (0.08, -0.20),
            (0.24, -0.19),
            (0.39, -0.30),
          ],
        ];
      case 5: // Virgo: m-shaped stem and terminal loop.
        return [
          [
            (-0.40, -0.38),
            (-0.32, 0.36),
            (-0.20, 0.36),
            (-0.08, -0.10),
            (0.02, 0.36),
            (0.15, 0.36),
            (0.24, -0.10),
            (0.30, 0.34),
            (0.42, 0.34),
          ],
          [
            (0.30, -0.10),
            (0.18, -0.27),
            (0.22, -0.39),
            (0.37, -0.37),
            (0.43, -0.27),
          ],
        ];
      case 6: // Libra: setting arc above a horizon.
        return [
          _arc(0, -0.03, 0.34, end: math.pi),
          [(-0.39, -0.04), (0.39, -0.04)],
          [(-0.42, -0.36), (0.42, -0.36)],
        ];
      case 7: // Scorpio: m-shaped stem ending in an arrow.
        return [
          [
            (-0.40, -0.38),
            (-0.32, 0.36),
            (-0.20, 0.36),
            (-0.08, -0.10),
            (0.02, 0.36),
            (0.15, 0.36),
            (0.24, -0.10),
            (0.30, 0.34),
            (0.38, 0.24),
          ],
          [(0.25, 0.25), (0.39, 0.24), (0.38, 0.38)],
        ];
      case 8: // Sagittarius: arrow and bow.
        return [
          [(-0.34, -0.34), (0.34, 0.34)],
          [(0.08, 0.34), (0.34, 0.34), (0.34, 0.08)],
          [
            (-0.38, 0.14),
            (-0.24, 0.06),
            (-0.06, -0.04),
            (0.08, -0.20),
            (0.17, -0.38),
          ],
          [(-0.22, 0.38), (-0.38, 0.14), (-0.13, 0.04)],
        ];
      case 9: // Capricorn: horn, body and fish tail.
        return [
          [
            (-0.42, 0.34),
            (-0.26, 0.14),
            (-0.08, 0.20),
            (0.02, 0.36),
            (0.14, 0.36),
            (0.20, 0.06),
            (0.08, -0.10),
            (-0.12, -0.17),
            (-0.28, -0.08),
            (-0.34, -0.25),
            (-0.20, -0.38),
            (0.02, -0.38),
            (0.20, -0.25),
            (0.40, -0.32),
          ],
          [
            (0.20, 0.06),
            (0.38, 0.10),
            (0.43, -0.02),
            (0.36, -0.14),
            (0.20, -0.10),
          ],
        ];
      case 10: // Aquarius: two flowing parallel waves.
        return [
          [
            (-0.42, 0.19),
            (-0.24, 0.31),
            (-0.06, 0.19),
            (0.12, 0.31),
            (0.30, 0.19),
            (0.42, 0.26),
          ],
          [
            (-0.42, -0.13),
            (-0.24, -0.01),
            (-0.06, -0.13),
            (0.12, -0.01),
            (0.30, -0.13),
            (0.42, -0.06),
          ],
        ];
      case 11: // Pisces: opposing curves joined by a horizontal bar.
        return [
          _arc(-0.24, 0, 0.27, start: -math.pi / 2, end: math.pi / 2),
          _arc(0.24, 0, 0.27, start: math.pi / 2, end: math.pi * 1.5),
          [(-0.40, 0), (0.40, 0)],
        ];
      default:
        return const [];
    }
  }

  static List<_Point> _arc(
    double centerX,
    double centerY,
    double radius, {
    double start = 0,
    double end = math.pi * 2,
  }) {
    final segments = ((end - start).abs() * radius * 12).ceil().clamp(5, 32);
    return List<_Point>.generate(segments + 1, (index) {
      final angle = start + (end - start) * index / segments;
      return (
        centerX + math.cos(angle) * radius,
        centerY + math.sin(angle) * radius,
      );
    });
  }
}
