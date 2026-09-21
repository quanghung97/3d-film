import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/transit/entities/transit_aspect.dart';
import 'package:lifelight/domain/transit/i_transit_repository.dart';
import 'package:lifelight/presentation/nav_home/bloc/home_transit_cubit/home_transit_cubit.dart';

import '../../../support/fake_transit_repository.dart';

void main() {
  group('HomeTransitCubit', () {
    test('starts with nothing loaded, so Home can show placeholders before '
        'the first request resolves', () {
      final cubit = HomeTransitCubit(FakeTransitRepository());

      expect(cubit.state.status, AppBlocStatus.initial);
      expect(cubit.state.events, isEmpty);
    });

    test('reports loading while the feed is in flight', () async {
      final gate = Completer<void>();
      final repository = FakeTransitRepository()..pendingLoad = gate.future;
      final cubit = HomeTransitCubit(repository);

      final load = cubit.load();
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.status, AppBlocStatus.loading);

      gate.complete();
      await load;
      expect(cubit.state.status, AppBlocStatus.success);
      await cubit.close();
    });

    test('exposes the loaded events', () async {
      final repository = FakeTransitRepository();
      final cubit = HomeTransitCubit(repository);

      await cubit.load();

      expect(cubit.state.status, AppBlocStatus.success);
      expect(cubit.state.events.map((event) => event.id), [
        'evt-moon',
        'evt-sun',
      ]);
      await cubit.close();
    });

    test('caps the feed at what the overview has room for, since the backend '
        'window spans a fortnight', () async {
      final repository = FakeTransitRepository(
        events: [
          ...FakeTransitRepository.defaultEvents,
          ...FakeTransitRepository.defaultEvents,
        ],
      );
      final cubit = HomeTransitCubit(repository);

      await cubit.load();

      expect(
        cubit.state.events,
        hasLength(ITransitRepository.homeOverviewLimit),
      );
      await cubit.close();
    });

    test('succeeds with no events on an empty feed, which is a valid state '
        'rather than a failure', () async {
      final repository = FakeTransitRepository(
        events: const [],
        aspects: const [],
      );
      final cubit = HomeTransitCubit(repository);

      await cubit.load();

      expect(cubit.state.status, AppBlocStatus.success);
      expect(cubit.state.events, isEmpty);
      expect(cubit.state.aspects, isEmpty);
      await cubit.close();
    });

    test('carries the aspect half of the same read, which arrives in one '
        'payload rather than a second request', () async {
      final repository = FakeTransitRepository();
      final cubit = HomeTransitCubit(repository);

      await cubit.load();

      expect(cubit.state.aspects.map((aspect) => aspect.pairKey), [
        'Moon:Mercury:7th House',
        'Mars:Venus:3rd House',
      ]);
      expect(
        repository.loadCallCount,
        1,
        reason: 'events and aspects share one round-trip',
      );
      await cubit.close();
    });

    test('caps aspects independently of events, so one busy kind cannot '
        'crowd the other off the section', () async {
      final repository = FakeTransitRepository(
        aspects: <TransitAspect>[
          for (var index = 0; index < 6; index++)
            FakeTransitRepository.defaultAspects.first.copyWith(
              pairKey: 'Pair:$index',
            ),
        ],
      );
      final cubit = HomeTransitCubit(repository);

      await cubit.load();

      expect(
        cubit.state.aspects,
        hasLength(ITransitRepository.homeOverviewLimit),
      );
      expect(
        cubit.state.events,
        hasLength(FakeTransitRepository.defaultEvents.length),
        reason: 'the event rows keep their own slots',
      );
      await cubit.close();
    });

    test('reports a failure without events, so Home hides the section rather '
        'than showing a half-built list', () async {
      final repository = FakeTransitRepository()
        ..failure = ApiException.customError(errorMessage: 'boom');
      final cubit = HomeTransitCubit(repository);

      await cubit.load();

      expect(cubit.state.status, AppBlocStatus.failure);
      expect(cubit.state.events, isEmpty);
      await cubit.close();
    });

    test('ignores a second load while one is in flight, so a rebuild cannot '
        'stack duplicate requests', () async {
      final gate = Completer<void>();
      final repository = FakeTransitRepository()..pendingLoad = gate.future;
      final cubit = HomeTransitCubit(repository);

      final first = cubit.load();
      final second = cubit.load();
      gate.complete();
      await Future.wait([first, second]);

      expect(repository.loadCallCount, 1);
      await cubit.close();
    });
  });
}
