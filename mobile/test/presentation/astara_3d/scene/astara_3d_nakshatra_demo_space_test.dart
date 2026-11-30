import 'dart:math' as math;

import 'package:astara/presentation/astara_3d/scene/astara_3d_demo_layout.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_nakshatra_constellations.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_nakshatra_geometry.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_scene.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thermion_dart/thermion_dart.dart';

void main() {
  test('Krittika catalog stars render at their actual 3D position', () {
    final first = Astara3dNakshatraGeometry.overviewStarPosition(2, 0);
    final mesh = Astara3dNakshatraGeometry.createConstellations();
    final containsFirstStar = List.generate(mesh.vertices.length ~/ 3, (i) => i)
        .any(
          (i) =>
              (mesh.vertices[i * 3] - first.$1).abs() < 0.00001 &&
              (mesh.vertices[i * 3 + 1] - first.$2).abs() < 0.00001 &&
              (mesh.vertices[i * 3 + 2] - first.$3).abs() < 0.00001,
        );
    expect(containsFirstStar, isTrue);
  });

  test(
    'all 27 diagrams occupy a volume within their own longitude sectors',
    () {
      const span = 360 / 27;
      final heights = <double>[];
      final radii = <double>[];
      for (final pattern in Astara3dNakshatraConstellations.patterns) {
        for (
          var pointIndex = 0;
          pointIndex < pattern.points.length;
          pointIndex++
        ) {
          final point = Astara3dNakshatraGeometry.overviewStarPosition(
            pattern.index,
            pointIndex,
          );
          var longitude =
              (math.atan2(point.$1, -point.$3) * 180 / math.pi + 360) % 360;
          if (pattern.index == 26 && longitude < 0.001) longitude += 360;
          expect(
            longitude,
            inInclusiveRange(
              pattern.index * span - 0.00001,
              (pattern.index + 1) * span + 0.00001,
            ),
          );
          heights.add(point.$2);
          radii.add(math.sqrt(point.$1 * point.$1 + point.$3 * point.$3));
          expect(point.$2, inInclusiveRange(0.02, 0.65));
          expect(
            radii.last,
            inInclusiveRange(
              Astara3dDemoLayout.nakshatraInnerRadius,
              Astara3dDemoLayout.nakshatraOuterRadius,
            ),
          );
        }
      }
      expect(heights.toSet().length, greaterThan(30));
      expect(
        heights.reduce(math.max) - heights.reduce(math.min),
        greaterThan(0.4),
      );
      expect(radii.reduce(math.max) - radii.reduce(math.min), greaterThan(0.4));
    },
  );

  test(
    'Krittika links and pulse halos use the same three-dimensional endpoints',
    () {
      final pattern = Astara3dNakshatraGeometry.patternForIndex(2);
      final lines = Astara3dNakshatraGeometry.createConstellations();
      final pulses = Astara3dNakshatraGeometry.createConstellationPulseHalos();
      var lineVertex = 0;
      var pulseVertex = 0;
      for (final before in Astara3dNakshatraConstellations.patterns.take(2)) {
        lineVertex += before.edges.length * 4 + before.points.length * 18;
        pulseVertex += before.edges.length * 7 * 3;
      }
      for (final edge in pattern.edges) {
        final start = Astara3dNakshatraGeometry.overviewStarPosition(
          2,
          edge.$1,
        );
        final end = Astara3dNakshatraGeometry.overviewStarPosition(2, edge.$2);
        expect(lines.vertices[lineVertex * 3 + 1], closeTo(start.$2, 0.00001));
        expect(
          lines.vertices[(lineVertex + 1) * 3 + 1],
          closeTo(end.$2, 0.00001),
        );
        expect(
          pulses.vertices[(pulseVertex + 1) * 3 + 1],
          closeTo(start.$2 + 0.001, 0.00001),
        );
        expect(
          pulses.vertices[(pulseVertex + 19) * 3 + 1],
          closeTo(end.$2 + 0.001, 0.00001),
        );
        lineVertex += 4;
        pulseVertex += 7 * 3;
      }
      expect(
        Astara3dNakshatraGeometry.constellationPulseHaloColors(0),
        isNot(
          orderedEquals(
            Astara3dNakshatraGeometry.constellationPulseHaloColors(1),
          ),
        ),
      );
    },
  );

  test('every rendered connection stays inside the Nakshatra ring volume', () {
    final mesh = Astara3dNakshatraGeometry.createConstellations();
    var vertex = 0;
    for (final pattern in Astara3dNakshatraConstellations.patterns) {
      for (final edge in pattern.edges) {
        final start = Astara3dNakshatraGeometry.overviewStarPosition(
          pattern.index,
          edge.$1,
        );
        final end = Astara3dNakshatraGeometry.overviewStarPosition(
          pattern.index,
          edge.$2,
        );
        for (var sample = 0; sample <= 8; sample++) {
          final t = sample / 8;
          final x = start.$1 + (end.$1 - start.$1) * t;
          final y = start.$2 + (end.$2 - start.$2) * t;
          final z = start.$3 + (end.$3 - start.$3) * t;
          expect(
            math.sqrt(x * x + z * z),
            inInclusiveRange(
              Astara3dDemoLayout.nakshatraInnerRadius,
              Astara3dDemoLayout.nakshatraOuterRadius,
            ),
          );
          expect(y, inInclusiveRange(0.02, 0.65));
        }
        final startX =
            (mesh.vertices[vertex * 3] + mesh.vertices[(vertex + 3) * 3]) / 2;
        final endX =
            (mesh.vertices[(vertex + 1) * 3] +
                mesh.vertices[(vertex + 2) * 3]) /
            2;
        expect(startX, closeTo(start.$1, 0.00001));
        expect(endX, closeTo(end.$1, 0.00001));
        vertex += 4;
      }
      vertex += pattern.points.length * 18;
    }
  });

  test('oblique rays select the stars and links at their actual depth', () {
    for (final index in [2, 8, 15, 25]) {
      final pattern = Astara3dNakshatraGeometry.patternForIndex(index);
      final star = Astara3dNakshatraGeometry.overviewStarPosition(
        index,
        pattern.points.length ~/ 2,
      );
      final target = Vector3(star.$1, star.$2, star.$3);
      final towardCamera = Vector3(1.0, 2.2, -0.5)..normalize();
      final hit = Astara3dSceneFocus.hitTestNakshatraConstellations(
        rayOrigin: target + towardCamera * 2,
        rayDirection: -towardCamera,
      );
      expect(hit?.index, index);
      expect(hit?.distance, inInclusiveRange(1.8, 2.1));
    }

    final pattern = Astara3dNakshatraGeometry.patternForIndex(2);
    final edge = pattern.edges.first;
    final a = Astara3dNakshatraGeometry.overviewStarPosition(2, edge.$1);
    final b = Astara3dNakshatraGeometry.overviewStarPosition(2, edge.$2);
    final midpoint = Vector3(
      (a.$1 + b.$1) / 2,
      (a.$2 + b.$2) / 2,
      (a.$3 + b.$3) / 2,
    );
    final towardCamera = Vector3(0.7, 2, 0.3)..normalize();
    expect(
      Astara3dSceneFocus.hitTestNakshatraConstellations(
        rayOrigin: midpoint + towardCamera * 2,
        rayDirection: -towardCamera,
      )?.index,
      2,
    );
    expect(
      Astara3dSceneFocus.hitTestNakshatraConstellations(
        rayOrigin: Vector3(0, 3, 0),
        rayDirection: Vector3(0, 1, 0),
      ),
      isNull,
    );
  });

  test('an oblique ray can select a star in each of the 27 sectors', () {
    for (final pattern in Astara3dNakshatraConstellations.patterns) {
      final star = Astara3dNakshatraGeometry.overviewStarPosition(
        pattern.index,
        pattern.points.length ~/ 2,
      );
      final target = Vector3(star.$1, star.$2, star.$3);
      final angle = (pattern.index + 0.5) * 2 * math.pi / 27;
      final towardCamera = Vector3(
        0.8 * math.sin(angle),
        2.2,
        -0.8 * math.cos(angle),
      )..normalize();
      expect(
        Astara3dSceneFocus.hitTestNakshatraConstellations(
          rayOrigin: target + towardCamera * 2,
          rayDirection: -towardCamera,
        )?.index,
        pattern.index,
        reason: pattern.name,
      );
    }
  });
}
