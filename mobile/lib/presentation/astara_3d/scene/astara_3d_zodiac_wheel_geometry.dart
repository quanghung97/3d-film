import 'dart:math' as math;

import 'package:astara/domain/astrology/entities/zodiac_sign.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_chart.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_demo_layout.dart';
import 'package:thermion_dart/thermion_dart.dart';

/// Builds the restrained Filament dial used by the zodiac and nakshatra layers.
abstract final class Astara3dZodiacWheelGeometry {
  static const sectorCount = 12;
  static const circleSegments = 240;

  // These are Filament world units, scaled from ban-giao's 58.6-unit outer
  // radius to 5.2. They are not Flutter layout dimensions.
  static const innerRadius = Astara3dDemoLayout.zodiacInnerRadius;
  static const outerRadius = 5.2;
  static const mainOrbitRadius = 4.26;
  static const maxRadius = 6.21;

  static const hubInnerRadius = 2.26;
  static const hubOuterRadius = 2.86;
  static const houseNumberRadius = 2.59;

  // W1's ornamental house-guide span (8–22 on a 48-unit wheel), scaled to
  // this Filament wheel's 5.2-unit outer radius. It is decorative, not a cusp.
  static const houseGuideInnerRadius = outerRadius * 8 / 48;
  static const houseGuideOuterRadius = outerRadius * 22 / 48;

  static const _discRadius = outerRadius + 0.07;
  // Lift sign fills over the backdrop and outlines over the fills to avoid
  // depth conflicts while keeping all three on the same zodiac plane.
  static const _fillPlaneHeight = Astara3dDemoLayout.zodiacHeight - 0.002;
  static const _signSectorInnerRadius = Astara3dDemoLayout.zodiacInnerRadius;
  static const signSectorPlaneHeight = Astara3dDemoLayout.zodiacHeight;
  static const _planeHeight = Astara3dDemoLayout.zodiacLineHeight;
  static const _houseNumberRadialSpacing = 0.24;
  static const _ringWidth = 0.006;
  static const _outerRingWidth = 0.008;
  static const _spokeWidth = 0.004;
  static const _tickWidth = 0.004;

  /// Returns only source-backed house signs that the chart wheel can place.
  static Map<int, ZodiacSign> houseSignRecords(
    Iterable<Astara3dHouse> houses, {
    required bool birthTimeVerified,
  }) {
    if (!birthTimeVerified) return const <int, ZodiacSign>{};

    final signs = <int, ZodiacSign>{};
    for (final house in houses) {
      final sign = house.sign;
      if (house.number < 1 ||
          house.number > sectorCount ||
          sign == null ||
          sign == ZodiacSign.unknown ||
          sign.index >= sectorCount) {
        continue;
      }
      signs.putIfAbsent(house.number, () => sign);
    }
    return Map.unmodifiable(signs);
  }

  /// Returns a single continuous low-opacity backdrop, without blue sector tiles.
  ///
  /// The caller supplies the dark navy blended material, matching the source
  /// dial's translucent disc. Color-tinted sign sectors are drawn over this disc.
  static Geometry createSectorFills() {
    final vertices = <double>[0, _fillPlaneHeight, 0];
    final indices = <int>[];

    for (var segment = 0; segment <= circleSegments; segment++) {
      final angle = segment * math.pi * 2 / circleSegments;
      vertices.addAll([
        math.sin(angle) * _discRadius,
        _fillPlaneHeight,
        -math.cos(angle) * _discRadius,
      ]);
    }

    for (var segment = 0; segment < circleSegments; segment++) {
      indices.addAll([0, segment + 1, segment + 2]);
    }

    return Geometry(Float32List.fromList(vertices), indices);
  }

