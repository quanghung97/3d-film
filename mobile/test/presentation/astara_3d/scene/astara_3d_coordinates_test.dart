import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_coordinates.dart';

void main() {
  group('Astara3dCoordinates.planetPosition', () {
    test('uses degree and arc minutes within the reported sign', () {
      final position = Astara3dCoordinates.planetPosition(
        sign: ZodiacSign.aries,
        degree: '14°26′',
      );

      expect(position, isNotNull);
      const longitude = (14 + 26 / 60) * math.pi / 180;
      const expectedNatalOrbitRadius = 4.26;
      expect(Astara3dCoordinates.natalOrbitRadius, expectedNatalOrbitRadius);
      expect(
        position!.$1,
        closeTo(expectedNatalOrbitRadius * math.sin(longitude), 0.0001),
      );
      expect(
        position.$3,
        closeTo(-expectedNatalOrbitRadius * math.cos(longitude), 0.0001),
      );
    });

    test('places the ascendant at its reported degree inside its sign', () {
      final position = Astara3dCoordinates.planetPosition(
        sign: ZodiacSign.leo,
        degree: '12°30′',
        radius: 4.9,
      );

      expect(position, isNotNull);
      const longitude = (4 * 30 + 12.5) * math.pi / 180;
      expect(position!.$1, closeTo(4.9 * math.sin(longitude), 0.0001));
      expect(position.$3, closeTo(-4.9 * math.cos(longitude), 0.0001));
    });

    test('parses seconds and decimal degree values', () {
      expect(
        Astara3dCoordinates.parseDegree('12°30\'00"'),
        closeTo(12.5, 0.0001),
      );
      expect(Astara3dCoordinates.parseDegree('12.5'), closeTo(12.5, 0.0001));
      expect(Astara3dCoordinates.parseDegree('12,5'), closeTo(12.5, 0.0001));
    });

    test('omits missing, malformed, out-of-range and unknown sign data', () {
      expect(
        Astara3dCoordinates.planetPosition(
          sign: ZodiacSign.aries,
          degree: null,
        ),
        isNull,
      );
      expect(Astara3dCoordinates.parseDegree('14°60′'), isNull);
      expect(Astara3dCoordinates.parseDegree('30°'), isNull);
      expect(
        Astara3dCoordinates.planetPosition(
          sign: ZodiacSign.unknown,
          degree: '14°26′',
        ),
        isNull,
      );
      expect(
        Astara3dCoordinates.planetPosition(
          sign: ZodiacSign.leo,
          degree: '14°60′',
        ),
        isNull,
      );
    });
  });
}
