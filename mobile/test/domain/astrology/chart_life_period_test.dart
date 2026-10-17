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

  test('meaning is optional and does not change period identity', () {
    final localized = ChartLifePeriod(
      planet: period.planet,
      start: period.start,
      end: period.end,
      meaning: const {'vi': '  **Giai đoạn**\n\nNội dung.  '},
    );
    expect(period.meaning, isNull);
    expect(localized.meaning, {'vi': '  **Giai đoạn**\n\nNội dung.  '});
    expect(localized.id, period.id);
  });

  test('meaning cannot be changed through the entity', () {
    final localized = ChartLifePeriod(
      planet: period.planet,
      start: period.start,
      end: period.end,
      meaning: {'en': 'Original meaning'},
    );
    expect(
      () => localized.meaning!['en'] = 'Changed meaning',
      throwsUnsupportedError,
    );
    expect(() => localized.meaning!.clear(), throwsUnsupportedError);
    expect(localized.meaning, {'en': 'Original meaning'});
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

  group('pickDefault', () {
    final now = DateTime(2024, 5, 5);

    test('selects the latest-starting ongoing period regardless of order', () {
      final older = _period(AstrologyPlanet.venus, 2010, 2030);
      final latest = _period(AstrologyPlanet.sun, 2024, 2026);
      final past = _period(AstrologyPlanet.moon, 2000, 2005);
      final future = _period(AstrologyPlanet.mars, 2030, 2035);

      for (final periods in [
        [older, future, latest, past],
        [past, latest, future, older],
      ]) {
        expect(ChartLifePeriod.pickDefault(periods, now), same(latest));
      }
    });

    test('breaks ongoing start ties by latest end, then ascending id', () {
      final shorter = _period(AstrologyPlanet.venus, 2020, 2025);
      final longer = _period(AstrologyPlanet.venus, 2020, 2030);
      final idFirst = _period(AstrologyPlanet.moon, 2020, 2030);

      for (final periods in [
        [shorter, longer],
        [longer, shorter],
      ]) {
        expect(ChartLifePeriod.pickDefault(periods, now), same(longer));
      }
      for (final periods in [
        [shorter, longer, idFirst],
        [longer, idFirst, shorter],
        [idFirst, shorter, longer],
      ]) {
        expect(ChartLifePeriod.pickDefault(periods, now), same(idFirst));
      }
    });

    test('selects the earliest future start rather than list order', () {
      final past = _period(AstrologyPlanet.moon, 2000, 2005);
      final later = _period(AstrologyPlanet.venus, 2030, 2040);
      final next = _period(AstrologyPlanet.sun, 2025, 2028);

      for (final periods in [
        [past, later, next],
        [next, later, past],
      ]) {
        expect(ChartLifePeriod.pickDefault(periods, now), same(next));
      }
    });

    test('breaks future start ties by earliest end, then ascending id', () {
      final longer = _period(AstrologyPlanet.venus, 2025, 2030);
      final shorter = _period(AstrologyPlanet.venus, 2025, 2028);
      final idFirst = _period(AstrologyPlanet.moon, 2025, 2028);

      for (final periods in [
        [longer, shorter],
        [shorter, longer],
      ]) {
        expect(ChartLifePeriod.pickDefault(periods, now), same(shorter));
      }
      for (final periods in [
        [longer, shorter, idFirst],
        [shorter, idFirst, longer],
        [idFirst, longer, shorter],
      ]) {
        expect(ChartLifePeriod.pickDefault(periods, now), same(idFirst));
      }
    });

    test('selects the latest past end, not latest start or last item', () {
      final latestEnd = _period(AstrologyPlanet.venus, 2000, 2023);
      final latestStart = _period(AstrologyPlanet.sun, 2020, 2022);
      final oldest = _period(AstrologyPlanet.moon, 1990, 1995);

      for (final periods in [
        [latestEnd, latestStart, oldest],
        [latestStart, oldest, latestEnd],
      ]) {
        expect(ChartLifePeriod.pickDefault(periods, now), same(latestEnd));
      }
    });

    test('breaks past end ties by latest start, then ascending id', () {
      final earlier = _period(AstrologyPlanet.venus, 2000, 2023);
      final later = _period(AstrologyPlanet.venus, 2020, 2023);
      final idFirst = _period(AstrologyPlanet.moon, 2020, 2023);

      for (final periods in [
        [earlier, later],
        [later, earlier],
      ]) {
        expect(ChartLifePeriod.pickDefault(periods, now), same(later));
      }
      for (final periods in [
        [idFirst, later, earlier],
        [earlier, idFirst, later],
        [later, earlier, idFirst],
      ]) {
        expect(ChartLifePeriod.pickDefault(periods, now), same(idFirst));
      }
    });

    test('does not reorder the input and accepts an unmodifiable list', () {
      final older = _period(AstrologyPlanet.venus, 2010, 2030);
      final latest = _period(AstrologyPlanet.sun, 2024, 2026);
      final periods = [older, latest];
      final original = List<ChartLifePeriod>.of(periods);

      ChartLifePeriod.pickDefault(periods, now);
      expect(periods, orderedEquals(original));
      expect(
        ChartLifePeriod.pickDefault(List.unmodifiable(periods), now),
        same(latest),
      );
    });

    test('keeps calendar-day semantics and exclusive end boundaries', () {
      final previous = ChartLifePeriod(
        planet: AstrologyPlanet.venus,
        start: cycleDay(2024, 1, 1),
        end: cycleDay(2024, 5, 5),
      );
      final startingToday = ChartLifePeriod(
        planet: AstrologyPlanet.sun,
        start: cycleDay(2024, 5, 5),
        end: cycleDay(2024, 5, 6),
      );
      final next = ChartLifePeriod(
        planet: AstrologyPlanet.moon,
        start: cycleDay(2024, 5, 6),
        end: cycleDay(2024, 6, 1),
      );
      final periods = [next, previous, startingToday];

      for (final reference in [
        DateTime(2024, 5, 5),
        DateTime(2024, 5, 5, 23, 59),
        DateTime.utc(2024, 5, 5, 23, 59),
      ]) {
        expect(
          ChartLifePeriod.pickDefault(periods, reference),
          same(startingToday),
        );
      }
      expect(
        ChartLifePeriod.pickDefault(periods, DateTime(2024, 5, 6)),
        same(next),
      );
    });
  });

  test('current period picks the match, else next upcoming, else last', () {
    final list = sampleLifePeriods();
    expect(
      ChartLifePeriod.pickDefault(list, DateTime(2024, 5, 5))?.id,
      list[0].id,
    );
    expect(ChartLifePeriod.pickDefault(list, DateTime(2000))?.id, list[0].id);
    expect(ChartLifePeriod.pickDefault(list, DateTime(2050))?.id, list[1].id);
    expect(ChartLifePeriod.pickDefault(const [], DateTime(2024)), isNull);
  });
}

ChartLifePeriod _period(AstrologyPlanet planet, int startYear, int endYear) =>
    ChartLifePeriod(
      planet: planet,
      start: cycleDay(startYear, 1, 1),
      end: cycleDay(endYear, 1, 1),
    );
