import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/presentation/nav_home/cubit/home_upcoming_transits_cubit.dart';

import '../../../support/fake_transit_repository.dart';
import '../../../support/upcoming_transit_fixtures.dart';

void main() {
  test('starts loading, before the first answer arrives', () async {
    final cubit = HomeUpcomingTransitsCubit(FakeTransitRepository());
    addTearDown(cubit.close);

    expect(cubit.state, const HomeUpcomingTransitsState.loading());
  });

  test('shows the loaded transits, soonest first', () async {
    final repository = FakeTransitRepository();
    final cubit = HomeUpcomingTransitsCubit(repository);
    addTearDown(cubit.close);

    await cubit.load();

    expect(
      cubit.state,
      HomeUpcomingTransitsState.success(UpcomingTransitFixtures.transits),
    );
    expect(repository.upcomingCallCount, 1);
  });

  test('tells a quiet window apart from a failure', () async {
    final cubit = HomeUpcomingTransitsCubit(
      FakeTransitRepository(upcoming: const []),
    );
    addTearDown(cubit.close);

    await cubit.load();

    expect(cubit.state, const HomeUpcomingTransitsState.empty());
  });

  test('reports a failed read', () async {
    final cubit = HomeUpcomingTransitsCubit(
      FakeTransitRepository()
        ..upcomingFailure = const AppFailure(AppFailureReason.network),
    );
    addTearDown(cubit.close);

    await cubit.load();

    expect(cubit.state, const HomeUpcomingTransitsState.failure());
  });

  test('a retry after a failure goes back through loading', () async {
    final repository = FakeTransitRepository()
      ..upcomingFailure = const AppFailure(AppFailureReason.network);
    final cubit = HomeUpcomingTransitsCubit(repository);
    addTearDown(cubit.close);
    await cubit.load();
    final states = <HomeUpcomingTransitsState>[];
    final subscription = cubit.stream.listen(states.add);
    addTearDown(subscription.cancel);

    repository.upcomingFailure = null;
    await cubit.load();
    // The state stream delivers asynchronously.
    await Future<void>.delayed(Duration.zero);

    expect(states, [
      const HomeUpcomingTransitsState.loading(),
      HomeUpcomingTransitsState.success(UpcomingTransitFixtures.transits),
    ]);
    expect(repository.upcomingCallCount, 2);
  });

  test('a reload shows loading, then the fresh answer', () async {
    final gate = Completer<void>();
    final repository = FakeTransitRepository();
    final cubit = HomeUpcomingTransitsCubit(repository);
    addTearDown(cubit.close);
    await cubit.load();

    repository
      ..upcoming = [UpcomingTransitFixtures.transits.last]
      ..pendingUpcoming = gate.future;
    final reloaded = cubit.load();
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state, const HomeUpcomingTransitsState.loading());

    gate.complete();
    await reloaded;
    expect(
      cubit.state,
      HomeUpcomingTransitsState.success([
        UpcomingTransitFixtures.transits.last,
      ]),
    );
  });

  test('a superseded answer never overwrites a newer load', () async {
    final first = Completer<void>();
    final repository = FakeTransitRepository()..pendingUpcoming = first.future;
    final cubit = HomeUpcomingTransitsCubit(repository);
    addTearDown(cubit.close);

    final stale = cubit.load();
    await Future<void>.delayed(Duration.zero);
    repository
      ..pendingUpcoming = null
      ..upcoming = const [];
    await cubit.load();
    expect(cubit.state, const HomeUpcomingTransitsState.empty());

    // The first request lands late, still holding the old transits.
    repository.upcoming = UpcomingTransitFixtures.transits;
    first.complete();
    await stale;

    expect(cubit.state, const HomeUpcomingTransitsState.empty());
  });

  test('an answer arriving after close is dropped', () async {
    final gate = Completer<void>();
    final cubit = HomeUpcomingTransitsCubit(
      FakeTransitRepository()..pendingUpcoming = gate.future,
    );

    final load = cubit.load();
    await Future<void>.delayed(Duration.zero);
    await cubit.close();
    gate.complete();

    await expectLater(load, completes);
  });
}
