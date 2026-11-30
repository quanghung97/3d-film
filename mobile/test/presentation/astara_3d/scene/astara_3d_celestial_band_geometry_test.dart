import 'dart:math' as math;

import 'package:astara/presentation/astara_3d/scene/astara_3d_celestial_band_geometry.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thermion_dart/thermion_dart.dart';

void main() {
  group('Astara3dCelestialBandGeometry', () {
    for (final sectorCount in [12, 27]) {
      test('sector boundaries divide $sectorCount equal longitudes', () {
        final width = math.pi * 2 / sectorCount;

        for (var index = 0; index < sectorCount; index++) {
          final geometry = Astara3dCelestialBandGeometry.createSector(
            index: index,
            sectorCount: sectorCount,
            innerRadius: 3.97,
            outerRadius: 5.2,
            thickness: 0.12,
          );
          final angles = <double>{};
          for (var vertex = 0; vertex < geometry.vertices.length; vertex += 3) {
            final x = geometry.vertices[vertex];
            final z = geometry.vertices[vertex + 2];
            final radius = math.sqrt(x * x + z * z);
            if ((radius - 3.97).abs() < 0.001 || (radius - 5.2).abs() < 0.001) {
              var angle = math.atan2(x, -z);
              if (angle < 0) angle += math.pi * 2;
              angles.add(angle);
            }
          }

          expect(angles.length, greaterThanOrEqualTo(2));
          final expectedStart = index * width;
          final expectedEnd = (index + 1) * width;
          expect(
            angles.any((angle) => _angleDistance(angle, expectedStart) < 0.001),
            isTrue,
          );
          expect(
            angles.any((angle) => _angleDistance(angle, expectedEnd) < 0.001),
            isTrue,
          );
        }
      });
    }

    test('builds a closed band with radial and vertical thickness', () {
      final geometry = Astara3dCelestialBandGeometry.createSector(
        index: 0,
        sectorCount: 12,
        innerRadius: 3.97,
        outerRadius: 5.2,
        thickness: 0.12,
      );

      expect(geometry.vertices.length % 3, 0);
      expect(geometry.normals.length, geometry.vertices.length);
      expect(geometry.indices, isNotEmpty);
      expect(geometry.indices.length % 3, 0);

      var minRadius = double.infinity;
      var maxRadius = 0.0;
      var minY = double.infinity;
      var maxY = -double.infinity;
      for (var vertex = 0; vertex < geometry.vertices.length; vertex += 3) {
        final x = geometry.vertices[vertex];
        final y = geometry.vertices[vertex + 1];
        final z = geometry.vertices[vertex + 2];
        final radius = math.sqrt(x * x + z * z);
        minRadius = math.min(minRadius, radius);
        maxRadius = math.max(maxRadius, radius);
        minY = math.min(minY, y);
        maxY = math.max(maxY, y);
      }

      expect(minRadius, closeTo(3.97, 0.001));
      expect(maxRadius, closeTo(5.2, 0.001));
      expect(maxY - minY, closeTo(0.12, 0.001));
    });

    test('batches a complete band into one continuous ring mesh', () {
      final geometry = Astara3dCelestialBandGeometry.createRing(
        sectorCount: 27,
        innerRadius: 5.6,
        outerRadius: 6.7,
        thickness: 0.08,
      );

      expect(geometry.vertices, isNotEmpty);
      expect(geometry.indices, isNotEmpty);
      expect(geometry.normals.length, geometry.vertices.length);
      expect(
        geometry.indices.every(
          (index) => index >= 0 && index < geometry.vertices.length ~/ 3,
        ),
        isTrue,
      );

      for (var vertex = 0; vertex < geometry.vertices.length; vertex += 3) {
        final x = geometry.vertices[vertex];
        final z = geometry.vertices[vertex + 2];
        final angle = math.atan2(x, -z);
        final tangentX = math.cos(angle);
        final tangentZ = math.sin(angle);
        final tangentNormal =
            geometry.normals[vertex] * tangentX +
            geometry.normals[vertex + 2] * tangentZ;
        expect(tangentNormal.abs(), lessThan(0.001));
      }
    });

    test('creates a curved zodiac sector only from 0 to 15 degrees', () {
      final geometry = Astara3dCelestialBandGeometry.createLatitudeSector(
        index: 3,
        sectorCount: 12,
        radius: 8,
        minLatitudeDegrees: 0,
        maxLatitudeDegrees: 15,
        thickness: 0.12,
      );
      final latitudes = _latitudes(geometry.vertices);

      expect(latitudes.reduce(math.min), closeTo(0, 0.001));
      expect(latitudes.reduce(math.max), closeTo(15, 0.001));
      final longitudes = [
        for (var vertex = 0; vertex < geometry.vertices.length; vertex += 3)
          _longitudeDegrees(
            geometry.vertices[vertex],
            geometry.vertices[vertex + 2],
          ),
      ];
      expect(longitudes.reduce(math.min), closeTo(90, 0.001));
      expect(longitudes.reduce(math.max), closeTo(120, 0.001));
      _expectRadius(geometry.vertices, closeTo(8, 0.061));
      _expectValidWinding(geometry);
    });

    test(
      'curves the Nakshatra ring from 15 to 30 degrees and closes its latitude edges',
      () {
        final geometry = Astara3dCelestialBandGeometry.createLatitudeRing(
          sectorCount: 27,
          radius: 10,
          minLatitudeDegrees: 15,
          maxLatitudeDegrees: 30,
          thickness: 0.1,
          vertexColorAtLatitude: (latitudeDegrees) =>
              (r: 0.2, g: latitudeDegrees / 30, b: 0.8, a: 0.7),
        );
        final latitudes = _latitudes(geometry.vertices);

        expect(latitudes.reduce(math.min), closeTo(15, 0.001));
        expect(latitudes.reduce(math.max), closeTo(30, 0.001));
        expect(
          geometry.vertices.any((coordinate) => coordinate.abs() > 10.06),
          isFalse,
        );
        expect(geometry.colors.length, geometry.vertices.length ~/ 3 * 4);
        expect(
          geometry.colors.any((color) => (color - 0.2).abs() < 0.001),
          isTrue,
        );
        expect(
          geometry.colors.any((color) => (color - 0.8).abs() < 0.001),
          isTrue,
        );
        final greenChannels = [
          for (var color = 1; color < geometry.colors.length; color += 4)
            geometry.colors[color],
        ];
        expect(greenChannels.reduce(math.min), closeTo(0.5, 0.001));
        expect(greenChannels.reduce(math.max), closeTo(1, 0.001));
        _expectValidWinding(geometry);
      },
    );

    test(
      'maps ray hits on the curved belt to latitude and longitude sectors',
      () {
        const latitudeDegrees = 21.0;
        const longitudeDegrees = 47.0;
        const latitude = latitudeDegrees * math.pi / 180;
        const longitude = longitudeDegrees * math.pi / 180;
        final unitPoint = Vector3(
          math.cos(latitude) * math.sin(longitude),
          math.sin(latitude),
          -math.cos(latitude) * math.cos(longitude),
        );
        final hit = Astara3dCelestialBandGeometry.hitTestLatitudeBand(
          origin: unitPoint * 20,
          direction: -unitPoint,
          radius: 8,
          minLatitudeDegrees: 15,
          maxLatitudeDegrees: 30,
          thickness: 0.12,
          sectorCount: 12,
        );

        expect(hit, isNotNull);
        expect(hit!.index, 1);
        expect(hit.latitudeDegrees, closeTo(latitudeDegrees, 0.001));
        expect(hit.distance, closeTo(20 - 8.06, 0.001));
      },
    );

    test('does not hit a curved belt outside its latitude limits', () {
      const latitude = 36 * math.pi / 180;
      final unitPoint = Vector3(0, math.sin(latitude), -math.cos(latitude));

      expect(
        Astara3dCelestialBandGeometry.hitTestLatitudeBand(
          origin: unitPoint * 20,
          direction: -unitPoint,
          radius: 8,
          minLatitudeDegrees: 15,
          maxLatitudeDegrees: 30,
          thickness: 0.12,
          sectorCount: 12,
        ),
        isNull,
      );
    });

    test('rejects latitude bands outside the sphere or with invalid radii', () {
      expect(
        () => Astara3dCelestialBandGeometry.createLatitudeRing(
          sectorCount: 27,
          radius: 1,
          minLatitudeDegrees: 15,
          maxLatitudeDegrees: 30,
          thickness: 2,
        ),
        throwsArgumentError,
      );
      expect(
        () => Astara3dCelestialBandGeometry.createLatitudeRing(
          sectorCount: 27,
          radius: 10,
          minLatitudeDegrees: 15,
          maxLatitudeDegrees: 91,
          thickness: 0.1,
        ),
        throwsArgumentError,
      );
    });

    test(
      'triangle winding agrees with normals, including inner-facing walls',
      () {
        final geometry = Astara3dCelestialBandGeometry.createSector(
          index: 0,
          sectorCount: 12,
          innerRadius: 3.97,
          outerRadius: 5.2,
          thickness: 0.12,
        );
        var foundInnerWall = false;

        for (var index = 0; index < geometry.indices.length; index += 3) {
          final a = geometry.indices[index] * 3;
          final b = geometry.indices[index + 1] * 3;
          final c = geometry.indices[index + 2] * 3;
          final ab = _subtract(geometry.vertices, b, a);
          final ac = _subtract(geometry.vertices, c, a);
          final winding = _cross(ab, ac);
          final normal = <double>[
            (geometry.normals[a] + geometry.normals[b] + geometry.normals[c]) /
                3,
            (geometry.normals[a + 1] +
                    geometry.normals[b + 1] +
                    geometry.normals[c + 1]) /
                3,
            (geometry.normals[a + 2] +
                    geometry.normals[b + 2] +
                    geometry.normals[c + 2]) /
                3,
          ];
          expect(_dot(winding, normal), greaterThan(0));

          final radii = [a, b, c]
              .map(
                (offset) => math.sqrt(
                  geometry.vertices[offset] * geometry.vertices[offset] +
                      geometry.vertices[offset + 2] *
                          geometry.vertices[offset + 2],
                ),
              )
              .toList();
          if (radii.every((radius) => (radius - 3.97).abs() < 0.001)) {
            final radialX =
                (geometry.vertices[a] +
                    geometry.vertices[b] +
                    geometry.vertices[c]) /
                3;
            final radialZ =
                (geometry.vertices[a + 2] +
                    geometry.vertices[b + 2] +
                    geometry.vertices[c + 2]) /
                3;
            final radialLength = math.sqrt(
              radialX * radialX + radialZ * radialZ,
            );
            final radialNormal =
                (normal[0] * radialX + normal[2] * radialZ) / radialLength;
            expect(radialNormal, lessThan(-0.9));
            foundInnerWall = true;
          }
        }

        expect(foundInnerWall, isTrue);
      },
    );

    test('rejects invalid sector arguments', () {
      expect(
        () => Astara3dCelestialBandGeometry.createSector(
          index: 12,
          sectorCount: 12,
          innerRadius: 3,
          outerRadius: 4,
          thickness: 0.1,
        ),
        throwsRangeError,
      );
      expect(
        () => Astara3dCelestialBandGeometry.createSector(
          index: 0,
          sectorCount: 0,
          innerRadius: 3,
          outerRadius: 4,
          thickness: 0.1,
        ),
        throwsArgumentError,
      );
      expect(
        () => Astara3dCelestialBandGeometry.createSector(
          index: 0,
          sectorCount: 12,
          innerRadius: 4,
          outerRadius: 3,
          thickness: 0.1,
        ),
        throwsArgumentError,
      );
      expect(
        () => Astara3dCelestialBandGeometry.createSector(
          index: 0,
          sectorCount: 12,
          innerRadius: 3,
          outerRadius: 4,
          thickness: double.nan,
        ),
        throwsArgumentError,
      );
    });
  });
}