  /// Returns one source-aligned 30-degree sign-color wedge in the outer dial.
  static Geometry createSignSector(int signIndex) {
    RangeError.checkValueInInterval(signIndex, 0, sectorCount - 1, 'signIndex');
    final vertices = <double>[];
    final indices = <int>[];
    const segmentCount = circleSegments ~/ sectorCount;
    final startAngle = signIndex * math.pi * 2 / sectorCount;

    for (var segment = 0; segment <= segmentCount; segment++) {
      final angle = startAngle + segment * math.pi * 2 / circleSegments;
      final sinAngle = math.sin(angle);
      final cosAngle = math.cos(angle);
      vertices.addAll([
        sinAngle * _signSectorInnerRadius,
        signSectorPlaneHeight,
        -cosAngle * _signSectorInnerRadius,
        sinAngle * outerRadius,
        signSectorPlaneHeight,
        -cosAngle * outerRadius,
      ]);
    }

    for (var segment = 0; segment < segmentCount; segment++) {
      final innerStart = segment * 2;
      final outerStart = innerStart + 1;
      final innerEnd = innerStart + 2;
      final outerEnd = innerStart + 3;
      indices.addAll([
        innerStart,
        innerEnd,
        outerEnd,
        innerStart,
        outerEnd,
        outerStart,
      ]);
    }

    return Geometry(Float32List.fromList(vertices), indices);
  }

  /// Returns a chart-space outline for the rendered 30-degree sign wedge.
  static List<(double, double, double)> signSectorOutlinePoints(int signIndex) {
    RangeError.checkValueInInterval(signIndex, 0, sectorCount - 1, 'signIndex');
    const segmentCount = circleSegments ~/ sectorCount;
    final startAngle = signIndex * math.pi * 2 / sectorCount;
    final endAngle = (signIndex + 1) * math.pi * 2 / sectorCount;
    (double, double, double) point(double angle, double radius) => (
      math.sin(angle) * radius,
      signSectorPlaneHeight,
      -math.cos(angle) * radius,
    );

    return List.unmodifiable([
      point(startAngle, _signSectorInnerRadius),
      for (var segment = 0; segment <= segmentCount; segment++)
        point(
          startAngle + (endAngle - startAngle) * segment / segmentCount,
          outerRadius,
        ),
      point(endAngle, _signSectorInnerRadius),
      for (var segment = segmentCount - 1; segment >= 0; segment--)
        point(
          startAngle + (endAngle - startAngle) * segment / segmentCount,
          _signSectorInnerRadius,
        ),
    ]);
  }

  /// Returns the data-bearing zodiac boundaries and verified house numerals.
  static Geometry create({
    Map<int, ZodiacSign> houseSigns = const <int, ZodiacSign>{},
  }) {
    final vertices = <double>[];
    final indices = <int>[];

    void addQuad(
      (double, double, double) a,
      (double, double, double) b,
      (double, double, double) c,
      (double, double, double) d,
    ) {
      final start = vertices.length ~/ 3;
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
      indices.addAll([
        start,
        start + 1,
        start + 2,
        start,
        start + 2,
        start + 3,
      ]);
    }

    (double, double, double) point(double angle, double radius) =>
        (math.sin(angle) * radius, _planeHeight, -math.cos(angle) * radius);

    void addRing(double radius, double width) {
      for (var segment = 0; segment < circleSegments; segment++) {
        final startAngle = segment * math.pi * 2 / circleSegments;
        final endAngle = (segment + 1) * math.pi * 2 / circleSegments;
        addQuad(
          point(startAngle, radius - width / 2),
          point(endAngle, radius - width / 2),
          point(endAngle, radius + width / 2),
          point(startAngle, radius + width / 2),
        );
      }
    }

    void addRadial(
      double angle,
      double startRadius,
      double endRadius,
      double width,
    ) {
      final tangentX = math.cos(angle) * width / 2;
      final tangentZ = math.sin(angle) * width / 2;
      final inner = point(angle, startRadius);
      final outer = point(angle, endRadius);
      addQuad(
        (inner.$1 - tangentX, inner.$2, inner.$3 - tangentZ),
        (inner.$1 + tangentX, inner.$2, inner.$3 + tangentZ),
        (outer.$1 + tangentX, outer.$2, outer.$3 + tangentZ),
        (outer.$1 - tangentX, outer.$2, outer.$3 - tangentZ),
      );
    }

    // The two edges bound the twelve data-bearing sign sectors.
    addRing(innerRadius, _ringWidth);
    addRing(outerRadius, _outerRingWidth);

    // 30-degree boundaries preserve the exact twelve equal zodiac sectors.
    for (var sector = 0; sector < sectorCount; sector++) {
      final angle = sector * math.pi * 2 / sectorCount;
      addRadial(angle, innerRadius, outerRadius, _spokeWidth);
    }

    _appendRomanNumerals(vertices, indices, houseSigns);

    return Geometry(Float32List.fromList(vertices), indices);
  }

