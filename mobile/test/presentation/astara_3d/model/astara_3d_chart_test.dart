import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/chart_life_period.dart';
import 'package:astara/domain/astrology/entities/partner_chart_options.dart';
import 'package:astara/domain/astrology/entities/partner_chart_result.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_chart.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Astara3dChart.fromResult', () {
    test('maps Vedic placements, houses, aspects and periods', () {
      final result = VedicPartnerChartResult(
        birthInfo: const PartnerChartBirthInfo(
          date: '1995-04-04',
          time: '06:40:00',
        ),
        ascendant: const VedicPartnerChartAscendant(
          degree: '12° 34′',
          sign: ZodiacSign.leo,
          nakshatra: 'Magha',
          pada: 2,
        ),
        houses: [
          const VedicPartnerChartHouse(
            house: 1,
            sign: ZodiacSign.leo,
            planets: [
              VedicPartnerChartPlanet(
                planet: AstrologyPlanet.sun,
                sign: ZodiacSign.leo,
                degree: '4° 12′',
                motion: PartnerChartPlanetMotion.direct,
                nakshatra: 'Magha',
                pada: 2,
              ),
            ],
            aspectedBy: [
              PartnerChartAspect(
                planet: AstrologyPlanet.moon,
                houseCount: 7,
                strength: 'full',
              ),
            ],
          ),
        ],
        lifePeriods: [
          ChartLifePeriod(
            planet: AstrologyPlanet.sun,
            start: DateTime.utc(2020),
            end: DateTime.utc(2026),
          ),
        ],
      );

      final chart = Astara3dChart.fromResult(result, birthTimeVerified: true);

      expect(chart.mode, AstrologyMode.vedic);
      expect(chart.birthDate, '1995-04-04');
      expect(chart.birthTime, '06:40:00');
      expect(chart.ascendantSign, ZodiacSign.leo);
      expect(chart.ascendantDegree, '12° 34′');
      expect(chart.bodies, hasLength(1));
      expect(chart.bodies.single.planet, AstrologyPlanet.sun);
      expect(chart.bodies.single.sign, ZodiacSign.leo);
      expect(chart.bodies.single.degree, '4° 12′');
      expect(chart.bodies.single.houseNumber, 1);
      expect(chart.bodies.single.lunarMansion, 'Magha');
      expect(chart.houses.map((house) => house.number), [1]);
      expect(chart.aspects.single.sourcePlanet, AstrologyPlanet.moon);
      expect(chart.aspects.single.targetHouseNumber, 1);
      expect(chart.lifePeriods.single.planet, AstrologyPlanet.sun);
    });

    test('maps Western records into the same scene model', () {
      final result = WesternPartnerChartResult(
        ascendant: const WesternPartnerChartAscendant(
          degree: '18° 05′',
          sign: ZodiacSign.libra,
          lunarMansion: 'Swati',
          mansionQuarter: 3,
        ),
        houses: [
          const WesternPartnerChartHouse(
            house: 7,
            sign: ZodiacSign.aries,
            planets: [
              WesternPartnerChartPlanet(
                planet: AstrologyPlanet.mars,
                sign: ZodiacSign.aries,
                degree: '18° 05′',
                lunarMansion: 'Bharani',
                mansionQuarter: 1,
              ),
            ],
            aspectedBy: [
              PartnerChartAspect(
                planet: AstrologyPlanet.saturn,
                houseCount: 10,
                strength: 'moderate',
              ),
            ],
          ),
        ],
        lifePeriods: [
          ChartLifePeriod(
            planet: AstrologyPlanet.venus,
            start: DateTime.utc(2024),
            end: DateTime.utc(2034),
          ),
        ],
      );

      final chart = Astara3dChart.fromResult(result, birthTimeVerified: true);

      expect(chart.mode, AstrologyMode.western);
      expect(chart.ascendantSign, ZodiacSign.libra);
      expect(chart.ascendantDegree, '18° 05′');
      expect(chart.bodies.single.planet, AstrologyPlanet.mars);
      expect(chart.bodies.single.houseNumber, 7);
      expect(chart.bodies.single.lunarMansion, 'Bharani');
      expect(chart.houses.single.sign, ZodiacSign.aries);
      expect(chart.aspects.single.sourcePlanet, AstrologyPlanet.saturn);
      expect(chart.lifePeriods.single.planet, AstrologyPlanet.venus);
    });

    test(
      'uses a house-reported ascendant when the top-level field is absent',
      () {
        final chart = Astara3dChart.fromResult(
          const VedicPartnerChartResult(
            houses: [
              VedicPartnerChartHouse(
                house: 1,
                sign: ZodiacSign.leo,
                ascendantSign: ZodiacSign.leo,
              ),
            ],
          ),
          birthTimeVerified: true,
        );

        expect(chart.ascendantSign, ZodiacSign.leo);
        expect(chart.ascendantDegree, isNull);

        final westernChart = Astara3dChart.fromResult(
          const WesternPartnerChartResult(
            houses: [
              WesternPartnerChartHouse(
                house: 1,
                sign: ZodiacSign.libra,
                ascendantSign: ZodiacSign.libra,
              ),
            ],
          ),
          birthTimeVerified: true,
        );

        expect(westernChart.ascendantSign, ZodiacSign.libra);
      },
    );

    test('omits time-dependent details for an unverified birth time', () {
      final result = VedicPartnerChartResult(
        birthInfo: const PartnerChartBirthInfo(
          date: '1995-04-04',
          time: '06:40:00',
        ),
        ascendant: const VedicPartnerChartAscendant(
          degree: '12° 34′',
          sign: ZodiacSign.leo,
        ),
        houses: [
          const VedicPartnerChartHouse(
            house: 1,
            sign: ZodiacSign.leo,
            planets: [
              VedicPartnerChartPlanet(
                planet: AstrologyPlanet.sun,
                sign: ZodiacSign.leo,
                degree: '4° 12′',
              ),
            ],
            aspectedBy: [PartnerChartAspect(planet: AstrologyPlanet.moon)],
          ),
        ],
        lifePeriods: [
          ChartLifePeriod(
            planet: AstrologyPlanet.sun,
            start: DateTime.utc(2020),
            end: DateTime.utc(2026),
          ),
        ],
      );

      final chart = Astara3dChart.fromResult(result, birthTimeVerified: false);

      expect(chart.bodies, hasLength(1));
      expect(chart.birthDate, isNull);
      expect(chart.birthTime, isNull);
      expect(chart.bodies.single.houseNumber, isNull);
      expect(chart.ascendantSign, isNull);
      expect(chart.ascendantDegree, isNull);
      expect(chart.houses, isEmpty);
      expect(chart.aspects, isEmpty);
      expect(chart.lifePeriods, isEmpty);
    });

    test(
      'skips invalid houses and unknown planets without inventing values',
      () {
        const result = WesternPartnerChartResult(
          houses: [
            WesternPartnerChartHouse(
              house: 0,
              sign: ZodiacSign.leo,
              planets: [
                WesternPartnerChartPlanet(planet: AstrologyPlanet.jupiter),
              ],
            ),
            WesternPartnerChartHouse(
              house: 2,
              sign: ZodiacSign.unknown,
              planets: [
                WesternPartnerChartPlanet(planet: AstrologyPlanet.unknown),
                WesternPartnerChartPlanet(planet: AstrologyPlanet.jupiter),
              ],
            ),
          ],
        );

        final chart = Astara3dChart.fromResult(result, birthTimeVerified: true);

        expect(chart.houses.map((house) => house.number), [2]);
        expect(chart.houses.single.sign, isNull);
        expect(chart.bodies.map((body) => body.planet), [
          AstrologyPlanet.jupiter,
        ]);
        expect(chart.bodies.single.houseNumber, 2);
        expect(chart.bodies.single.sign, isNull);
      },
    );
  });
}
