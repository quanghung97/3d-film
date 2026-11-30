import 'dart:math' as math;

import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:thermion_dart/thermion_dart.dart';

/// World-space paths for the nine Vedic natal bodies.
abstract final class Astara3dNatalOrbitGeometry {
  static const natalElevationDegrees = 15.0;
  static const nakshatraBandHeightDegrees = 15.0;
  static const targetMaximumOcclusionFraction = 0.28;
  static const ringTubeRadius = 0.003;
  static const ringSegments = 96;
  static const ringCrossSectionSegments = 6;
  static const interiorCameraEyeRadius = 0.25;

  static const List<AstrologyPlanet> supportedPlanets = [
    AstrologyPlanet.sun,
    AstrologyPlanet.moon,
    AstrologyPlanet.mars,
    AstrologyPlanet.mercury,
    AstrologyPlanet.jupiter,
    AstrologyPlanet.venus,
    AstrologyPlanet.saturn,
    AstrologyPlanet.rahu,
    AstrologyPlanet.ketu,
  ];

  static const Map<AstrologyPlanet, Astara3dNatalOrbitConfig> _orbits = {
    AstrologyPlanet.sun: Astara3dNatalOrbitConfig(
      planetRadius: 0.111,
      orbitRadius: 3.36,
    ),
    AstrologyPlanet.moon: Astara3dNatalOrbitConfig(
      planetRadius: 0.075,
      orbitRadius: 2.35,
    ),
    AstrologyPlanet.mars: Astara3dNatalOrbitConfig(
      planetRadius: 0.071,
      orbitRadius: 2.19,
    ),
    AstrologyPlanet.mercury: Astara3dNatalOrbitConfig(
      planetRadius: 0.055,
      orbitRadius: 1.76,
    ),
    AstrologyPlanet.jupiter: Astara3dNatalOrbitConfig(
      planetRadius: 0.111,
      orbitRadius: 3.28,
    ),
    AstrologyPlanet.venus: Astara3dNatalOrbitConfig(
      planetRadius: 0.071,
      orbitRadius: 2.27,
    ),
    AstrologyPlanet.saturn: Astara3dNatalOrbitConfig(
      planetRadius: 0.093,
      orbitRadius: 2.79,
    ),
    AstrologyPlanet.rahu: Astara3dNatalOrbitConfig(
      planetRadius: 0.049,
      orbitRadius: 1.59,
    ),
    AstrologyPlanet.ketu: Astara3dNatalOrbitConfig(
      planetRadius: 0.035,
      orbitRadius: 1.21,
    ),
  };

  /// Returns null for bodies outside the nine Vedic natal orbits.
  static Astara3dNatalOrbitConfig? orbitFor(AstrologyPlanet planet) =>
      _orbits[planet];
}

/// A planet's scaled visible size and its horizontal natal orbit.
final class Astara3dNatalOrbitConfig {
  const Astara3dNatalOrbitConfig({
    required this.planetRadius,
    required this.orbitRadius,
  });

  /// Current Filament world-space visual radius used for the planet mesh.
  final double planetRadius;

  /// Horizontal radius of this body's separate circular path.
  ///
  /// Its ring lies at `orbitRadius * tan(15°)` above the ecliptic plane.
  final double orbitRadius;

  /// Conservative angular diameter from the existing near-center camera pose.
  ///
  /// It treats the whole planet diameter as covering Nakshatra height, though
  /// the natal point sits on the belt's lower edge and only half overlaps it.
  double get apparentDiameterDegreesAtInteriorCamera {
    final distance =
        orbitRadius - Astara3dNatalOrbitGeometry.interiorCameraEyeRadius;
    return 2 * math.asin(planetRadius / distance) * 180 / math.pi;
  }

  /// Lower bound on the visible 15° Nakshatra belt height at interior focus.
  double get minimumNakshatraHeightVisibleFraction =>
      1 -
      apparentDiameterDegreesAtInteriorCamera /
          Astara3dNatalOrbitGeometry.nakshatraBandHeightDegrees;

