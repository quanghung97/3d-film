import 'dart:math' as math;

import 'package:astara/presentation/astara_3d/scene/astara_3d_demo_layout.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_nakshatra_geometry.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_zodiac_wheel_geometry.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thermion_dart/thermion_dart.dart';

void main() {
  const scale = Astara3dDemoLayout.scale;

  test('zodiac sectors and their outlines occupy one chart plane', () {
    final sector = Astara3dZodiacWheelGeometry.createSignSector(4);
    final dial = Astara3dZodiacWheelGeometry.create();
    for (var vertex = 1; vertex < sector.vertices.length; vertex += 3) {
      expect(sector.vertices[vertex], closeTo(-0.2 * scale, 0.0001));
    }
    for (var vertex = 1; vertex < dial.vertices.length; vertex += 3) {
      expect(dial.vertices[vertex], closeTo(-0.2 * scale, 0.004));
    }
  });

  test('zodiac dial keeps the data boundaries without extra hub belts', () {
    final dial = Astara3dZodiacWheelGeometry.create();
    expect(_ringQuadsNear(dial, 5.25 * scale), greaterThan(100));
    expect(_ringQuadsNear(dial, 7.08 * scale), greaterThan(100));
    expect(_ringQuadsNear(dial, 2.26), 0);
    expect(_ringQuadsNear(dial, 2.86), 0);
    expect(_ringQuadsNear(dial, 4.26), 0);
  });

  test('the Nakshatra dial uses short radial boundary and pada ticks', () {
    final dial = Astara3dNakshatraGeometry.createDial();
    expect(dial.vertices.length ~/ 12, 27 * 4);
    expect(dial.indices.length, 27 * 4 * 6);
    for (var vertex = 1; vertex < dial.vertices.length; vertex += 3) {
      expect(dial.vertices[vertex], closeTo(0.12 * scale, 0.0001));
    }
    for (final radius in [7.12, 7.55, 7.98]) {
      expect(_ringQuadsNear(dial, radius * scale), 0);
    }
    for (var sector = 0; sector < 27; sector++) {
      final boundary = _tick(dial, sector * 4);
      expect(boundary.angle, closeTo(sector * 360 / 27, 0.0001));
      expect(boundary.outerRadius, closeTo(7.98 * scale, 0.0001));
      expect(boundary.length, lessThan((7.98 - 7.12) * scale * 0.5));
      for (var pada = 1; pada < 4; pada++) {
        final tick = _tick(dial, sector * 4 + pada);
        expect(tick.angle, closeTo((sector + pada / 4) * 360 / 27, 0.0001));
        expect(tick.outerRadius, closeTo(boundary.outerRadius, 0.0001));
        expect(tick.length, lessThan(boundary.length * 0.6));
        expect(tick.width, lessThan(0.02 * scale));
      }
      expect(boundary.width, lessThan(0.02 * scale));
    }
  });

  test('natal track has one data ring and readable longitude ticks', () {
    final track = Astara3dZodiacWheelGeometry.createNatalTrack();
    expect(_ringQuadsNear(track, 4.96 * scale), greaterThan(200));
    final heights = <double>{};
    for (var vertex = 1; vertex < track.vertices.length; vertex += 3) {
      heights.add(track.vertices[vertex]);
    }
    expect(heights, hasLength(2));
    for (final height in heights) {
      expect(height, closeTo(0.19 * scale, 0.003));
    }
  });
}

({double angle, double length, double outerRadius, double width}) _tick(
  Geometry geometry,
  int index,
) {
  final vertices = geometry.vertices;
  final offset = index * 12;
  final innerX = (vertices[offset] + vertices[offset + 3]) / 2;
  final innerZ = (vertices[offset + 2] + vertices[offset + 5]) / 2;
  final outerX = (vertices[offset + 6] + vertices[offset + 9]) / 2;
  final outerZ = (vertices[offset + 8] + vertices[offset + 11]) / 2;
  final innerRadius = math.sqrt(innerX * innerX + innerZ * innerZ);
  final outerRadius = math.sqrt(outerX * outerX + outerZ * outerZ);
  final widthX = vertices[offset] - vertices[offset + 3];
  final widthZ = vertices[offset + 2] - vertices[offset + 5];
  return (
    angle: (math.atan2(outerX, -outerZ) * 180 / math.pi + 360) % 360,
    length: outerRadius - innerRadius,
    outerRadius: outerRadius,
    width: math.sqrt(widthX * widthX + widthZ * widthZ),
  );
}

int _ringQuadsNear(Geometry geometry, double radius) {
  var matches = 0;
  final vertices = geometry.vertices;
  for (var offset = 0; offset + 11 < vertices.length; offset += 12) {
    var withinRadius = true;
    for (var corner = 0; corner < 4; corner++) {
      final x = vertices[offset + corner * 3];
      final z = vertices[offset + corner * 3 + 2];
      if ((math.sqrt(x * x + z * z) - radius).abs() > 0.012) {
        withinRadius = false;
        break;
      }
    }
    if (withinRadius) matches++;
  }
  return matches;
}
