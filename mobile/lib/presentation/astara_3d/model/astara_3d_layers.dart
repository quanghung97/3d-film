import 'dart:math' as math;

import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/chart_life_period.dart';
import 'package:astara/domain/astrology/entities/planet_transit_result.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_chart.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_coordinates.dart';

/// The three nested Vimshottari period levels displayed by the demo.
enum Astara3dDashaTier { maha, antar, praty }

typedef Astara3dDashaHighlight = ({
  Astara3dDashaTier tier,
  AstrologyPlanet planet,
  bool hasNatalBody,
});

typedef Astara3dConjunction = ({
  String id,
  AstrologyPlanet natalPlanet,
  AstrologyPlanet transitPlanet,
  double natalLongitudeDegrees,
  double transitLongitudeDegrees,
  double separationDegrees,
  double signedDifferenceDegrees,
  bool exact,
});

/// Dasha highlights and natal/transit conjunctions at one chart instant.
final class Astara3dLayers {
  const Astara3dLayers({
    required this.dasha,
    required this.conjunctions,
    required this.visibleConjunctions,
  });

  factory Astara3dLayers.resolve({
    required Astara3dChart chart,
    required DateTime at,
    PlanetTransitResult? transits,
    String? selectedTargetId,
    String? selectedConjunctionId,
  }) {
    final dasha = <Astara3dDashaHighlight>[];
    if (chart.birthTimeVerified) {
      var periods = chart.lifePeriods;
      for (final tier in Astara3dDashaTier.values) {
        ChartLifePeriod? active;
        for (final period in periods) {
          if (!at.isBefore(period.start) && at.isBefore(period.end)) {
            active = period;
            break;
          }
        }
        if (active == null) break;
        if (active.planet != AstrologyPlanet.unknown) {
          dasha.add((
            tier: tier,
            planet: active.planet,
            hasNatalBody: chart.bodies.any(
              (body) => body.planet == active!.planet,
            ),
          ));
        }
        periods = active.children;
      }
    }

    final conjunctions = <Astara3dConjunction>[];
    if (transits?.status == PlanetTransitResultStatus.approximate) {
      for (final natal in chart.bodies) {
        final sign = natal.sign;
        final degree = Astara3dCoordinates.parseDegree(natal.degree);
        if (natal.planet == AstrologyPlanet.unknown ||
            sign == null ||
            sign.index >= 12 ||
            degree == null) {
          continue;
        }
        final natalLongitude = sign.index * 30 + degree;
        for (final transit in transits!.positions) {
          final longitude = transit.longitudeDegrees;
          if (transit.planet == AstrologyPlanet.unknown ||
              !longitude.isFinite ||
              longitude < 0 ||
              longitude >= 360) {
            continue;
          }
          final difference = (longitude - natalLongitude + 540) % 360 - 180;
          final separation = math.min(difference.abs(), 360 - difference.abs());
          if (separation > 2) continue;
          conjunctions.add((
            id: 'conjunction:${natal.planet.wireValue.toLowerCase()}:${transit.planet.wireValue.toLowerCase()}',
            natalPlanet: natal.planet,
            transitPlanet: transit.planet,
            natalLongitudeDegrees: natalLongitude,
            transitLongitudeDegrees: longitude,
            separationDegrees: separation,
            signedDifferenceDegrees: difference,
            exact: separation <= 0.1,
          ));
        }
      }
    }
    final visible = conjunctions
        .where((event) {
          if (selectedConjunctionId != null) {
            return event.id == selectedConjunctionId;
          }
          return selectedTargetId ==
                  'planet-${event.natalPlanet.wireValue.toLowerCase()}' ||
              selectedTargetId ==
                  'transit-${event.transitPlanet.wireValue.toLowerCase()}';
        })
        .toList(growable: false);
    return Astara3dLayers(
      dasha: List.unmodifiable(dasha),
      conjunctions: List.unmodifiable(conjunctions),
      visibleConjunctions: List.unmodifiable(visible),
    );
  }

  final List<Astara3dDashaHighlight> dasha;
  final List<Astara3dConjunction> conjunctions;
  final List<Astara3dConjunction> visibleConjunctions;
}