  /// Builds the Natal data track and its six-degree longitude marks.
  static Geometry createNatalTrack() {
    final vertices = <double>[];
    final indices = <int>[];
    void addQuad(List<(double, double, double)> points) {
      final first = vertices.length ~/ 3;
      for (final point in points) {
        vertices.addAll([point.$1, point.$2, point.$3]);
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

    (double, double, double) point(
      double angle,
      double radius,
      double height,
    ) => (math.sin(angle) * radius, height, -math.cos(angle) * radius);
    const radius = Astara3dDemoLayout.natalRadius;
    const height = Astara3dDemoLayout.natalTrackHeight;
    const ringHalfWidth = 0.007 * Astara3dDemoLayout.scale;
    for (var segment = 0; segment < circleSegments; segment++) {
      final start = segment * math.pi * 2 / circleSegments;
      final end = (segment + 1) * math.pi * 2 / circleSegments;
      addQuad([
        point(start, radius - ringHalfWidth, height),
        point(end, radius - ringHalfWidth, height),
        point(end, radius + ringHalfWidth, height),
        point(start, radius + ringHalfWidth, height),
      ]);
    }
    // The tick lift avoids z-fighting where it crosses the track surface.
    const tickHeight = height + 0.002;
    for (var degree = 0; degree < 360; degree += 6) {
      final angle = degree * math.pi / 180;
      final major = degree % 30 == 0;
      final inner = (major ? 4.82 : 5.035) * Astara3dDemoLayout.scale;
      final outer = (major ? 5.105 : 5.078) * Astara3dDemoLayout.scale;
      final tangentX = math.cos(angle) * _tickWidth / 2;
      final tangentZ = math.sin(angle) * _tickWidth / 2;
      final a = point(angle, inner, tickHeight);
      final b = point(angle, outer, tickHeight);
      addQuad([
        (a.$1 - tangentX, tickHeight, a.$3 - tangentZ),
        (a.$1 + tangentX, tickHeight, a.$3 + tangentZ),
        (b.$1 + tangentX, tickHeight, b.$3 + tangentZ),
        (b.$1 - tangentX, tickHeight, b.$3 - tangentZ),
      ]);
    }
    return Geometry(Float32List.fromList(vertices), indices);
  }

  /// Places a numeral only when its source record provides a known sign.
  static double? houseNumberRadiusFor(
    int houseNumber,
    Map<int, ZodiacSign> houseSigns,
  ) {
    if (houseNumber < 1 || houseNumber > sectorCount) return null;
    final sign = houseSigns[houseNumber];
    if (sign == null ||
        sign == ZodiacSign.unknown ||
        sign.index >= sectorCount) {
      return null;
    }
    final housesInSign = [
      for (final entry in houseSigns.entries)
        if (entry.value == sign) entry.key,
    ]..sort();
    if (housesInSign.length > 3) return null;
    final placeIndex = housesInSign.indexOf(houseNumber);
    final radialOffset =
        (placeIndex - (housesInSign.length - 1) / 2) *
        _houseNumberRadialSpacing;
    return houseNumberRadius + radialOffset;
  }

  /// Returns twelve non-pickable radial guides for the slow-moving inner dial.
  /// These are ornamental animation guides; source house divisions stay fixed.
  static Geometry createAmbientHouseGuides() {
    final vertices = <double>[];
    final indices = <int>[];
    const lineWidth = 0.006;
    const planeHeight = _planeHeight + 0.018;

    for (var guide = 0; guide < sectorCount; guide++) {
      final angle = guide * math.pi * 2 / sectorCount;
      final tangentX = math.cos(angle) * lineWidth / 2;
      final tangentZ = math.sin(angle) * lineWidth / 2;
      final startX = math.sin(angle) * houseGuideInnerRadius;
      final startZ = -math.cos(angle) * houseGuideInnerRadius;
      final endX = math.sin(angle) * houseGuideOuterRadius;
      final endZ = -math.cos(angle) * houseGuideOuterRadius;
      final first = vertices.length ~/ 3;
      vertices.addAll([
        startX - tangentX,
        planeHeight,
        startZ - tangentZ,
        startX + tangentX,
        planeHeight,
        startZ + tangentZ,
        endX + tangentX,
        planeHeight,
        endZ + tangentZ,
        endX - tangentX,
        planeHeight,
        endZ - tangentZ,
      ]);
      indices.addAll([
        first,
        first + 1,
        first + 2,
        first,
        first + 2,
        first + 3,
      ]);
    }

    return Geometry(Float32List.fromList(vertices), indices);
  }

  static void _appendRomanNumerals(
    List<double> vertices,
    List<int> indices,
    Map<int, ZodiacSign> houseSigns,
  ) {
    const numerals = [
      'I',
      'II',
      'III',
      'IV',
      'V',
      'VI',
      'VII',
      'VIII',
      'IX',
      'X',
      'XI',
      'XII',
    ];
    const letterWidth = 0.12;
    const numeralHeight = 0.22;
    const lineWidth = 0.008;

    for (var index = 0; index < numerals.length; index++) {
      final houseNumber = index + 1;
      final sign = houseSigns[houseNumber];
      final radius = houseNumberRadiusFor(houseNumber, houseSigns);
      if (sign == null || radius == null) continue;
      final signIndex = sign.index;
      final angle = (signIndex * 30 + 15) * math.pi / 180;
      final centerX = math.sin(angle) * radius;
      final centerZ = -math.cos(angle) * radius;
      final numeral = numerals[index];
      final width = numeral.length * letterWidth;
      final left = -width / 2;
      for (var letterIndex = 0; letterIndex < numeral.length; letterIndex++) {
        final x = left + (letterIndex + 0.5) * letterWidth;
        final glyph = _romanGlyph(numeral[letterIndex], x, numeralHeight);
        for (final stroke in glyph) {
          _appendLocalStroke(
            vertices,
            indices,
            centerX,
            centerZ,
            angle,
            stroke.$1,
            stroke.$2,
            lineWidth,
          );
        }
      }
    }
  }

  static List<((double, double), (double, double))> _romanGlyph(
    String letter,
    double centerX,
    double height,
  ) {
    final top = -height / 2;
    final bottom = height / 2;
    final left = centerX - 0.042;
    final right = centerX + 0.042;
    switch (letter) {
      case 'I':
        return [
          ((left, top), (right, top)),
          ((centerX, top), (centerX, bottom)),
          ((left, bottom), (right, bottom)),
        ];
      case 'V':
        return [
          ((left, top), (centerX, bottom)),
          ((centerX, bottom), (right, top)),
        ];
      case 'X':
        return [((left, top), (right, bottom)), ((right, top), (left, bottom))];
      default:
        return const [];
    }
  }

  static void _appendLocalStroke(
    List<double> vertices,
    List<int> indices,
    double centerX,
    double centerZ,
    double angle,
    (double, double) start,
    (double, double) end,
    double width,
  ) {
    final dx = end.$1 - start.$1;
    final dy = end.$2 - start.$2;
    final length = math.sqrt(dx * dx + dy * dy);
    if (length == 0) return;

    final halfWidth = width / 2;
    final tangentX = -dy / length * halfWidth;
    final tangentY = dx / length * halfWidth;

    (double, double, double) worldPoint(double x, double y) => (
      centerX + math.cos(angle) * x + math.sin(angle) * y,
      _planeHeight,
      centerZ + math.sin(angle) * x - math.cos(angle) * y,
    );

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
}
