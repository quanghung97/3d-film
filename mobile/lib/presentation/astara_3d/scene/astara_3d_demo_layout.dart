import 'dart:math' as math;

import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:thermion_dart/thermion_dart.dart';

enum Astara3dDemoLayer { natal, transit }

/// Chart-plane layout adapted from demo_3d to the Filament wheel scale.
abstract final class Astara3dDemoLayout {
  static Map<AstrologyPlanet, Vector3> natalPositions(
    List<({AstrologyPlanet planet, double longitudeDegrees})> bodies,
  ) {
    final ordered = [...bodies]
      ..sort((a, b) => a.planet.index.compareTo(b.planet.index));
    final result = <AstrologyPlanet, Vector3>{};
    const radialStep = 0.025;
    const gap = 0.012;
    for (final body in ordered) {
      final preferred = planetPosition(
        planet: body.planet,
        longitudeDegrees: body.longitudeDegrees,
        layer: Astara3dDemoLayer.natal,
      );
      final baseRadius = math.sqrt(
        preferred.x * preferred.x + preferred.z * preferred.z,
      );
      final angle = body.longitudeDegrees * math.pi / 180;
      final ownRadius = bodyRadius(body.planet, Astara3dDemoLayer.natal);
      var step = 0;
      while (true) {
        final offset = step == 0
            ? 0.0
            : ((step + 1) ~/ 2) * radialStep * (step.isOdd ? 1 : -1);
        final radius = baseRadius + offset;
        step++;
        if (radius <= ownRadius) continue;
        final point = Vector3(
          math.sin(angle) * radius,
          preferred.y,
          -math.cos(angle) * radius,
        );
        final overlaps = result.entries.any((other) {
          final dx = point.x - other.value.x;
          final dz = point.z - other.value.z;
          final minimum =
              ownRadius + bodyRadius(other.key, Astara3dDemoLayer.natal) + gap;
          return dx * dx + dz * dz < minimum * minimum;
        });
        if (!overlaps) {
          result[body.planet] = point;
          break;
        }
      }
    }
    return Map.unmodifiable(result);
  }

  static const scale = 5.2 / 7.08;
  // Filament's Y axis is the demo's Z axis. Heights follow the source order.
  static const zodiacHeight = -0.2 * scale;
  // The slight lift keeps outlines visible over translucent sector fills.
  static const zodiacLineHeight = zodiacHeight + 0.002;
  // Artwork and its stars use the reference's distinct decorative heights.
  static const zodiacArtworkHeight = (-0.08 + 0.06 * 0.72) * scale;
  static const zodiacArtworkStarHeight =
      zodiacArtworkHeight + 0.04 * 0.72 * scale;
  static const nakshatraHeight = 0.12 * scale;
  static const natalTrackHeight = 0.19 * scale;
  static const nakshatraArtworkHeight = 0.28 * scale;
  static const natalRadius = 4.96 * scale;
  static const natalHeight = 0.32 * scale;
  static const transitTrackRadius = 4.2 * scale;
  static const transitPlanetRadius = 3.05 * scale;
  static const transitHeight = 0.78 * scale;
  // The demo enlarges a selected planet while retaining its chart position.
  static const selectedPlanetScale = 2.15;
  static const zodiacInnerRadius = 5.25 * scale;
  static const zodiacOuterRadius = 7.08 * scale;
  static const nakshatraInnerRadius = 7.12 * scale;
  static const nakshatraRadius = 7.55 * scale;
  static const nakshatraOuterRadius = 7.98 * scale;

  static int? zodiacIndexAt(double x, double z) => _sectorAt(
    x,
    z,
    innerRadius: zodiacInnerRadius,
    outerRadius: zodiacOuterRadius,
    count: 12,
  );

  static int? nakshatraIndexAt(double x, double z) => _sectorAt(
    x,
    z,
    innerRadius: nakshatraInnerRadius,
    outerRadius: nakshatraOuterRadius,
    count: 27,
  );

  static int? _sectorAt(
    double x,
    double z, {
    required double innerRadius,
    required double outerRadius,
    required int count,
  }) {
    if (!x.isFinite || !z.isFinite) return null;
    final radius = math.sqrt(x * x + z * z);
    if (radius < innerRadius || radius > outerRadius) return null;
    final angle = (math.atan2(x, -z) + math.pi * 2) % (math.pi * 2);
    return (angle * count / (math.pi * 2)).floor().clamp(0, count - 1);
  }

  static const _radialOffsets = <AstrologyPlanet, double>{
    AstrologyPlanet.sun: -0.22,
    AstrologyPlanet.moon: -0.29,
    AstrologyPlanet.mars: -0.32,
    AstrologyPlanet.mercury: -0.15,
    AstrologyPlanet.jupiter: 0.15,
    AstrologyPlanet.venus: 0.32,
    AstrologyPlanet.saturn: 0,
    AstrologyPlanet.rahu: 0.29,
    AstrologyPlanet.ketu: 0.22,
  };

  static double bodyRadius(AstrologyPlanet planet, Astara3dDemoLayer layer) =>
      (planet == AstrologyPlanet.sun ? 0.31 : 0.23) *
      (layer == Astara3dDemoLayer.natal ? 0.8 : 0.87) *
      scale;

  static Vector3 planetPosition({
    required AstrologyPlanet planet,
    required double longitudeDegrees,
    required Astara3dDemoLayer layer,
  }) {
    final natal = layer == Astara3dDemoLayer.natal;
    final angle = longitudeDegrees * math.pi / 180;
    final radius =
        (natal ? natalRadius : transitPlanetRadius) +
        (_radialOffsets[planet] ?? 0) * 0.45 * scale;
    return Vector3(
      math.sin(angle) * radius,
      natal ? natalHeight + planet.index * 0.085 * scale : transitHeight,
      -math.cos(angle) * radius,
    );
  }
}
