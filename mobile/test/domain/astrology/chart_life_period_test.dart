import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/chart_life_period.dart';

import '../../support/chart_life_period_fixtures.dart';

void main() {
  final period = ChartLifePeriod(
    planet: AstrologyPlanet.venus,
    start: cycleDay(2020, 1, 1),
    end: cycleDay(2020, 1, 11),
  );

  test('id includes planet and dates so recurring lords do not collide', () {
    final other = ChartLifePeriod(
      planet: AstrologyPlanet.venus,
      start: cycleDay(2030, 1, 1),
      end: cycleDay(2030, 1, 11),
    );
    expect(period.id, 'venus-2020-01-01-2020-01-11');
    expect(period.id, isNot(other.id));
  });

  test('phase is upcoming before start, current in range, past from end', () {
    expect(
      period.phaseAt(DateTime(2019, 12, 31)),
      ChartLifePeriodPhase.upcoming,
    );
    expect(
      period.phaseAt(DateTime(2020, 1, 1, 23)),
      ChartLifePeriodPhase.current,
    );
    expect(period.phaseAt(DateTime(2020, 1, 10)), ChartLifePeriodPhase.current);
    expect(period.phaseAt(DateTime(2020, 1, 11)), ChartLifePeriodPhase.past);
  });

  test('progress, remaining and starts-in use whole days', () {
    final now = DateTime(2020, 1, 4, 15);
    expect(period.progressAt(now), closeTo(0.3, 1e-9));
    expect(period.elapsedPercentAt(now), 30);
    expect(period.remainingPercentAt(now), 70);
    expect(period.remainingDaysAt(now), 7);
    expect(period.daysUntilStartAt(DateTime(2019, 12, 25)), 7);
  });

  test('progress is clamped for past and upcoming dates', () {
    expect(period.progressAt(DateTime(2021)), 1);
    expect(period.progressAt(DateTime(2019)), 0);
  });

  test('current period picks the match, else next upcoming, else last', () {
    final list = sampleLifePeriods();
    expect(
      ChartLifePeriod.pickDefault(list, DateTime(2024, 5, 5))?.id,
      list[0].id,
    );
    expect(
      ChartLifePeriod.pickDefault(list, DateTime(2000))?.id,
      list[0].id,
    );
    expect(
      ChartLifePeriod.pickDefault(list, DateTime(2050))?.id,
      list[1].id,
    );
    expect(ChartLifePeriod.pickDefault(const [], DateTime(2024)), isNull);
  });
}