List<double> _latitudes(List<double> vertices) => [
  for (var vertex = 0; vertex < vertices.length; vertex += 3)
    math.atan2(
          vertices[vertex + 1],
          math.sqrt(
            vertices[vertex] * vertices[vertex] +
                vertices[vertex + 2] * vertices[vertex + 2],
          ),
        ) *
        180 /
        math.pi,
];

void _expectRadius(List<double> vertices, Matcher matcher) {
  for (var vertex = 0; vertex < vertices.length; vertex += 3) {
    final x = vertices[vertex];
    final y = vertices[vertex + 1];
    final z = vertices[vertex + 2];
    expect(math.sqrt(x * x + y * y + z * z), matcher);
  }
}

void _expectValidWinding(Geometry geometry) {
  for (var index = 0; index < geometry.indices.length; index += 3) {
    final a = geometry.indices[index] * 3;
    final b = geometry.indices[index + 1] * 3;
    final c = geometry.indices[index + 2] * 3;
    final winding = _cross(
      _subtract(geometry.vertices, b, a),
      _subtract(geometry.vertices, c, a),
    );
    final normal = <double>[
      (geometry.normals[a] + geometry.normals[b] + geometry.normals[c]) / 3,
      (geometry.normals[a + 1] +
              geometry.normals[b + 1] +
              geometry.normals[c + 1]) /
          3,
      (geometry.normals[a + 2] +
              geometry.normals[b + 2] +
              geometry.normals[c + 2]) /
          3,
    ];
    expect(_dot(winding, normal), greaterThan(0));
  }
}

double _angleDistance(double left, double right) {
  final difference = (left - right).abs();
  return math.min(difference, math.pi * 2 - difference);
}

double _longitudeDegrees(double x, double z) {
  var longitude = math.atan2(x, -z) * 180 / math.pi;
  if (longitude < 0) longitude += 360;
  return longitude;
}

List<double> _subtract(List<double> values, int left, int right) => [
  values[left] - values[right],
  values[left + 1] - values[right + 1],
  values[left + 2] - values[right + 2],
];

List<double> _cross(List<double> left, List<double> right) => [
  left[1] * right[2] - left[2] * right[1],
  left[2] * right[0] - left[0] * right[2],
  left[0] * right[1] - left[1] * right[0],
];

double _dot(List<double> left, List<double> right) =>
    left[0] * right[0] + left[1] * right[1] + left[2] * right[2];
