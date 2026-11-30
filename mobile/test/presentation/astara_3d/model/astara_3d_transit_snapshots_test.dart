import 'dart:convert';
import 'dart:io';

import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/planet_transit_result.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_transit_snapshots.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'the bundled demo data retains its original UTC range and positions',
    () async {
      final raw = await File(
        'assets/astara_3d/demo-transits.json',
      ).readAsString();
      final snapshots = Astara3dTransitSnapshots.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      expect(snapshots.start, DateTime.utc(2026));
      expect(snapshots.end, DateTime.utc(2027, 12, 31));
      final first = snapshots.at(DateTime.utc(2026));
      final sun = first.positions.firstWhere(
        (p) => p.planet == AstrologyPlanet.sun,
      );
      expect(sun.longitudeDegrees, closeTo(256.346777, 0.000001));
      final midpoint = snapshots.at(DateTime.utc(2026, 1, 1, 12));
      final middleSun = midpoint.positions.firstWhere(
        (p) => p.planet == AstrologyPlanet.sun,
      );
      expect(
        middleSun.longitudeDegrees,
        closeTo((256.346777 + 257.365544) / 2, 0.000001),
      );
    },
  );

  final data = Astara3dTransitSnapshots.fromJson({
    'snapshots': [
      {
        'at': '2026-01-01T00:00:00.000Z',
        'planets': {
          'Sun': {'longitude': 359.0, 'retrograde': false},
          'Moon': {'longitude': 80.0, 'retrograde': false},
        },
      },
      {
        'at': '2026-01-02T00:00:00.000Z',
        'planets': {
          'Sun': {'longitude': 1.0, 'retrograde': true},
        },
      },
    ],
  });

  test(
    'interpolates the shortest arc through zero and preserves demo motion',
    () {
      final result = data.at(DateTime.utc(2026, 1, 1, 12));
      expect(result.status, PlanetTransitResultStatus.approximate);
      expect(result.positions, hasLength(2));
      final sun = result.positions.firstWhere(
        (p) => p.planet == AstrologyPlanet.sun,
      );
      final moon = result.positions.firstWhere(
        (p) => p.planet == AstrologyPlanet.moon,
      );
      expect(sun.longitudeDegrees, closeTo(0, 0.00001));
      expect(sun.retrograde, isTrue);
      expect(moon.longitudeDegrees, 80);
      expect(result.interpolationFraction, 0.5);
    },
  );

  test('accepts the final snapshot and rejects out-of-range dates', () {
    final last = data.at(DateTime.utc(2026, 1, 2));
    expect(last.status, PlanetTransitResultStatus.approximate);
    expect(last.positions.single.longitudeDegrees, 1);
    for (final instant in [
      DateTime.utc(2025, 12, 31, 23),
      DateTime.utc(2026, 1, 2, 0, 0, 1),
    ]) {
      expect(data.at(instant).status, PlanetTransitResultStatus.unavailable);
    }
  });
}
