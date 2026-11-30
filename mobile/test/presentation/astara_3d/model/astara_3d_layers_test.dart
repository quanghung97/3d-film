import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/chart_life_period.dart';
import 'package:astara/domain/astrology/entities/planet_transit_result.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_chart.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_layers.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'selects the active three dasha tiers with exclusive end boundaries',
    () {
      final chart = Astara3dChart(
        mode: AstrologyMode.vedic,
        birthTimeVerified: true,
        bodies: const [
          Astara3dBody(planet: AstrologyPlanet.sun),
          Astara3dBody(planet: AstrologyPlanet.mars),
        ],
        lifePeriods: [
          ChartLifePeriod(
            planet: AstrologyPlanet.sun,
            start: DateTime.utc(2026),
            end: DateTime.utc(2027),
            children: [
              ChartLifePeriod(
                planet: AstrologyPlanet.moon,
                start: DateTime.utc(2026),
                end: DateTime.utc(2026, 6),
              ),
              ChartLifePeriod(
                planet: AstrologyPlanet.mars,
                start: DateTime.utc(2026, 6),
                end: DateTime.utc(2027),
                children: [
                  ChartLifePeriod(
                    planet: AstrologyPlanet.jupiter,
                    start: DateTime.utc(2026, 6),
                    end: DateTime.utc(2026, 7),
                  ),
                ],
              ),
            ],
          ),
        ],
      );
      final layers = Astara3dLayers.resolve(
        chart: chart,
        at: DateTime.utc(2026, 6),
      );
      expect(layers.dasha, [
        (
          tier: Astara3dDashaTier.maha,
          planet: AstrologyPlanet.sun,
          hasNatalBody: true,
        ),
        (
          tier: Astara3dDashaTier.antar,
          planet: AstrologyPlanet.mars,
          hasNatalBody: true,
        ),
        (
          tier: Astara3dDashaTier.praty,
          planet: AstrologyPlanet.jupiter,
          hasNatalBody: false,
        ),
      ]);
      expect(
        Astara3dLayers.resolve(chart: chart, at: DateTime.utc(2027)).dasha,
        isEmpty,
      );
    },
  );

  test('finds wraparound conjunctions and shows only the selected layer', () {
    const chart = Astara3dChart(
      mode: AstrologyMode.vedic,
      birthTimeVerified: true,
      bodies: [
        Astara3dBody(
          planet: AstrologyPlanet.sun,
          sign: ZodiacSign.pisces,
          degree: '29°',
        ),
        Astara3dBody(
          planet: AstrologyPlanet.mars,
          sign: ZodiacSign.cancer,
          degree: '10°',
        ),
        Astara3dBody(planet: AstrologyPlanet.jupiter, sign: ZodiacSign.aries),
      ],
    );
    const transits = PlanetTransitResult(
      status: PlanetTransitResultStatus.approximate,
      positions: [
        PlanetTransitPosition(
          planet: AstrologyPlanet.moon,
          longitudeDegrees: 1,
        ),
        PlanetTransitPosition(
          planet: AstrologyPlanet.venus,
          longitudeDegrees: 359.05,
        ),
        PlanetTransitPosition(
          planet: AstrologyPlanet.sun,
          longitudeDegrees: 100.5,
        ),
      ],
    );
    final overview = Astara3dLayers.resolve(
      chart: chart,
      transits: transits,
      at: DateTime.utc(2026),
    );
    expect(overview.conjunctions, hasLength(3));
    expect(overview.visibleConjunctions, isEmpty);
    final selected = Astara3dLayers.resolve(
      chart: chart,
      transits: transits,
      at: DateTime.utc(2026),
      selectedTargetId: 'planet-sun',
    );
    expect(selected.visibleConjunctions.map((c) => c.transitPlanet), [
      AstrologyPlanet.moon,
      AstrologyPlanet.venus,
    ]);
    expect(selected.visibleConjunctions.first.separationDegrees, 2);
    expect(selected.visibleConjunctions.first.signedDifferenceDegrees, 2);
    expect(selected.visibleConjunctions.last.exact, isTrue);
    final event = selected.visibleConjunctions.last;
    final selectedEvent = Astara3dLayers.resolve(
      chart: chart,
      transits: transits,
      at: DateTime.utc(2026),
      selectedConjunctionId: event.id,
    );
    expect(selectedEvent.visibleConjunctions, [event]);
    final transitSelected = Astara3dLayers.resolve(
      chart: chart,
      transits: transits,
      at: DateTime.utc(2026),
      selectedTargetId: 'transit-sun',
    );
    expect(transitSelected.visibleConjunctions.map((c) => c.natalPlanet), [
      AstrologyPlanet.mars,
    ]);
  });

  test('does not use unavailable transit positions or unverified periods', () {
    final chart = Astara3dChart(
      mode: AstrologyMode.vedic,
      birthTimeVerified: false,
      bodies: const [
        Astara3dBody(
          planet: AstrologyPlanet.sun,
          sign: ZodiacSign.aries,
          degree: '2°',
        ),
      ],
      lifePeriods: [
        ChartLifePeriod(
          planet: AstrologyPlanet.sun,
          start: DateTime.utc(2025),
          end: DateTime.utc(2027),
        ),
      ],
    );
    const transits = PlanetTransitResult(
      status: PlanetTransitResultStatus.unavailable,
      positions: [
        PlanetTransitPosition(
          planet: AstrologyPlanet.moon,
          longitudeDegrees: 2,
        ),
      ],
    );
    final layers = Astara3dLayers.resolve(
      chart: chart,
      transits: transits,
      at: DateTime.utc(2026),
      selectedTargetId: 'planet-sun',
    );
    expect(layers.dasha, isEmpty);
    expect(layers.conjunctions, isEmpty);
  });
}