  /// Places the planet at its chart longitude and 15° elevation.
  (double, double, double) positionAtNatalLongitude(double longitudeDegrees) =>
      positionAtOrbitPhase(longitudeDegrees: longitudeDegrees, phaseDegrees: 0);

  /// Returns a centerline point on the horizontal orbit in world coordinates.
  ///
  /// [phaseDegrees] rotates around the XZ circle from [longitudeDegrees].
  (double, double, double) positionAtOrbitPhase({
    required double longitudeDegrees,
    required double phaseDegrees,
  }) {
    if (!longitudeDegrees.isFinite) {
      throw ArgumentError.value(longitudeDegrees, 'longitudeDegrees');
    }
    if (!phaseDegrees.isFinite) {
      throw ArgumentError.value(phaseDegrees, 'phaseDegrees');
    }

    final angle = _radians(longitudeDegrees + phaseDegrees);
    final x = orbitRadius * math.sin(angle);
    final y =
        orbitRadius *
        math.tan(_radians(Astara3dNatalOrbitGeometry.natalElevationDegrees));
    final z = -orbitRadius * math.cos(angle);
    return (x, y, z);
  }

  /// Builds a fine circular tube in an XZ plane parallel to the ecliptic.
  ///
  /// Native scene dimensions use Filament world units, so the tube radius is
  /// intentionally independent of Flutter's ScreenUtil scaling.
  Geometry createOrbitRing({
    required double longitudeDegrees,
    double tubeRadius = Astara3dNatalOrbitGeometry.ringTubeRadius,
    int segments = Astara3dNatalOrbitGeometry.ringSegments,
    int crossSectionSegments =
        Astara3dNatalOrbitGeometry.ringCrossSectionSegments,
  }) {
    if (!tubeRadius.isFinite || tubeRadius <= 0) {
      throw ArgumentError.value(tubeRadius, 'tubeRadius');
    }
    if (segments < 3) {
      throw ArgumentError.value(segments, 'segments', 'Must be at least 3.');
    }
    if (crossSectionSegments < 3) {
      throw ArgumentError.value(
        crossSectionSegments,
        'crossSectionSegments',
        'Must be at least 3.',
      );
    }

    if (!longitudeDegrees.isFinite) {
      throw ArgumentError.value(longitudeDegrees, 'longitudeDegrees');
    }
    final centerY =
        orbitRadius *
        math.tan(_radians(Astara3dNatalOrbitGeometry.natalElevationDegrees));

    final vertices = <double>[];
    final normals = <double>[];
    final indices = <int>[];

    for (var segment = 0; segment < segments; segment++) {
      final angle = _radians(longitudeDegrees + segment * 360 / segments);
      final sinAngle = math.sin(angle);
      final cosAngle = math.cos(angle);
      final centerX = orbitRadius * sinAngle;
      final centerZ = -orbitRadius * cosAngle;

      for (var side = 0; side < crossSectionSegments; side++) {
        final tubeAngle = math.pi * 2 * side / crossSectionSegments;
        final cosTube = math.cos(tubeAngle);
        final sinTube = math.sin(tubeAngle);
        final nx = cosTube * sinAngle;
        final ny = sinTube;
        final nz = -cosTube * cosAngle;
        vertices.addAll([
          centerX + tubeRadius * nx,
          centerY + tubeRadius * ny,
          centerZ + tubeRadius * nz,
        ]);
        normals.addAll([nx, ny, nz]);
      }
    }

    for (var segment = 0; segment < segments; segment++) {
      final nextSegment = (segment + 1) % segments;
      for (var side = 0; side < crossSectionSegments; side++) {
        final nextSide = (side + 1) % crossSectionSegments;
        final a = segment * crossSectionSegments + side;
        final b = nextSegment * crossSectionSegments + side;
        final c = nextSegment * crossSectionSegments + nextSide;
        final d = segment * crossSectionSegments + nextSide;
        indices.addAll([a, c, b, a, d, c]);
      }
    }

    return Geometry(
      Float32List.fromList(vertices),
      indices,
      normals: Float32List.fromList(normals),
    );
  }
}

double _radians(double degrees) => degrees * math.pi / 180;
