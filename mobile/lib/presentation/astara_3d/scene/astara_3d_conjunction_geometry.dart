import 'dart:math' as math;
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_layers.dart';
import 'package:thermion_flutter/thermion_flutter.dart';

/// Fixed-capacity ribbons connecting natal and transit chart-local positions.
abstract final class Astara3dConjunctionGeometry {
  static const capacity = 12;
  static const vertexValuesPerLink = 12;
  static const width = 0.012;

  static List<({Vector3 start, Vector3 end})> linksFor(
    List<Astara3dConjunction> conjunctions,
    Map<String, Vector3> positions,
  ) => [
    for (final conjunction in conjunctions)
      if (positions['planet-${conjunction.natalPlanet.wireValue.toLowerCase()}']
          case final start?)
        if (positions['transit-${conjunction.transitPlanet.wireValue.toLowerCase()}']
            case final end?)
          (start: start, end: end),
  ];

  static Float32List verticesFor(List<({Vector3 start, Vector3 end})> links) {
    final vertices = Float32List(capacity * vertexValuesPerLink);
    for (var index = 0; index < math.min(capacity, links.length); index++) {
      final link = links[index];
      final dx = link.end.x - link.start.x;
      final dz = link.end.z - link.start.z;
      final length = math.sqrt(dx * dx + dz * dz);
      final sideX = length > 0.00001 ? -dz / length : 1.0;
      final sideZ = length > 0.00001 ? dx / length : 0.0;
      final x = sideX * width / 2;
      final z = sideZ * width / 2;
      final offset = index * vertexValuesPerLink;
      vertices.setRange(offset, offset + vertexValuesPerLink, [
        link.start.x + x,
        link.start.y,
        link.start.z + z,
        link.start.x - x,
        link.start.y,
        link.start.z - z,
        link.end.x + x,
        link.end.y,
        link.end.z + z,
        link.end.x - x,
        link.end.y,
        link.end.z - z,
      ]);
    }
    return vertices;
  }

  static Geometry emptyGeometry() => Geometry(verticesFor(const []), [
    for (var index = 0; index < capacity; index++) ...[
      index * 4,
      index * 4 + 2,
      index * 4 + 3,
      index * 4,
      index * 4 + 3,
      index * 4 + 1,
    ],
  ]);
}
