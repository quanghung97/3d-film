import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_demo_layout.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_zodiac_signature_geometry.dart';
import 'package:thermion_dart/thermion_dart.dart';

void main() {
  group('Astara3dZodiacSignatureGeometry', () {
    test('ports all twelve source signatures in zodiac order', () {
      const expectedNames = [
        'Aries',
        'Taurus',
        'Gemini',
        'Cancer',
        'Leo',
        'Virgo',
        'Libra',
        'Scorpio',
        'Sagittarius',
        'Capricorn',
        'Aquarius',
        'Pisces',
      ];
      const expectedElements = [
        'fire',
        'earth',
        'air',
        'water',
        'fire',
        'earth',
        'air',
        'water',
        'fire',
        'earth',
        'air',
        'water',
      ];

      expect(Astara3dZodiacSignatureGeometry.signatures, hasLength(12));
      expect(
        Astara3dZodiacSignatureGeometry.signatures.map((sign) => sign.index),
        List<int>.generate(12, (index) => index),
      );
      expect(
        Astara3dZodiacSignatureGeometry.signatures.map((sign) => sign.name),
        expectedNames,
      );
      expect(
        Astara3dZodiacSignatureGeometry.signatures.map((sign) => sign.element),
        expectedElements,
      );
    });

    test('preserves the demo Aries and Taurus stroke coordinates', () {
      const expectedAries = <List<(double, double)>>[
        [(-0.42, 0.27), (-0.22, 0.33), (0, 0.18), (0.22, 0.33), (0.42, 0.27)],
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
        [(-0.2, 0.17), (-0.14, -0.02), (0, -0.1), (0.14, -0.02), (0.2, 0.17)],
        [
          (-0.14, -0.02),
          (-0.2, -0.2),
          (-0.12, -0.38),
          (0, -0.43),
          (0.12, -0.38),
          (0.2, -0.2),
          (0.14, -0.02),
        ],
        [(-0.12, -0.38), (-0.29, -0.48)],
        [(0.12, -0.38), (0.29, -0.48)],
      ];
      const expectedTaurus = <List<(double, double)>>[
        [
          (-0.38, 0.34),
          (-0.25, 0.44),
          (-0.12, 0.39),
          (-0.05, 0.25),
          (0, 0.17),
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
          (0, 0.12),
          (-0.23, 0.02),
        ],
        [(-0.1, -0.46), (-0.16, -0.53)],
        [(0.1, -0.46), (0.16, -0.53)],
      ];

      expect(
        Astara3dZodiacSignatureGeometry.signatures[0].strokes,
        expectedAries,
      );
      expect(
        Astara3dZodiacSignatureGeometry.signatures[1].strokes,
        expectedTaurus,
      );
    });

    test('projects all twelve illustrations onto the flat zodiac sectors', () {
      const centerRadius = 4.6;
      const height = 0.05;
      for (var signIndex = 0; signIndex < 12; signIndex++) {
        final geometry = Astara3dZodiacSignatureGeometry.createFlatSign(
          signIndex,
          centerRadius: centerRadius,
          height: height,
        );
        final vertexCount = geometry.vertices.length ~/ 3;
        var centerX = 0.0;
        var centerZ = 0.0;
        var minRadius = double.infinity;
        var maxRadius = 0.0;

        expect(geometry.primitiveType, PrimitiveType.TRIANGLES);
        expect(vertexCount, greaterThan(0));
        expect(geometry.vertices.length % 3, 0);
        expect(geometry.normals.length, geometry.vertices.length);
        expect(geometry.indices.length % 3, 0);
        for (final index in geometry.indices) {
          expect(index, inInclusiveRange(0, vertexCount - 1));
        }

        for (var offset = 0; offset < geometry.vertices.length; offset += 3) {
          final x = geometry.vertices[offset];
          final y = geometry.vertices[offset + 1];
          final z = geometry.vertices[offset + 2];
          final radius = math.sqrt(x * x + z * z);

          expect(x.isFinite && y.isFinite && z.isFinite, isTrue);
          expect(y, closeTo(height, 1e-9));
          expect(radius, inInclusiveRange(3.84, 5.2));
          expect(geometry.normals[offset], closeTo(0, 1e-9));
          expect(geometry.normals[offset + 1], closeTo(1, 1e-9));
          expect(geometry.normals[offset + 2], closeTo(0, 1e-9));
          minRadius = math.min(minRadius, radius);
          maxRadius = math.max(maxRadius, radius);
          centerX += x;
          centerZ += z;
        }

        final centerLongitude = _longitudeDegrees(centerX, centerZ);
        expect(
          _angleDistanceDegrees(
            centerLongitude,
            Astara3dZodiacSignatureGeometry.centerLongitudeDegrees(signIndex),
          ),
          lessThan(1),
        );
        expect(minRadius, lessThan(centerRadius));
        expect(maxRadius, greaterThan(centerRadius));
      }
    });

    test('flat zodiac signatures reject invalid placement values', () {
      expect(
        () => Astara3dZodiacSignatureGeometry.createFlatSign(-1),
        throwsRangeError,
      );
      expect(
        () => Astara3dZodiacSignatureGeometry.createFlatSign(12),
        throwsRangeError,
      );
      expect(
        () => Astara3dZodiacSignatureGeometry.createFlatSign(0, scale: 0),
        throwsArgumentError,
      );
      expect(
        () => Astara3dZodiacSignatureGeometry.createFlatSign(
          0,
          strokeWidth: double.nan,
        ),
        throwsArgumentError,
      );
    });

    test('adds animated small stars to all twelve sign illustrations', () {
      final stars = Astara3dZodiacSignatureGeometry.createFlatStars();
      expect(stars.vertices, isNotEmpty);
      expect(stars.indices, isNotEmpty);
      expect(stars.colors.length, stars.vertices.length ~/ 3 * 4);
      const scale = Astara3dDemoLayout.scale;
      const figureScale = 0.72 * scale;
      const centerRadius = (5.25 + 7.08) / 2 * scale;
      const angle = 15 * math.pi / 180;
      const radial = centerRadius + 0.27 * figureScale;
      const tangent = -0.42 * figureScale;
      expect(
        stars.vertices[0],
        closeTo(math.sin(angle) * radial + math.cos(angle) * tangent, 0.00001),
      );
      expect(
        stars.vertices[2],
        closeTo(-math.cos(angle) * radial + math.sin(angle) * tangent, 0.00001),
      );
      final signsWithStars = <int>{};
      for (var i = 0; i < stars.vertices.length; i += 3) {
        final longitude = _longitudeDegrees(
          stars.vertices[i],
          stars.vertices[i + 2],
        );
        signsWithStars.add((longitude / 30).floor().clamp(0, 11));
      }
      expect(signsWithStars, hasLength(12));
      final initialColors = Float32List.fromList(stars.colors);
      Astara3dZodiacSignatureGeometry.writeFlatStarColors(stars.colors, 1.2);
      expect(stars.colors, isNot(equals(initialColors)));
    });

    test('centers every curved signature in its 0–15 degree belt sector', () {
      for (var signIndex = 0; signIndex < 12; signIndex++) {
        final geometry = Astara3dZodiacSignatureGeometry.createSign(signIndex);
        final vertexCount = geometry.vertices.length ~/ 3;
        var centerX = 0.0;
        var centerY = 0.0;
        var centerZ = 0.0;

        expect(geometry.primitiveType, PrimitiveType.TRIANGLES);
        expect(vertexCount, greaterThan(0));
        expect(geometry.vertices.length % 3, 0);
        expect(geometry.normals.length, geometry.vertices.length);
        expect(geometry.indices.length % 3, 0);
        for (final index in geometry.indices) {
          expect(index, inInclusiveRange(0, vertexCount - 1));
        }

        for (var offset = 0; offset < geometry.vertices.length; offset += 3) {
          final x = geometry.vertices[offset];
          final y = geometry.vertices[offset + 1];
          final z = geometry.vertices[offset + 2];
          final radius = math.sqrt(x * x + y * y + z * z);
          final longitude = _longitudeDegrees(x, z);
          final latitude = math.asin(y / radius) * 180 / math.pi;
          final normalX = geometry.normals[offset];
          final normalY = geometry.normals[offset + 1];
          final normalZ = geometry.normals[offset + 2];

          expect(x.isFinite && y.isFinite && z.isFinite, isTrue);
          expect(radius, closeTo(6.75, 0.0001));
          expect(
            _angleDistanceDegrees(
              longitude,
              Astara3dZodiacSignatureGeometry.centerLongitudeDegrees(signIndex),
            ),
            lessThan(5),
          );
          expect(latitude, inInclusiveRange(0, 15));
          expect(
            math.sqrt(
              normalX * normalX + normalY * normalY + normalZ * normalZ,
            ),
            closeTo(1, 0.0001),
          );
          expect(
            (x * normalX + y * normalY + z * normalZ) / radius,
            lessThan(-0.999),
          );
          centerX += x;
          centerY += y;
          centerZ += z;
        }

        final centerLongitude = _longitudeDegrees(centerX, centerZ);
        final centerLatitude =
            math.asin(
              centerY /
                  math.sqrt(
                    centerX * centerX + centerY * centerY + centerZ * centerZ,
                  ),
            ) *
            180 /
            math.pi;
        expect(
          _angleDistanceDegrees(
            centerLongitude,
            Astara3dZodiacSignatureGeometry.centerLongitudeDegrees(signIndex),
          ),
          lessThan(1),
        );
        expect(centerLatitude, closeTo(7.5, 1));
      }
    });

    test(
      'uses inward-facing ribbon winding and rejects invalid sign indexes',
      () {
        final geometry = Astara3dZodiacSignatureGeometry.createSign(0);
        for (var offset = 0; offset < geometry.indices.length; offset += 3) {
          final first = geometry.indices[offset] * 3;
          final second = geometry.indices[offset + 1] * 3;
          final third = geometry.indices[offset + 2] * 3;
          final ax = geometry.vertices[first];
          final ay = geometry.vertices[first + 1];
          final az = geometry.vertices[first + 2];
          final abx = geometry.vertices[second] - ax;
          final aby = geometry.vertices[second + 1] - ay;
          final abz = geometry.vertices[second + 2] - az;
          final acx = geometry.vertices[third] - ax;
          final acy = geometry.vertices[third + 1] - ay;
          final acz = geometry.vertices[third + 2] - az;
          final crossX = aby * acz - abz * acy;
          final crossY = abz * acx - abx * acz;
          final crossZ = abx * acy - aby * acx;
          final centroidX =
              (ax + geometry.vertices[second] + geometry.vertices[third]) / 3;
          final centroidY =
              (ay +
                  geometry.vertices[second + 1] +
                  geometry.vertices[third + 1]) /
              3;
          final centroidZ =
              (az +
                  geometry.vertices[second + 2] +
                  geometry.vertices[third + 2]) /
              3;

          expect(
            crossX * centroidX + crossY * centroidY + crossZ * centroidZ,
            lessThan(0),
          );
        }

        expect(
          () => Astara3dZodiacSignatureGeometry.createSign(-1),
          throwsRangeError,
        );
        expect(
          () => Astara3dZodiacSignatureGeometry.createSign(12),
          throwsRangeError,
        );
      },
    );
  });
}

double _longitudeDegrees(double x, double z) {
  final longitude = math.atan2(x, -z) * 180 / math.pi;
  return (longitude % 360 + 360) % 360;
}

double _angleDistanceDegrees(double first, double second) {
  final difference = (first - second).abs() % 360;
  return math.min(difference, 360 - difference);
}
