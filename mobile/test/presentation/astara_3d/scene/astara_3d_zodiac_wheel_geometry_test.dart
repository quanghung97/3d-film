import 'dart:math' as math;

import 'package:astara/domain/astrology/entities/zodiac_sign.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_zodiac_wheel_geometry.dart';
import 'package:thermion_dart/thermion_dart.dart';

void main() {
  group('Astara3dZodiacWheelGeometry', () {
    test('builds twelve equal sectors around the zodiac sign axis', () {
      final geometry = Astara3dZodiacWheelGeometry.create();
      final sectorBoundaryAngles = _spokeAngles(geometry);

      expect(Astara3dZodiacWheelGeometry.sectorCount, 12);
      expect(geometry.primitiveType, PrimitiveType.TRIANGLES);
      expect(geometry.indices.length % 3, 0);
      expect(sectorBoundaryAngles, hasLength(12));

      for (
        var sector = 0;
        sector < Astara3dZodiacWheelGeometry.sectorCount;
        sector++
      ) {
        final angle = sector * 30 * math.pi / 180;
        expect(
          sectorBoundaryAngles.any(
            (boundaryAngle) => _angleDistance(boundaryAngle, angle) < 0.001,
          ),
          isTrue,
          reason: 'Sector boundary $sector should lie at ${sector * 30}°.',
        );
      }
    });

    test('places Roman house numerals only at known house signs', () {
      final noHouseRecords = Astara3dZodiacWheelGeometry.create();
      final unknownHouseRecord = Astara3dZodiacWheelGeometry.create(
        houseSigns: const {1: ZodiacSign.unknown},
      );
      const houseSigns = {1: ZodiacSign.leo};
      final knownHouseRecord = Astara3dZodiacWheelGeometry.create(
        houseSigns: houseSigns,
      );

      expect(
        unknownHouseRecord.vertices.toList(),
        equals(noHouseRecords.vertices.toList()),
      );
      expect(
        Astara3dZodiacWheelGeometry.houseNumberRadiusFor(1, const {}),
        isNull,
      );
      expect(
        Astara3dZodiacWheelGeometry.houseNumberRadiusFor(1, const {
          1: ZodiacSign.unknown,
        }),
        isNull,
      );

      final numeralVertices = knownHouseRecord.vertices
          .skip(noHouseRecords.vertices.length)
          .toList();
      expect(numeralVertices, isNotEmpty);
      expect(
        Astara3dZodiacWheelGeometry.houseNumberRadiusFor(1, houseSigns),
        Astara3dZodiacWheelGeometry.houseNumberRadius,
      );

      final centerX = _average(numeralVertices, 0);
      final centerZ = _average(numeralVertices, 2);
      final angle = (ZodiacSign.leo.index * 30 + 15) * math.pi / 180;
      expect(math.atan2(centerX, -centerZ), closeTo(angle, 0.001));
      expect(
        math.sqrt(centerX * centerX + centerZ * centerZ),
        closeTo(Astara3dZodiacWheelGeometry.houseNumberRadius, 0.001),
      );
    });

    test('keeps its indexed dial vertices inside the mobile scene radius', () {
      final geometry = Astara3dZodiacWheelGeometry.create();

      expect(geometry.vertices.length % 3, 0);
      expect(geometry.indices.length % 3, 0);
      for (final index in geometry.indices) {
        expect(index, inInclusiveRange(0, geometry.vertices.length ~/ 3 - 1));
      }
      for (var index = 0; index < geometry.vertices.length; index += 3) {
        final radius = math.sqrt(
          geometry.vertices[index] * geometry.vertices[index] +
              geometry.vertices[index + 2] * geometry.vertices[index + 2],
        );
        expect(
          radius,
          lessThanOrEqualTo(Astara3dZodiacWheelGeometry.maxRadius + 0.001),
        );
      }
    });
  });
}

List<double> _spokeAngles(Geometry geometry) {
  final vertices = geometry.vertices;
  final angles = <double>[];
  for (var offset = 0; offset < vertices.length; offset += 12) {
    var minRadius = double.infinity;
    var maxRadius = 0.0;
    var centerX = 0.0;
    var centerZ = 0.0;
    for (var corner = 0; corner < 4; corner++) {
      final x = vertices[offset + corner * 3];
      final z = vertices[offset + corner * 3 + 2];
      final radius = math.sqrt(x * x + z * z);
      minRadius = math.min(minRadius, radius);
      maxRadius = math.max(maxRadius, radius);
      centerX += x / 4;
      centerZ += z / 4;
    }
    if ((minRadius - Astara3dZodiacWheelGeometry.innerRadius).abs() < 0.001 &&
        (maxRadius - Astara3dZodiacWheelGeometry.outerRadius).abs() < 0.001) {
      var angle = math.atan2(centerX, -centerZ);
      if (angle < 0) angle += math.pi * 2;
      angles.add(angle);
    }
  }
  return angles;
}

double _average(List<double> vertices, int coordinateOffset) {
  var total = 0.0;
  for (var index = coordinateOffset; index < vertices.length; index += 3) {
    total += vertices[index];
  }
  return total / (vertices.length ~/ 3);
}

double _angleDistance(double left, double right) {
  final difference = (left - right).abs();
  return math.min(difference, math.pi * 2 - difference);
}
