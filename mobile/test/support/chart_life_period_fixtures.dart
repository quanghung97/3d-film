import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/chart_life_period.dart';

/// Date-only UTC helper for fixtures.
DateTime cycleDay(int year, int month, int day) =>
    DateTime.utc(year, month, day);

/// Two majors, each with two sub-periods.
///
/// Venus 2010-01-01..2030-01-01 contains Venus/Sun and Venus/Moon.
List<ChartLifePeriod> sampleLifePeriods() => [
  ChartLifePeriod(
    planet: AstrologyPlanet.venus,
    start: cycleDay(2010, 1, 1),
    end: cycleDay(2030, 1, 1),
    children: [
      ChartLifePeriod(
        planet: AstrologyPlanet.sun,
        start: cycleDay(2020, 1, 1),
        end: cycleDay(2026, 1, 1),
      ),
      ChartLifePeriod(
        planet: AstrologyPlanet.moon,
        start: cycleDay(2026, 1, 1),
        end: cycleDay(2030, 1, 1),
      ),
    ],
  ),
  ChartLifePeriod(
    planet: AstrologyPlanet.sun,
    start: cycleDay(2030, 1, 1),
    end: cycleDay(2036, 1, 1),
    children: [
      ChartLifePeriod(
        planet: AstrologyPlanet.mars,
        start: cycleDay(2030, 1, 1),
        end: cycleDay(2033, 1, 1),
      ),
      ChartLifePeriod(
        planet: AstrologyPlanet.saturn,
        start: cycleDay(2033, 1, 1),
        end: cycleDay(2036, 1, 1),
      ),
    ],
  ),
];

/// [count] consecutive 10-year majors starting in 2000.
List<ChartLifePeriod> manyLifePeriods(int count) => [
  for (var i = 0; i < count; i++)
    ChartLifePeriod(
      planet: AstrologyPlanet.values[i % 7],
      start: cycleDay(2000 + i * 10, 1, 1),
      end: cycleDay(2010 + i * 10, 1, 1),
    ),
];

/// Western `period.planetaryPeriods` JSON as stored by the engine.
Map<String, dynamic> westernPeriodsJson() => {
  'currentPeriod': {
    'planet': 'Venus',
    'elapsed': 'stale',
    'remaining': 'stale',
  },
  'majorPeriods': [
    {
      'planet': 'Venus',
      'startDate': '2010-01-01',
      'endDate': '2030-01-01',
      'subPeriods': [
        {'planet': 'Sun', 'startDate': '2020-01-01', 'endDate': '2026-01-01'},
        {
          'planet': 'North Node',
          'startDate': '2026-01-01T00:00:00.000Z',
          'endDate': '2030-01-01',
        },
        {
          'planet': 'Vulcan',
          'startDate': '2026-01-01',
          'endDate': '2027-01-01',
        },
        {'planet': 'Moon', 'startDate': 'garbage', 'endDate': '2027-01-01'},
      ],
    },
    {
      'planet': 'South Node',
      'startDate': '2030-01-01',
      'endDate': '2036-01-01',
    },
    {'planet': 'Pluto', 'startDate': '2036-01-01'},
  ],
};
