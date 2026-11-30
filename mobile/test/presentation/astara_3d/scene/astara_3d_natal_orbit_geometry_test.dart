import 'dart:math' as math;

import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_natal_orbit_geometry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Astara3dNatalOrbitGeometry', () {
    test('provides one distinct inner orbit for each Vedic graha', () {
      const planets = Astara3dNatalOrbitGeometry.supportedPlanets;
      final orbits = planets.map(Astara3dNatalOrbitGeometry.orbitFor).toList();

      expect(planets, [
        AstrologyPlanet.sun,
        AstrologyPlanet.moon,
        AstrologyPlanet.mars,
        AstrologyPlanet.mercury,
        AstrologyPlanet.jupiter,
        AstrologyPlanet.venus,
        AstrologyPlanet.saturn,
        AstrologyPlanet.rahu,
        AstrologyPlanet.ketu,
      ]);
      expect(orbits, everyElement(isNotNull));
      expect(orbits.map((orbit) => orbit!.orbitRadius).toSet(), hasLength(9));
      expect(
        Astara3dNatalOrbitGeometry.orbitFor(AstrologyPlanet.uranus),
        isNull,
      );
      expect(
        Astara3dNatalOrbitGeometry.orbitFor(AstrologyPlanet.unknown),
        isNull,
      );
    });

    test(
      'puts the natal point at 15 degrees above its requested longitude',
      () {
        final orbit = Astara3dNatalOrbitGeometry.orbitFor(
          AstrologyPlanet.mars,
        )!;
        const longitudeDegrees = 137.5;
        final point = orbit.positionAtNatalLongitude(longitudeDegrees);
        final horizontalRadius = math.sqrt(
          point.$1 * point.$1 + point.$3 * point.$3,
        );
        final latitude = math.atan2(point.$2, horizontalRadius) * 180 / math.pi;
        final longitude = math.atan2(point.$1, -point.$3) * 180 / math.pi;

        expect(horizontalRadius, closeTo(orbit.orbitRadius, 0.0001));
        expect(
          point.$2,
          closeTo(
            orbit.orbitRadius *
                math.tan(
                  Astara3dNatalOrbitGeometry.natalElevationDegrees *
                      math.pi /
                      180,
                ),
            0.0001,
          ),
        );
        expect(latitude, closeTo(15, 0.0001));
        expect(_normalize(longitude), closeTo(longitudeDegrees, 0.0001));
      },
    );

    test('limits each planet to at most 28 percent of Nakshatra belt height', () {
      for (final planet in Astara3dNatalOrbitGeometry.supportedPlanets) {
        final orbit = Astara3dNatalOrbitGeometry.orbitFor(planet)!;

        expect(
          orbit.apparentDiameterDegreesAtInteriorCamera,
          lessThanOrEqualTo(4.2),
          reason:
              '$planet should leave at least 72% of the 15° belt height visible',
        );
        expect(
          orbit.minimumNakshatraHeightVisibleFraction,
          greaterThanOrEqualTo(0.72),
        );
      }
    });

    test('creates a thin horizontal orbit at constant elevation', () {
      final orbit = Astara3dNatalOrbitGeometry.orbitFor(
        AstrologyPlanet.jupiter,
      )!;
      final geometry = orbit.createOrbitRing(longitudeDegrees: 45);
      final orbitHeight =
          orbit.orbitRadius *
          math.tan(
            Astara3dNatalOrbitGeometry.natalElevationDegrees * math.pi / 180,
          );

      expect(geometry.vertices.length % 3, 0);
      expect(geometry.normals.length, geometry.vertices.length);
      expect(geometry.indices, isNotEmpty);
      expect(
        geometry.indices.every(
          (index) => index >= 0 && index < geometry.vertices.length ~/ 3,
        ),
        isTrue,
      );

      final centerline = [
        for (
          var sample = 0;
          sample < Astara3dNatalOrbitGeometry.ringSegments;
          sample++
        )
          orbit.positionAtOrbitPhase(
            longitudeDegrees: 45,
            phaseDegrees:
                sample * 360 / Astara3dNatalOrbitGeometry.ringSegments,
          ),
      ];
      expect(centerline, hasLength(Astara3dNatalOrbitGeometry.ringSegments));
      for (var sample = 0; sample < centerline.length; sample++) {
        final point = centerline[sample];
        final next = centerline[(sample + 1) % centerline.length];
        final horizontalRadius = math.sqrt(
          point.$1 * point.$1 + point.$3 * point.$3,
        );
        final segmentY = next.$2 - point.$2;

        expect(point.$2, closeTo(orbitHeight, 0.0001));
        expect(horizontalRadius, closeTo(orbit.orbitRadius, 0.0001));
        expect(segmentY, closeTo(0, 0.0001));
      }

      for (var vertex = 0; vertex < geometry.vertices.length; vertex += 3) {
        final horizontalRadius = math.sqrt(
          geometry.vertices[vertex] * geometry.vertices[vertex] +
              geometry.vertices[vertex + 2] * geometry.vertices[vertex + 2],
        );
        expect(
          geometry.vertices[vertex + 1],
          inInclusiveRange(
            orbitHeight - Astara3dNatalOrbitGeometry.ringTubeRadius - 0.001,
            orbitHeight + Astara3dNatalOrbitGeometry.ringTubeRadius + 0.001,
          ),
        );
        expect(
          horizontalRadius,
          inInclusiveRange(
            orbit.orbitRadius -
                Astara3dNatalOrbitGeometry.ringTubeRadius -
                0.001,
            orbit.orbitRadius +
                Astara3dNatalOrbitGeometry.ringTubeRadius +
                0.001,
          ),
        );
      }
    });
  });
}

double _normalize(double degrees) => (degrees % 360 + 360) % 360;
