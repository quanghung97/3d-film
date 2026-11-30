import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/partner_chart_options.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_chart.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_story_facts.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const chart = Astara3dChart(
    mode: AstrologyMode.vedic,
    birthTimeVerified: true,
    houses: [
      Astara3dHouse(number: 1, sign: ZodiacSign.leo),
      Astara3dHouse(number: 2, sign: ZodiacSign.virgo),
      Astara3dHouse(number: 10, sign: ZodiacSign.taurus),
      Astara3dHouse(number: 11, sign: ZodiacSign.gemini),
    ],
    bodies: [
      Astara3dBody(
        planet: AstrologyPlanet.sun,
        sign: ZodiacSign.leo,
        degree: '5',
        houseNumber: 1,
      ),
      Astara3dBody(
        planet: AstrologyPlanet.venus,
        sign: ZodiacSign.leo,
        degree: '6',
        houseNumber: 1,
      ),
      Astara3dBody(
        planet: AstrologyPlanet.mercury,
        sign: ZodiacSign.leo,
        degree: '27',
        houseNumber: 1,
      ),
      Astara3dBody(
        planet: AstrologyPlanet.mars,
        sign: ZodiacSign.virgo,
        degree: '26',
        houseNumber: 2,
        motion: PartnerChartPlanetMotion.retrograde,
      ),
    ],
  );

  test('uses reported house signs, occupants and classical rulership', () {
    final facts = Astara3dStoryFacts.fromChart(chart);
    expect(facts.house(1), isNotNull);
    expect(facts.house(1)!.ruler, AstrologyPlanet.sun);
    expect(facts.house(1)!.occupants, [
      AstrologyPlanet.sun,
      AstrologyPlanet.venus,
      AstrologyPlanet.mercury,
    ]);
    expect(facts.house(10)!.ruler, AstrologyPlanet.venus);
    expect(facts.ruledHouses(AstrologyPlanet.mercury), [2, 11]);
    expect(facts.house(3), isNull);
  });

  test(
    'distinguishes same-sign bodies from close conjunctions and identifies the nakshatra lord',
    () {
      final facts = Astara3dStoryFacts.fromChart(chart);
      expect(facts.planet(AstrologyPlanet.sun), isNotNull);
      final sun = facts.planet(AstrologyPlanet.sun)!;
      expect(sun.coLocatedPlanets, [
        AstrologyPlanet.venus,
        AstrologyPlanet.mercury,
      ]);
      expect(sun.closeConjunctions, [
        (planet: AstrologyPlanet.venus, orb: 1.0),
      ]);
      expect(sun.nakshatraLord, AstrologyPlanet.ketu);
      expect(sun.dignity, Astara3dStoryDignity.ownSign);
    },
  );

  test('adds retrograde reverse aspects only for the demo domain rules', () {
    final facts = Astara3dStoryFacts.fromChart(chart);
    expect(facts.planet(AstrologyPlanet.mars), isNotNull);
    expect(facts.planet(AstrologyPlanet.mars)!.aspectHouses, [5, 8, 9]);
    expect(facts.domainAspectHouses(AstrologyPlanet.mars), [5, 7, 8, 9, 11]);
    expect(facts.planet(AstrologyPlanet.jupiter), isNull);
  });

  test(
    'leaves missing source positions unknown instead of inventing zero degrees',
    () {
      final facts = Astara3dStoryFacts.fromChart(
        const Astara3dChart(
          mode: AstrologyMode.vedic,
          birthTimeVerified: false,
          bodies: [
            Astara3dBody(planet: AstrologyPlanet.sun, sign: ZodiacSign.aries),
          ],
        ),
      );
      expect(facts.planet(AstrologyPlanet.sun), isNotNull);
      expect(facts.planet(AstrologyPlanet.sun)!.longitude, isNull);
      expect(facts.planet(AstrologyPlanet.sun)!.nakshatraLord, isNull);
      expect(facts.house(1), isNull);
    },
  );
}
