import 'dart:math' as math;

import 'package:astara/presentation/astara_3d/model/astara_3d_timeline.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_celestial_camera.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Astara3dCelestialCamera', () {
    test('places the overview outside and above both celestial bands', () {
      final pose = Astara3dCelestialCamera.overviewPose();

      expect(_distance(pose.position), greaterThan(6.6));
      expect(pose.position.y, greaterThan(0));
      expect(pose.focus.x, 0);
      expect(pose.focus.y, 0);
      expect(pose.focus.z, 0);
    });

    test('tilts the overview while retaining its portrait fit distance', () {
      const horizontalDistance = 12.0;
      final pose = Astara3dCelestialCamera.overviewPose(
        horizontalDistance: horizontalDistance,
      );
      final fittedDistance = horizontalDistance * math.sqrt(1 + 0.86 * 0.86);

      expect(
        math.atan2(_radius(pose.position), pose.position.y),
        closeTo(20 * math.pi / 180, 1e-9),
      );
      expect(_distance(pose.position), closeTo(fittedDistance * 1.05, 1e-9));
    });

    test('focuses a zodiac sector on the curved zodiac belt', () {
      final pose = Astara3dCelestialCamera.zodiacSignFocusPose(3);

      expect(_sphericalRadius(pose.position), closeTo(0.5, 1e-9));
      expect(_sphericalRadius(pose.focus), closeTo(6.9, 1e-9));
      expect(_elevation(pose.focus), closeTo(7.5 * math.pi / 180, 1e-9));
      expect(_longitude(pose.focus), closeTo(105, 1e-9));
    });

    test('focuses the exact midpoint of a curved Nakshatra belt sector', () {
      const index = 13;
      final pose = Astara3dCelestialCamera.nakshatraFocusPose(index);

      expect(_sphericalRadius(pose.position), closeTo(0.5, 1e-9));
      expect(_sphericalRadius(pose.focus), closeTo(6.9, 1e-9));
      expect(_elevation(pose.focus), closeTo(22.5 * math.pi / 180, 1e-9));
      const longitude = (index + 0.5) * 360 / 27;
      expect(_longitude(pose.focus), closeTo(longitude, 1e-9));
    });

    test('seven Nakshatra arc bearings target the open shell above zodiac', () {
      const index = 2;
      const sectorWidth = 360 / 27;
      const centerLongitude = (index + 0.5) * sectorWidth;
      final pose = Astara3dCelestialCamera.nakshatraFocusPose(index);

      // These bearings span one curved belt sector at the shell surface.
      for (var rayIndex = 0; rayIndex < 7; rayIndex++) {
        final longitude =
            centerLongitude - sectorWidth / 2 + sectorWidth * rayIndex / 6;
        final target = Astara3dCelestialCamera.pointAtLongitude(
          longitudeDegrees: longitude,
          radius:
              Astara3dCelestialCamera.celestialShellRadius *
              math.cos(22.5 * math.pi / 180),
          height:
              Astara3dCelestialCamera.celestialShellRadius *
              math.sin(22.5 * math.pi / 180),
        );
        expect(_sphericalRadius(target), closeTo(6.9, 1e-9));
        expect(_elevation(target), greaterThan(15 * math.pi / 180));
        expect(_elevation(target), lessThan(30 * math.pi / 180));
        expect(_longitude(target), closeTo(longitude, 1e-9));
        expect(
          _sphericalRadius(pose.position),
          lessThan(_sphericalRadius(target)),
        );
      }
    });

    test('keeps the planet between the interior camera and both bands', () {
      const longitude = 237.5;
      const planetRadius = Astara3dCelestialCamera.planetDisplayRadius;
      const planetHeight = Astara3dCelestialCamera.planetDisplayHeight;
      final pose = Astara3dCelestialCamera.planetForegroundPose(
        longitudeDegrees: longitude,
      );
      final planet = Astara3dCelestialCamera.pointAtLongitude(
        longitudeDegrees: longitude,
        radius: planetRadius,
        height: planetHeight,
      );

      expect(_radius(pose.position), lessThan(2.8));
      expect(_radius(planet), greaterThan(_radius(pose.position)));
      expect(_radius(planet), lessThan(4.0));
      expect(_radius(pose.focus), greaterThan(6.6));
      expect(_longitude(planet), closeTo(longitude, 1e-9));
      expect(_longitude(pose.focus), closeTo(longitude, 1e-9));
      final planetRayHeight =
          pose.position.y +
          (pose.focus.y - pose.position.y) *
              ((_radius(planet) - _radius(pose.position)) /
                  (_radius(pose.focus) - _radius(pose.position)));
      expect(planetRayHeight, closeTo(planet.y, 1e-9));
      expect(
        math.atan2(
          pose.focus.y - pose.position.y,
          _radius(pose.focus) - _radius(pose.position),
        ),
        closeTo(
          Astara3dCelestialCamera.planetForegroundElevationDegrees *
              math.pi /
              180,
          1e-9,
        ),
      );
    });

    test('keeps a 15 degree sightline across changing planet orbits', () {
      const longitude = 122.0;
      for (final orbit in [
        (radius: 1.4, height: 0.38),
        (radius: 3.6, height: -0.2),
      ]) {
        final pose = Astara3dCelestialCamera.planetForegroundPose(
          longitudeDegrees: longitude,
          planetRadius: orbit.radius,
          planetHeight: orbit.height,
        );
        final planet = Astara3dCelestialCamera.pointAtLongitude(
          longitudeDegrees: longitude,
          radius: orbit.radius,
          height: orbit.height,
        );
        final rayHeightAtPlanet =
            pose.position.y +
            (pose.focus.y - pose.position.y) *
                ((_radius(planet) - _radius(pose.position)) /
                    (_radius(pose.focus) - _radius(pose.position)));
        final elevation = math.atan2(
          pose.focus.y - pose.position.y,
          _radius(pose.focus) - _radius(pose.position),
        );

        expect(rayHeightAtPlanet, closeTo(orbit.height, 1e-9));
        expect(
          elevation,
          closeTo(
            Astara3dCelestialCamera.planetForegroundElevationDegrees *
                math.pi /
                180,
            1e-9,
          ),
        );
        expect(_radius(pose.position), lessThan(orbit.radius));
        expect(_radius(pose.focus), greaterThan(6.6));
      }
    });

    test(
      'can aim toward a sign center without moving the natal camera origin',
      () {
        const natalLongitude = 25.0;
        const lookLongitude = 20.0;
        final defaultPose = Astara3dCelestialCamera.planetForegroundPose(
          longitudeDegrees: natalLongitude,
        );
        final pose = Astara3dCelestialCamera.planetForegroundPose(
          longitudeDegrees: natalLongitude,
          lookLongitudeDegrees: lookLongitude,
        );

        expect(_longitude(pose.position), closeTo(natalLongitude, 1e-9));
        expect(pose.position.x, closeTo(defaultPose.position.x, 1e-9));
        expect(pose.position.y, closeTo(defaultPose.position.y, 1e-9));
        expect(pose.position.z, closeTo(defaultPose.position.z, 1e-9));
        expect(_longitude(pose.focus), closeTo(lookLongitude, 1e-9));
        expect(
          math.atan2(
            pose.focus.y - pose.position.y,
            math.sqrt(
              math.pow(pose.focus.x - pose.position.x, 2) +
                  math.pow(pose.focus.z - pose.position.z, 2),
            ),
          ),
          closeTo(15 * math.pi / 180, 1e-9),
        );
      },
    );

    test('keeps far focus targets correct across the 0-degree seam', () {
      for (final (natalLongitude, lookLongitude) in [
        (359.0, 1.0),
        (1.0, 359.0),
      ]) {
        final pose = Astara3dCelestialCamera.planetForegroundPose(
          longitudeDegrees: natalLongitude,
          lookLongitudeDegrees: lookLongitude,
        );

        expect(_longitude(pose.position), closeTo(natalLongitude, 1e-9));
        expect(_longitude(pose.focus), closeTo(lookLongitude, 1e-9));
        expect(
          math.atan2(
            pose.focus.y - pose.position.y,
            math.sqrt(
              math.pow(pose.focus.x - pose.position.x, 2) +
                  math.pow(pose.focus.z - pose.position.z, 2),
            ),
          ),
          closeTo(15 * math.pi / 180, 1e-9),
        );
      }
    });

    test('aims outward through natal planets at a 15 degree elevation', () {
      const longitude = 237.5;
      final pose = Astara3dCelestialCamera.planetForegroundPose(
        longitudeDegrees: longitude,
      );
      final elevation = math.atan2(
        pose.focus.y - pose.position.y,
        _radius(pose.focus) - _radius(pose.position),
      );

      expect(elevation, closeTo(15 * math.pi / 180, 1e-9));
    });

    test('uses 0 Aries at negative Z and increases clockwise from above', () {
      final aries = Astara3dCelestialCamera.pointAtLongitude(
        longitudeDegrees: 0,
        radius: 1,
      );
      final cancer = Astara3dCelestialCamera.pointAtLongitude(
        longitudeDegrees: 90,
        radius: 1,
      );

      expect(aries.x, closeTo(0, 1e-9));
      expect(aries.z, closeTo(-1, 1e-9));
      expect(cancer.x, closeTo(1, 1e-9));
      expect(cancer.z, closeTo(0, 1e-9));
    });

    test('rejects focus indexes outside the zodiac and nakshatra ranges', () {
      expect(
        () => Astara3dCelestialCamera.zodiacSignFocusPose(12),
        throwsRangeError,
      );
      expect(
        () => Astara3dCelestialCamera.nakshatraFocusPose(27),
        throwsRangeError,
      );
      expect(
        () => Astara3dCelestialCamera.planetForegroundPose(
          longitudeDegrees: double.nan,
        ),
        throwsArgumentError,
      );
      expect(
        () => Astara3dCelestialCamera.planetForegroundPose(
          longitudeDegrees: 0,
          planetRadius: 0.1,
        ),
        throwsArgumentError,
      );
      expect(
        () => Astara3dCelestialCamera.planetForegroundPose(
          longitudeDegrees: 0,
          planetHeight: double.infinity,
        ),
        throwsArgumentError,
      );
      expect(
        () => Astara3dCelestialCamera.planetForegroundPose(
          longitudeDegrees: 0,
          lookLongitudeDegrees: double.nan,
        ),
        throwsArgumentError,
      );
    });
  });
}

double _radius(Astara3dScenePoint point) =>
    math.sqrt(point.x * point.x + point.z * point.z);

double _distance(Astara3dScenePoint point) =>
    math.sqrt(point.x * point.x + point.y * point.y + point.z * point.z);

double _sphericalRadius(Astara3dScenePoint point) => _distance(point);

double _elevation(Astara3dScenePoint point) =>
    math.atan2(point.y, _radius(point));

double _longitude(Astara3dScenePoint point) =>
    (math.atan2(point.x, -point.z) * 180 / math.pi + 360) % 360;
