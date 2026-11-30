import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_demo_layout.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_nakshatra_constellations.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_nakshatra_geometry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final source =
      jsonDecode(
            File(
              'assets/astara_3d/astara_nakshatra_reference.json',
            ).readAsStringSync(),
          )
          as Map<String, dynamic>;
  final groups = source['groups'] as List<dynamic>;

  test('the 27 patterns preserve the user catalog stars and connections', () {
    const patterns = Astara3dNakshatraConstellations.patterns;
    expect(patterns, hasLength(27));
    expect(groups, hasLength(27));
    var starCount = 0;
    var edgeCount = 0;
    for (var index = 0; index < groups.length; index++) {
      final group = groups[index] as Map<String, dynamic>;
      final pattern = patterns[index];
      final stars = group['stars'] as List<dynamic>;
      final edges = group['edges'] as List<dynamic>;
      expect(pattern.index, index);
      expect(pattern.name.replaceAll(' ', '_'), group['id']);
      expect(pattern.points, hasLength(stars.length), reason: pattern.name);
      expect(
        pattern.edges,
        orderedEquals(edges.map((e) => ((e as List)[0] as int, e[1] as int))),
        reason: pattern.name,
      );
      starCount += stars.length;
      edgeCount += edges.length;
    }
    expect(starCount, 74);
    expect(edgeCount, 53);
  });

  test(
    'catalog XYZ is mapped into the annular volume without losing depth',
    () {
      for (var index = 0; index < groups.length; index++) {
        final group = groups[index] as Map<String, dynamic>;
        final stars = group['stars'] as List<dynamic>;
        for (var pointIndex = 0; pointIndex < stars.length; pointIndex++) {
          final xyz =
              (stars[pointIndex]
                      as Map<String, dynamic>)['display_xyz_gltf_yup']
                  as List<dynamic>;
          final x = (xyz[0] as num).toDouble();
          final y = (xyz[1] as num).toDouble();
          final z = (xyz[2] as num).toDouble();
          final angle = math.atan2(-z, x);
          final radius =
              Astara3dDemoLayout.nakshatraRadius +
              (math.sqrt(x * x + z * z) - 10) * 0.30;
          final actual = Astara3dNakshatraGeometry.overviewStarPosition(
            index,
            pointIndex,
          );
          expect(actual.$1, closeTo(math.sin(angle) * radius, 0.00001));
          expect(actual.$2, closeTo(0.02 + y * 0.24, 0.00001));
          expect(actual.$3, closeTo(-math.cos(angle) * radius, 0.00001));
        }
      }
    },
  );

  test('only Nakshatras occupied by natal planets receive warm line tint', () {
    final neutral = Astara3dNakshatraGeometry.createConstellations();
    final tinted = Astara3dNakshatraGeometry.createConstellations(
      natalIndices: const {2},
    );
    const patterns = Astara3dNakshatraConstellations.patterns;
    var vertex = 0;
    for (var index = 0; index < patterns.length; index++) {
      final colorOffset = vertex * 4;
      if (index == 2) {
        expect(
          tinted.colors[colorOffset],
          greaterThan(tinted.colors[colorOffset + 2]),
        );
      } else {
        for (var channel = 0; channel < 3; channel++) {
          expect(
            tinted.colors[colorOffset + channel],
            closeTo(neutral.colors[colorOffset + channel], 0.00001),
          );
        }
      }
      final pattern = patterns[index];
      vertex += (pattern.edges.length + pattern.edgeBends.length) * 4;
      vertex +=
          (pattern.points.length - pattern.hiddenPointIndices.length) * 18;
    }
  });

  test('every catalog group has a legible small star and soft node glow', () {
    final core = Astara3dNakshatraGeometry.createConstellations();
    final glow = Astara3dNakshatraGeometry.createConstellationNodeGlows();
    var vertex = 0;
    var starNumber = 0;
    for (final pattern in Astara3dNakshatraConstellations.patterns) {
      vertex += (pattern.edges.length + pattern.edgeBends.length) * 4;
      for (var index = 0; index < pattern.points.length; index++) {
        if (pattern.hiddenPointIndices.contains(index)) continue;
        final x = core.vertices[vertex * 3];
        final y = core.vertices[vertex * 3 + 1];
        final z = core.vertices[vertex * 3 + 2];
        final dx = core.vertices[(vertex + 1) * 3] - x;
        final dy = core.vertices[(vertex + 1) * 3 + 1] - y;
        final dz = core.vertices[(vertex + 1) * 3 + 2] - z;
        final radius = math.sqrt(dx * dx + dy * dy + dz * dz);
        expect(radius, greaterThanOrEqualTo(0.0239), reason: pattern.name);
        expect(radius, lessThan(0.04), reason: pattern.name);
        final glowOffset = starNumber * (1 + 3 * 16) * 4;
        expect(
          glow.colors[glowOffset + 2],
          inInclusiveRange(0.3, 0.65),
          reason: pattern.name,
        );
        expect(glow.colors[glowOffset + 3], inInclusiveRange(0.1, 0.3));
        final glowVertex = starNumber * (1 + 3 * 16);
        final outerVertex = glowVertex + 1 + 2 * 16;
        final outerRadius =
            (glow.vertices[outerVertex * 3] - glow.vertices[glowVertex * 3])
                .abs();
        expect(outerRadius, inInclusiveRange(0.03, 0.04));
        vertex += 18;
        starNumber++;
      }
    }
    expect(starNumber, 74);
    expect(vertex * 3, core.vertices.length);
  });

  test(
    'conjunct natal planets keep longitude and do not overlap from above',
    () {
      final positions = Astara3dDemoLayout.natalPositions(const [
        (planet: AstrologyPlanet.sun, longitudeDegrees: 42.0),
        (planet: AstrologyPlanet.mercury, longitudeDegrees: 42.0),
        (planet: AstrologyPlanet.venus, longitudeDegrees: 42.0),
      ]);
      expect(positions, hasLength(3));
      final entries = positions.entries.toList();
      expect(entries.map((entry) => entry.value.y).toSet(), hasLength(3));
      for (var i = 0; i < entries.length; i++) {
        final a = entries[i];
        final longitude =
            (math.atan2(a.value.x, -a.value.z) * 180 / math.pi + 360) % 360;
        expect(longitude, closeTo(42, 0.00001));
        for (var j = i + 1; j < entries.length; j++) {
          final b = entries[j];
          final dx = a.value.x - b.value.x;
          final dz = a.value.z - b.value.z;
          final distance = math.sqrt(dx * dx + dz * dz);
          final minimum =
              Astara3dDemoLayout.bodyRadius(a.key, Astara3dDemoLayer.natal) +
              Astara3dDemoLayout.bodyRadius(b.key, Astara3dDemoLayer.natal);
          expect(distance, greaterThanOrEqualTo(minimum));
        }
      }
    },
  );

  test('natal tint survives node and line glow animation', () {
    const occupied = {2};
    const patterns = Astara3dNakshatraConstellations.patterns;
    final priorEdges = patterns
        .take(2)
        .fold<int>(0, (sum, p) => sum + p.edges.length);
    final priorStars = patterns
        .take(2)
        .fold<int>(0, (sum, p) => sum + p.points.length);
    final neutral = Astara3dNakshatraGeometry.createConstellationHalos();
    final warm = Astara3dNakshatraGeometry.createConstellationHalos(
      natalIndices: occupied,
    );
    final haloOffset = priorEdges * 4 * 4;
    expect(warm.colors[haloOffset], greaterThan(warm.colors[haloOffset + 2]));
    expect(
      neutral.colors[haloOffset],
      lessThan(neutral.colors[haloOffset + 2]),
    );
    final nodes = Astara3dNakshatraGeometry.createConstellationNodeGlows(
      natalIndices: occupied,
    );
    Astara3dNakshatraGeometry.writeConstellationNodeGlowColors(
      nodes.colors,
      1.25,
      natalIndices: occupied,
    );
    final nodeOffset = priorStars * (1 + 3 * 16) * 4;
    expect(nodes.colors[nodeOffset], greaterThan(nodes.colors[nodeOffset + 2]));
    expect(nodes.colors[0], lessThan(nodes.colors[2]));
    final pulse = Astara3dNakshatraGeometry.createConstellationPulseHalos(
      natalIndices: occupied,
    );
    Astara3dNakshatraGeometry.writeConstellationPulseHaloColors(
      pulse.colors,
      1.25,
      natalIndices: occupied,
    );
    final pulseOffset = priorEdges * 7 * 3 * 4;
    expect(
      pulse.colors[pulseOffset],
      greaterThan(pulse.colors[pulseOffset + 2]),
    );
    expect(pulse.colors[0], lessThan(pulse.colors[2]));
  });

  test(
    'longitude boundaries match the natal chart and reject invalid values',
    () {
      const span = Astara3dNakshatraConstellations.spanDegrees;
      for (var index = 1; index < 27; index++) {
        final boundary = index * span;
        expect(
          Astara3dNakshatraConstellations.indexForLongitude(boundary - 1e-6),
          index - 1,
        );
        expect(
          Astara3dNakshatraConstellations.indexForLongitude(boundary),
          index,
        );
        expect(
          Astara3dNakshatraConstellations.indexForLongitude(boundary + 1e-6),
          index,
        );
      }
      for (final longitude in [
        null,
        -1.0,
        360.0,
        double.nan,
        double.infinity,
      ]) {
        expect(
          Astara3dNakshatraConstellations.indexForLongitude(longitude),
          isNull,
        );
      }
    },
  );

  test(
    'natal collision layout is stable across the zero-degree seam and input order',
    () {
      const bodies = [
        (planet: AstrologyPlanet.sun, longitudeDegrees: 359.9),
        (planet: AstrologyPlanet.moon, longitudeDegrees: 0.1),
        (planet: AstrologyPlanet.mercury, longitudeDegrees: 359.95),
        (planet: AstrologyPlanet.venus, longitudeDegrees: 180.0),
      ];
      final positions = Astara3dDemoLayout.natalPositions(bodies);
      final reversed = Astara3dDemoLayout.natalPositions(
        bodies.reversed.toList(),
      );
      for (final body in bodies) {
        final position = positions[body.planet]!;
        expect((position - reversed[body.planet]!).length, lessThan(0.000001));
        final longitude =
            (math.atan2(position.x, -position.z) * 180 / math.pi + 360) % 360;
        expect(longitude, closeTo(body.longitudeDegrees, 0.00001));
        for (final other in bodies.where(
          (entry) => entry.planet != body.planet,
        )) {
          final otherPosition = positions[other.planet]!;
          final distance = math.sqrt(
            math.pow(position.x - otherPosition.x, 2) +
                math.pow(position.z - otherPosition.z, 2),
          );
          final minimum =
              Astara3dDemoLayout.bodyRadius(
                body.planet,
                Astara3dDemoLayer.natal,
              ) +
              Astara3dDemoLayout.bodyRadius(
                other.planet,
                Astara3dDemoLayer.natal,
              );
          expect(distance, greaterThanOrEqualTo(minimum));
        }
      }
    },
  );
}
