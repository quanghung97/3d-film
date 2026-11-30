import 'dart:math' as math;
import 'dart:ui';

import 'package:astara/presentation/astara_3d/scene/astara_3d_natal_nakshatra_framing.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_nakshatra_geometry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const safeRect = Rect.fromLTRB(0.1, 0.1, 0.85, 0.85);
  const portraitSafeRect = Rect.fromLTRB(0.02, 0.27, 0.98, 0.82);

  group('Astara3dNatalNakshatraFraming', () {
    for (final planet in [
      (name: 'Sun', orbitRadius: 3.36, visualRadius: 0.111),
      (name: 'Ketu', orbitRadius: 1.21, visualRadius: 0.035),
    ]) {
      for (final horizontalFov in [40.0, 28.0, 26.0]) {
        test('keeps ${planet.name} and at least 70% of Uttara Phalguni visible '
            'at ${horizontalFov.toInt()} degree horizontal FOV', () {
          final result = Astara3dNatalNakshatraFraming.frame(
            planetLongitudeDegrees: 146.7,
            planetOrbitRadius: planet.orbitRadius,
            planetHeight: planet.orbitRadius * math.tan(15 * math.pi / 180),
            planetVisualRadius: planet.visualRadius,
            nakshatraIndex: 11,
            horizontalFieldOfViewDegrees: horizontalFov,
            verticalFieldOfViewDegrees: 48,
            safeRectNormalized: safeRect,
          );

          expect(result.planetVisible, isTrue);
          expect(result.visibleFraction, greaterThanOrEqualTo(0.7));
          expect(result.visibleSegmentFraction, greaterThanOrEqualTo(0.7));
          expect(result.visibleNodeCount, greaterThan(0));
          expect(
            result.totalNodeCount,
            Astara3dNakshatraGeometry.patternForIndex(11).points.length,
          );
          expect(
            result.visibleFraction,
            closeTo(result.visibleNodeCount / result.totalNodeCount, 1e-12),
          );
          expect(result.patternScale, inInclusiveRange(0.5, 1));
          expect(result.lookLongitudeDegrees, inInclusiveRange(0, 360));
        });
      }

      for (final horizontalFov in [22.0, 26.0, 28.0]) {
        test('fits ${planet.name} in a portrait-safe rect at '
            '${horizontalFov.toInt()} degree horizontal FOV', () {
          final result = Astara3dNatalNakshatraFraming.frame(
            planetLongitudeDegrees: 146.7,
            planetOrbitRadius: planet.orbitRadius,
            planetHeight: planet.orbitRadius * math.tan(15 * math.pi / 180),
            planetVisualRadius: planet.visualRadius,
            nakshatraIndex: 11,
            horizontalFieldOfViewDegrees: horizontalFov,
            verticalFieldOfViewDegrees: 48,
            safeRectNormalized: portraitSafeRect,
          );

          expect(result.planetVisible, isTrue);
          expect(result.visibleFraction, greaterThanOrEqualTo(0.7));
          expect(result.visibleSegmentFraction, greaterThanOrEqualTo(0.7));
        });
      }
    }

    test('keeps the sign midpoint when all three targets already fit', () {
      final result = Astara3dNatalNakshatraFraming.frame(
        planetLongitudeDegrees: 146.7,
        planetOrbitRadius: 3.36,
        planetHeight: 3.36 * math.tan(15 * math.pi / 180),
        planetVisualRadius: 0.111,
        nakshatraIndex: 11,
        horizontalFieldOfViewDegrees: 48,
        verticalFieldOfViewDegrees: 48,
        safeRectNormalized: safeRect,
      );

      expect(result.lookLongitudeDegrees, closeTo(140.85, 0.1));
      expect(result.patternScale, 1);
      expect(result.planetVisible, isTrue);
      expect(result.visibleFraction, greaterThanOrEqualTo(0.7));
      expect(result.visibleSegmentFraction, greaterThanOrEqualTo(0.7));
      expect(result.signSignatureVisible, isTrue);
    });

    test('shrinks the pattern around its fixed Nakshatra center', () {
      const nakshatraCenterLongitude = 12.5 * 360 / 27;
      final result = Astara3dNatalNakshatraFraming.frame(
        planetLongitudeDegrees: nakshatraCenterLongitude,
        planetOrbitRadius: 3.36,
        planetHeight: 3.36 * math.tan(15 * math.pi / 180),
        planetVisualRadius: 0.111,
        nakshatraIndex: 12,
        horizontalFieldOfViewDegrees: 4.5,
        verticalFieldOfViewDegrees: 48,
      );

      expect(result.patternScale, lessThan(1));
      expect(result.planetVisible, isTrue);
      expect(result.visibleFraction, greaterThanOrEqualTo(0.7));
      expect(result.visibleSegmentFraction, greaterThanOrEqualTo(0.7));
      expect(
        _angularDistance(result.lookLongitudeDegrees, nakshatraCenterLongitude),
        lessThan(2),
      );
    });

    test('wraps candidate longitudes safely across 0 and 360 degrees', () {
      final beforeZero = Astara3dNatalNakshatraFraming.frame(
        planetLongitudeDegrees: 359.9,
        planetOrbitRadius: 3.36,
        planetHeight: 3.36 * math.tan(15 * math.pi / 180),
        planetVisualRadius: 0.111,
        nakshatraIndex: 26,
        horizontalFieldOfViewDegrees: 40,
        verticalFieldOfViewDegrees: 48,
      );
      final afterZero = Astara3dNatalNakshatraFraming.frame(
        planetLongitudeDegrees: 0.1,
        planetOrbitRadius: 3.36,
        planetHeight: 3.36 * math.tan(15 * math.pi / 180),
        planetVisualRadius: 0.111,
        nakshatraIndex: 0,
        horizontalFieldOfViewDegrees: 40,
        verticalFieldOfViewDegrees: 48,
      );

      expect(beforeZero.lookLongitudeDegrees, inInclusiveRange(0, 360));
      expect(afterZero.lookLongitudeDegrees, inInclusiveRange(0, 360));
      expect(
        _angularDistance(beforeZero.lookLongitudeDegrees, 345),
        lessThan(20),
      );
      expect(
        _angularDistance(afterZero.lookLongitudeDegrees, 15),
        lessThan(20),
      );
      expect(beforeZero.planetVisible, isTrue);
      expect(afterZero.planetVisible, isTrue);
    });

    test('reports actual partial coverage when the planet cannot fit', () {
      final result = Astara3dNatalNakshatraFraming.frame(
        planetLongitudeDegrees: 166.7,
        planetOrbitRadius: 1.21,
        planetHeight: 1.21 * math.tan(15 * math.pi / 180),
        planetVisualRadius: 0.035,
        nakshatraIndex: 12,
        horizontalFieldOfViewDegrees: 1,
        verticalFieldOfViewDegrees: 48,
      );

      expect(result.planetVisible, isFalse);
      expect(result.visibleFraction, lessThan(0.7));
      expect(result.visibleNodeCount, greaterThan(0));
      expect(
        result.visibleFraction,
        closeTo(result.visibleNodeCount / result.totalNodeCount, 1e-12),
      );
      expect(result.meetsVisibilityTarget, isFalse);
    });

    test('counts foreground planet occlusion of nodes and line length', () {
      Astara3dNatalNakshatraFramingResult frame(double visualRadius) =>
          Astara3dNatalNakshatraFraming.frame(
            planetLongitudeDegrees: 166.7,
            planetOrbitRadius: 3.36,
            planetHeight: 3.36 * math.tan(15 * math.pi / 180),
            planetVisualRadius: visualRadius,
            nakshatraIndex: 12,
            horizontalFieldOfViewDegrees: 48,
            verticalFieldOfViewDegrees: 48,
          );

      final unobstructed = frame(0.111);
      final occluded = frame(0.55);

      expect(unobstructed.planetVisible, isTrue);
      expect(occluded.planetVisible, isTrue);
      expect(
        occluded.visibleNodeCount,
        lessThan(unobstructed.visibleNodeCount),
      );
      expect(
        occluded.visibleSegmentFraction,
        lessThan(unobstructed.visibleSegmentFraction),
      );
    });

    test('sweeps all Nakshatras for Sun and Ketu at portrait FOV', () {
      final failures = <String>[];
      const planets = [
        (name: 'Sun', orbitRadius: 3.36, visualRadius: 0.111),
        (name: 'Ketu', orbitRadius: 1.21, visualRadius: 0.035),
      ];
      const sampleFractions = [0.2, 0.5, 0.8];
      const horizontalFov = 22.0;
      const verticalFov = 48.0;
      const safeRect = Rect.fromLTRB(0.02, 0.27, 0.98, 0.82);

      for (final planet in planets) {
        for (var nakshatraIndex = 0; nakshatraIndex < 27; nakshatraIndex++) {
          const nakshatraSpan = 360 / 27;
          for (final fraction in sampleFractions) {
            final longitude = (nakshatraIndex + fraction) * nakshatraSpan;
            final result = Astara3dNatalNakshatraFraming.frame(
              planetLongitudeDegrees: longitude,
              planetOrbitRadius: planet.orbitRadius,
              planetHeight: planet.orbitRadius * math.tan(15 * math.pi / 180),
              planetVisualRadius: planet.visualRadius,
              nakshatraIndex: nakshatraIndex,
              horizontalFieldOfViewDegrees: horizontalFov,
              verticalFieldOfViewDegrees: verticalFov,
              safeRectNormalized: safeRect,
            );

            expect(
              result.visibleFraction,
              closeTo(result.visibleNodeCount / result.totalNodeCount, 1e-12),
            );
            expect(result.visibleSegmentFraction, inInclusiveRange(0, 1));
            if (!result.meetsVisibilityTarget) {
              failures.add(
                '${planet.name} λ=${longitude.toStringAsFixed(2)}° '
                'Nak=$nakshatraIndex nodes=${result.visibleNodeCount}/'
                '${result.totalNodeCount} lines='
                '${result.visibleSegmentFraction.toStringAsFixed(2)} '
                'planet=${result.planetVisible}',
              );
            }
          }
        }
      }

      expect(
        failures,
        isEmpty,
        reason: 'No-fit cases must be accounted for: ${failures.join('; ')}',
      );
    });
  });
}

double _angularDistance(double first, double second) {
  final difference = (first - second).abs() % 360;
  return math.min(difference, 360 - difference);
}
