import 'dart:async';

import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/logging/app_talker.dart';
import 'package:lifelight/domain/transit/entities/transit_aspect.dart';
import 'package:lifelight/domain/transit/i_transit_repository.dart';
import 'package:lifelight/presentation/nav_home/bloc/home_transit_bloc/home_transit_bloc.dart';

import '../../../support/fake_transit_repository.dart';

void main() {
  group('HomeTransitBloc', () {
    test('passes the chosen mode to the feed, including a refresh', () async {
      final repository = FakeTransitRepository();
      final bloc = HomeTransitBloc(repository);

      await _dispatchAndWait(
        bloc,
        const HomeTransitEvent.started(AstrologyMode.vedic),
      );
      expect(repository.lastRequestedMode, AstrologyMode.vedic);

      await _dispatchAndWait(
        bloc,
        const HomeTransitEvent.refreshed(AstrologyMode.western),
      );
      expect(repository.lastRequestedMode, AstrologyMode.western);
      await bloc.close();
    });
    test('starts with nothing loaded, so Home can show placeholders before '
        'the first request resolves', () async {
      final bloc = HomeTransitBloc(FakeTransitRepository());

      expect(bloc.state.status, AppBlocStatus.initial);
      expect(bloc.state.events, isEmpty);
      await bloc.close();
    });

    test('reports loading while the feed is in flight', () async {
      final gate = Completer<void>();
      final repository = FakeTransitRepository()..pendingLoad = gate.future;
      final bloc = HomeTransitBloc(repository);
      final loaded = _waitForSettledState(bloc);

      bloc.add(const HomeTransitEvent.started(AstrologyMode.western));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.status, AppBlocStatus.loading);

      gate.complete();
      await loaded;
      expect(bloc.state.status, AppBlocStatus.success);
      await bloc.close();
    });

    test('exposes the loaded events', () async {
      final bloc = HomeTransitBloc(FakeTransitRepository());

      await _dispatchAndWait(
        bloc,
        const HomeTransitEvent.started(AstrologyMode.western),
      );

      expect(bloc.state.status, AppBlocStatus.success);
      expect(bloc.state.events.map((event) => event.id), [
        'evt-moon',
        'evt-sun',
      ]);
      await bloc.close();
    });

    test('caps the feed at what the overview has room for, since the backend '
        'window spans a fortnight', () async {
      final repository = FakeTransitRepository(
        events: [
          ...FakeTransitRepository.defaultEvents,
          ...FakeTransitRepository.defaultEvents,
        ],
      );
      final bloc = HomeTransitBloc(repository);

      await _dispatchAndWait(
        bloc,
        const HomeTransitEvent.started(AstrologyMode.western),
      );

      expect(
        bloc.state.events,
        hasLength(ITransitRepository.homeOverviewLimit),
      );
      await bloc.close();
    });

    test('succeeds with no events on an empty feed, which is a valid state '
        'rather than a failure', () async {
      final repository = FakeTransitRepository(
        events: const [],
        aspects: const [],
      );
      final bloc = HomeTransitBloc(repository);

      await _dispatchAndWait(
        bloc,
        const HomeTransitEvent.started(AstrologyMode.western),
      );

      expect(bloc.state.status, AppBlocStatus.success);
      expect(bloc.state.events, isEmpty);
      expect(bloc.state.aspects, isEmpty);
      await bloc.close();
    });

    test('carries the aspect half of the same read, which arrives in one '
        'payload rather than a second request', () async {
      final repository = FakeTransitRepository();
      final bloc = HomeTransitBloc(repository);

      await _dispatchAndWait(
        bloc,
        const HomeTransitEvent.started(AstrologyMode.western),
      );

      expect(bloc.state.aspects.map((aspect) => aspect.pairKey), [
        'Moon:Mercury:7th House',
        'Mars:Venus:3rd House',
      ]);
      expect(
        repository.loadCallCount,
        1,
        reason: 'events and aspects share one round-trip',
      );
      await bloc.close();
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
      final bloc = HomeTransitBloc(repository);

      await _dispatchAndWait(
        bloc,
        const HomeTransitEvent.started(AstrologyMode.western),
      );

      expect(
        bloc.state.aspects,
        hasLength(ITransitRepository.homeOverviewLimit),
      );
      expect(
        bloc.state.events,
        hasLength(FakeTransitRepository.defaultEvents.length),
        reason: 'the event rows keep their own slots',
      );
      await bloc.close();
    });

    test('reports a failure without events for Home to show retry', () async {
      final repository = FakeTransitRepository()
        ..failure = const AppFailure(AppFailureReason.network);
      final bloc = HomeTransitBloc(repository);

      await _dispatchAndWait(
        bloc,
        const HomeTransitEvent.started(AstrologyMode.western),
      );

      expect(bloc.state.status, AppBlocStatus.failure);
      expect(bloc.state.events, isEmpty);
      await bloc.close();
    });

    test('does not log a request cancelled during session teardown', () async {
      appTalker.cleanHistory();
      final repository = FakeTransitRepository()
        ..failure = const AppFailure(AppFailureReason.cancelled);
      final bloc = HomeTransitBloc(repository);

      await _dispatchAndWait(
        bloc,
        const HomeTransitEvent.started(AstrologyMode.western),
      );

      expect(bloc.state.status, AppBlocStatus.failure);
      expect(appTalker.history, isEmpty);
      await bloc.close();
    });

    test('ignores a second start while one is in flight, so a rebuild cannot '
        'stack duplicate requests', () async {
      final gate = Completer<void>();
      final repository = FakeTransitRepository()..pendingLoad = gate.future;
      final bloc = HomeTransitBloc(repository);
      final loaded = _waitForSettledState(bloc);

      bloc
        ..add(const HomeTransitEvent.started(AstrologyMode.western))
        ..add(const HomeTransitEvent.started(AstrologyMode.western));
      gate.complete();
      await loaded;

      expect(repository.loadCallCount, 1);
      await bloc.close();
    });

    test(
      'refreshes an already loaded feed only when a refresh event is sent',
      () async {
        final repository = FakeTransitRepository();
        final bloc = HomeTransitBloc(repository);

        await _dispatchAndWait(
          bloc,
          const HomeTransitEvent.started(AstrologyMode.western),
        );
        expect(repository.loadCallCount, 1);

        await _dispatchAndWait(
          bloc,
          const HomeTransitEvent.refreshed(AstrologyMode.western),
        );

        expect(repository.loadCallCount, 2);
        await bloc.close();
      },
    );

    test(
      'keeps cached rows during refresh and replaces them after success',
      () async {
        final repository = FakeTransitRepository();
        final bloc = HomeTransitBloc(repository);

        await _dispatchAndWait(
          bloc,
          const HomeTransitEvent.started(AstrologyMode.western),
        );
        final cachedEventIds = bloc.state.events
            .map((event) => event.id)
            .toList();
        final gate = Completer<void>();
        repository
          ..events = [
            FakeTransitRepository.defaultEvents.first.copyWith(id: 'evt-new'),
          ]
          ..aspects = const []
          ..pendingLoad = gate.future;

        final refreshing = bloc.stream.firstWhere(
          (state) => state.status == AppBlocStatus.refreshing,
        );
        bloc.add(const HomeTransitEvent.refreshed(AstrologyMode.western));
        final refreshingState = await refreshing;

        expect(refreshingState.events.map((event) => event.id), cachedEventIds);
        expect(refreshingState.isLoading, isFalse);

        final completed = bloc.stream.firstWhere(
          (state) => state.status == AppBlocStatus.success,
        );
        gate.complete();
        final completedState = await completed;
        expect(completedState.events.map((event) => event.id), ['evt-new']);
        await bloc.close();
      },
    );
  });
}

Future<void> _dispatchAndWait(
  HomeTransitBloc bloc,
  HomeTransitEvent event,
) async {
  final settled = _waitForSettledState(bloc);
  bloc.add(event);
  await settled;
}

Future<HomeTransitState> _waitForSettledState(HomeTransitBloc bloc) =>
    bloc.stream.where((state) => !state.isBusy).first;
