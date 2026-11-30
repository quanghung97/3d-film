import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_layers.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_conjunction_geometry.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thermion_flutter/thermion_flutter.dart';

void main() {
  test('ribbons connect the actual natal and transit endpoints', () {
    final start = Vector3(3, 0.3, -1);
    final end = Vector3(2, 0.8, -2);
    final vertices = Astara3dConjunctionGeometry.verticesFor([
      (start: start, end: end),
    ]);
    expect(vertices.length, Astara3dConjunctionGeometry.capacity * 12);
    expect((vertices[0] + vertices[3]) / 2, closeTo(start.x, 0.0001));
    expect((vertices[1] + vertices[4]) / 2, closeTo(start.y, 0.0001));
    expect((vertices[2] + vertices[5]) / 2, closeTo(start.z, 0.0001));
    expect((vertices[6] + vertices[9]) / 2, closeTo(end.x, 0.0001));
    expect((vertices[7] + vertices[10]) / 2, closeTo(end.y, 0.0001));
    expect((vertices[8] + vertices[11]) / 2, closeTo(end.z, 0.0001));
    expect(vertices.sublist(12).every((value) => value == 0), isTrue);
  });

  test('handles coincident orbital longitudes without non-finite vertices', () {
    final vertices = Astara3dConjunctionGeometry.verticesFor([
      (start: Vector3(1, 0.3, 2), end: Vector3(1, 0.8, 2)),
    ]);
    expect(vertices.every((value) => value.isFinite), isTrue);
    expect((vertices[0] - vertices[3]).abs(), greaterThan(0));
  });

  test('only connects events with both actual scene positions', () {
    const events = <Astara3dConjunction>[
      (
        id: 'a',
        natalPlanet: AstrologyPlanet.sun,
        transitPlanet: AstrologyPlanet.moon,
        natalLongitudeDegrees: 3,
        transitLongitudeDegrees: 4,
        separationDegrees: 1,
        signedDifferenceDegrees: 1,
        exact: false,
      ),
      (
        id: 'b',
        natalPlanet: AstrologyPlanet.mars,
        transitPlanet: AstrologyPlanet.venus,
        natalLongitudeDegrees: 3,
        transitLongitudeDegrees: 4,
        separationDegrees: 1,
        signedDifferenceDegrees: 1,
        exact: false,
      ),
    ];
    final natal = Vector3(3, 1, 2);
    final transit = Vector3(4, 2, 3);
    final links = Astara3dConjunctionGeometry.linksFor(events, {
      'planet-sun': natal,
      'transit-moon': transit,
      'planet-mars': Vector3(1, 2, 3),
    });
    expect(links, [(start: natal, end: transit)]);
    expect(Astara3dConjunctionGeometry.linksFor([], {}), isEmpty);
  });
}
