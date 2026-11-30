import 'dart:math' as math;

import 'package:astara/presentation/astara_3d/scene/astara_3d_zodiac_glyph_geometry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('individual glyph meshes match their 30-degree sign sector', () {
    for (
      var signIndex = 0;
      signIndex < Astara3dZodiacGlyphGeometry.glyphCount;
      signIndex++
    ) {
      final geometry = Astara3dZodiacGlyphGeometry.createSign(signIndex);
      final expectedAngle = (signIndex * 30 + 15) * math.pi / 180;
      var farthestAngleError = 0.0;
      var farthestRadiusError = 0.0;

      expect(geometry.vertices, isNotEmpty);
      expect(geometry.indices, isNotEmpty);

      for (var index = 0; index < geometry.vertices.length; index += 3) {
        final x = geometry.vertices[index];
        final z = geometry.vertices[index + 2];
        var angle = math.atan2(x, -z);
        if (angle < 0) angle += math.pi * 2;
        farthestAngleError = math.max(
          farthestAngleError,
          _angleDistance(angle, expectedAngle),
        );
        farthestRadiusError = math.max(
          farthestRadiusError,
          (math.sqrt(x * x + z * z) - Astara3dZodiacGlyphGeometry.labelRadius)
              .abs(),
        );
      }

      expect(
        farthestAngleError,
        lessThan(0.1),
        reason: 'Glyph $signIndex should stay within its sign sector.',
      );
      expect(
        farthestRadiusError,
        lessThan(0.5),
        reason: 'Glyph $signIndex should stay near the wheel label radius.',
      );
    }
  });

  test('creates glyph vertices around all twelve 30-degree sign centers', () {
    final geometry = Astara3dZodiacGlyphGeometry.create();
    final verticesPerSector = List<int>.filled(
      Astara3dZodiacGlyphGeometry.glyphCount,
      0,
    );
    final closestAnglePerSector = List<double>.filled(
      Astara3dZodiacGlyphGeometry.glyphCount,
      double.infinity,
    );
    final farthestRadiusErrorPerSector = List<double>.filled(
      Astara3dZodiacGlyphGeometry.glyphCount,
      0,
    );
    const sectorWidth = math.pi / 6;
    const firstSectorCenter = math.pi / 12;

    expect(geometry.vertices, isNotEmpty);
    expect(geometry.indices, isNotEmpty);
    expect(geometry.vertices.length % 3, 0);

    for (var index = 0; index < geometry.vertices.length; index += 3) {
      final x = geometry.vertices[index];
      final z = geometry.vertices[index + 2];
      var angle = math.atan2(x, -z);
      if (angle < 0) angle += math.pi * 2;

      final offset = (angle - firstSectorCenter + math.pi * 2) % (math.pi * 2);
      final sector =
          (offset / sectorWidth).round() %
          Astara3dZodiacGlyphGeometry.glyphCount;
      final center = firstSectorCenter + sector * sectorWidth;
      final angleError = _angleDistance(angle, center);
      final radius = math.sqrt(x * x + z * z);
      final radiusError = (radius - Astara3dZodiacGlyphGeometry.labelRadius)
          .abs();

      verticesPerSector[sector]++;
      closestAnglePerSector[sector] = math.min(
        closestAnglePerSector[sector],
        angleError,
      );
      farthestRadiusErrorPerSector[sector] = math.max(
        farthestRadiusErrorPerSector[sector],
        radiusError,
      );
    }

    for (
      var sector = 0;
      sector < Astara3dZodiacGlyphGeometry.glyphCount;
      sector++
    ) {
      expect(
        verticesPerSector[sector],
        greaterThan(0),
        reason: 'Sign sector $sector should contain glyph geometry.',
      );
      expect(
        closestAnglePerSector[sector],
        lessThan(0.1),
        reason: 'Sign sector $sector should be centered at 15° + 30° × index.',
      );
      expect(
        farthestRadiusErrorPerSector[sector],
        lessThan(0.5),
        reason: 'Sign sector $sector should stay near the zodiac wheel radius.',
      );
    }
  });

  test(
    'builds vertical, inward-facing glyphs across the zodiac inner wall',
    () {
      final geometry = Astara3dZodiacGlyphGeometry.createInterior();
      final sectorVertexCounts = List<int>.filled(
        Astara3dZodiacGlyphGeometry.glyphCount,
        0,
      );
      final minY = List<double>.filled(
        Astara3dZodiacGlyphGeometry.glyphCount,
        double.infinity,
      );
      final maxY = List<double>.filled(
        Astara3dZodiacGlyphGeometry.glyphCount,
        -double.infinity,
      );

      expect(geometry.vertices, isNotEmpty);
      expect(geometry.indices, isNotEmpty);
      expect(geometry.normals.length, geometry.vertices.length);

      for (var vertex = 0; vertex < geometry.vertices.length; vertex += 3) {
        final x = geometry.vertices[vertex];
        final y = geometry.vertices[vertex + 1];
        final z = geometry.vertices[vertex + 2];
        final radius = math.sqrt(x * x + z * z);
        final angle = math.atan2(x, -z);
        final inwardDot =
            geometry.normals[vertex] * x + geometry.normals[vertex + 2] * z;
        var sign = ((angle * 180 / math.pi - 15) / 30).round();
        sign %= Astara3dZodiacGlyphGeometry.glyphCount;
        if (sign < 0) sign += Astara3dZodiacGlyphGeometry.glyphCount;

        expect(
          radius,
          closeTo(Astara3dZodiacGlyphGeometry.interiorLabelRadius, 0.001),
        );
        expect(inwardDot, lessThan(0));
        sectorVertexCounts[sign]++;
        minY[sign] = math.min(minY[sign], y);
        maxY[sign] = math.max(maxY[sign], y);
      }

      for (
        var sign = 0;
        sign < Astara3dZodiacGlyphGeometry.glyphCount;
        sign++
      ) {
        expect(sectorVertexCounts[sign], greaterThan(0));
        expect(maxY[sign] - minY[sign], greaterThan(0.2), reason: 'sign $sign');
        expect(maxY[sign] - minY[sign], lessThan(0.7), reason: 'sign $sign');
      }

      for (var index = 0; index < geometry.indices.length; index += 3) {
        final a = geometry.indices[index] * 3;
        final b = geometry.indices[index + 1] * 3;
        final c = geometry.indices[index + 2] * 3;
        final ab = <double>[
          geometry.vertices[b] - geometry.vertices[a],
          geometry.vertices[b + 1] - geometry.vertices[a + 1],
          geometry.vertices[b + 2] - geometry.vertices[a + 2],
        ];
        final ac = <double>[
          geometry.vertices[c] - geometry.vertices[a],
          geometry.vertices[c + 1] - geometry.vertices[a + 1],
          geometry.vertices[c + 2] - geometry.vertices[a + 2],
        ];
        final winding = <double>[
          ab[1] * ac[2] - ab[2] * ac[1],
          ab[2] * ac[0] - ab[0] * ac[2],
          ab[0] * ac[1] - ab[1] * ac[0],
        ];
        final normal = <double>[
          geometry.normals[a] + geometry.normals[b] + geometry.normals[c],
          geometry.normals[a + 1] +
              geometry.normals[b + 1] +
              geometry.normals[c + 1],
          geometry.normals[a + 2] +
              geometry.normals[b + 2] +
              geometry.normals[c + 2],
        ];
        expect(
          winding[0] * normal[0] +
              winding[1] * normal[1] +
              winding[2] * normal[2],
          greaterThan(0),
        );
      }
    },
  );

  test('builds only the requested sign glyph on the zodiac inner wall', () {
    for (
      var signIndex = 0;
      signIndex < Astara3dZodiacGlyphGeometry.glyphCount;
      signIndex++
    ) {
      final geometry = Astara3dZodiacGlyphGeometry.createInterior(
        signIndex: signIndex,
      );
      final centerAngle = (signIndex * 30 + 15) * math.pi / 180;

      expect(geometry.vertices, isNotEmpty, reason: 'Sign $signIndex');
      expect(geometry.indices, isNotEmpty, reason: 'Sign $signIndex');
      expect(
        geometry.normals.length,
        geometry.vertices.length,
        reason: 'Sign $signIndex',
      );

      for (var vertex = 0; vertex < geometry.vertices.length; vertex += 3) {
        var angle = math.atan2(
          geometry.vertices[vertex],
          -geometry.vertices[vertex + 2],
        );
        if (angle < 0) angle += math.pi * 2;
        expect(
          _angleDistance(angle, centerAngle),
          lessThan(0.1),
          reason: 'Sign $signIndex must not contain neighboring glyphs.',
        );
      }
    }
  });

  test('keeps interior glyph strokes within the zodiac band height', () {
    final geometry = Astara3dZodiacGlyphGeometry.createInterior();

    for (var vertex = 0; vertex < geometry.vertices.length; vertex += 3) {
      expect(
        geometry.vertices[vertex + 1],
        inInclusiveRange(-0.35, 0.25),
        reason: 'Interior sign glyphs must stay within the raised zodiac band.',
      );
    }
  });
}

double _angleDistance(double left, double right) {
  final difference = (left - right).abs();
  return math.min(difference, math.pi * 2 - difference);
}
