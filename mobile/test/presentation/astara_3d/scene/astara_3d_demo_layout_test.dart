import 'dart:math' as math;

import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_demo_layout.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const scale = 5.2 / 7.08;

  test('places natal bodies on the demo lane with its per-body offset', () {
    final sun = Astara3dDemoLayout.planetPosition(
      planet: AstrologyPlanet.sun,
      longitudeDegrees: 0,
      layer: Astara3dDemoLayer.natal,
    );
    final moon = Astara3dDemoLayout.planetPosition(
      planet: AstrologyPlanet.moon,
      longitudeDegrees: 90,
      layer: Astara3dDemoLayer.natal,
    );
    expect(sun.x, closeTo(0, 0.0001));
    expect(sun.y, closeTo(0.32 * scale, 0.0001));
    expect(sun.z, closeTo(-(4.96 - 0.22 * 0.45) * scale, 0.0001));
    expect(moon.x, closeTo((4.96 - 0.29 * 0.45) * scale, 0.0001));
    expect(
      moon.y,
      closeTo(sun.y + AstrologyPlanet.moon.index * 0.085 * scale, 0.0001),
    );
    expect(moon.z, closeTo(0, 0.0001));
  });

  test('places transit bodies inside the transit track at its elevation', () {
    final venus = Astara3dDemoLayout.planetPosition(
      planet: AstrologyPlanet.venus,
      longitudeDegrees: 180,
      layer: Astara3dDemoLayer.transit,
    );
    expect(venus.x, closeTo(0, 0.0001));
    expect(venus.y, closeTo(0.78 * scale, 0.0001));
    expect(venus.z, closeTo((3.05 + 0.32 * 0.45) * scale, 0.0001));
  });

  test('normalizes longitude without changing the body lane', () {
    final first = Astara3dDemoLayout.planetPosition(
      planet: AstrologyPlanet.saturn,
      longitudeDegrees: -90,
      layer: Astara3dDemoLayer.natal,
    );
    final second = Astara3dDemoLayout.planetPosition(
      planet: AstrologyPlanet.saturn,
      longitudeDegrees: 270,
      layer: Astara3dDemoLayer.natal,
    );
    expect((first - second).length, lessThan(0.0001));
    expect(
      math.sqrt(first.x * first.x + first.z * first.z),
      closeTo(4.96 * scale, 0.0001),
    );
  });

  test('resolves every sign and nakshatra from its chart-plane longitude', () {
    for (var index = 0; index < 12; index++) {
      final angle = (index + 0.5) * math.pi * 2 / 12;
      expect(
        Astara3dDemoLayout.zodiacIndexAt(
          math.sin(angle) * 6.15 * scale,
          -math.cos(angle) * 6.15 * scale,
        ),
        index,
      );
    }
    for (var index = 0; index < 27; index++) {
      final angle = (index + 0.5) * math.pi * 2 / 27;
      expect(
        Astara3dDemoLayout.nakshatraIndexAt(
          math.sin(angle) * 7.55 * scale,
          -math.cos(angle) * 7.55 * scale,
        ),
        index,
      );
    }
    expect(Astara3dDemoLayout.zodiacIndexAt(0, 0), isNull);
    expect(Astara3dDemoLayout.nakshatraIndexAt(0, 0), isNull);
  });

  test('scales Sun and other planet models as in the demo overview', () {
    expect(
      Astara3dDemoLayout.bodyRadius(
        AstrologyPlanet.sun,
        Astara3dDemoLayer.natal,
      ),
      closeTo(0.31 * 0.8 * scale, 0.0001),
    );
    expect(
      Astara3dDemoLayout.bodyRadius(
        AstrologyPlanet.jupiter,
        Astara3dDemoLayer.natal,
      ),
      closeTo(0.23 * 0.8 * scale, 0.0001),
    );
    expect(
      Astara3dDemoLayout.bodyRadius(
        AstrologyPlanet.moon,
        Astara3dDemoLayer.transit,
      ),
      closeTo(0.23 * 0.87 * scale, 0.0001),
    );
  });
}
