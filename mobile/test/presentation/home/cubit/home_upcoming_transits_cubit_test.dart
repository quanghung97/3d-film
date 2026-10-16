import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/domain/transit/entities/upcoming_transit_timing.dart';
import 'package:lifelight/domain/transit/entities/transit_why.dart';
import 'package:lifelight/presentation/nav_home/cubit/home_upcoming_transits_cubit.dart';

import '../../../support/fake_transit_repository.dart';
import '../../../support/fake_upcoming_transit_cache.dart';
import '../../../support/upcoming_transit_fixtures.dart';

const _owner = 'user-1';

void main() {
  final transits = UpcomingTransitFixtures.transits;
  final cachedTransits = transits.sublist(0, 3);

  late FakeTransitRepository repository;
  late FakeUpcomingTransitCache cache;

  setUp(() {
    repository = FakeTransitRepository();
    cache = FakeUpcomingTransitCache();
  });

  /// Every state [cubit] emits from here on.
  List<HomeUpcomingTransitsState> record(HomeUpcomingTransitsCubit cubit) {
    final states = <HomeUpcomingTransitsState>[];
    final subscription = cubit.stream.listen(states.add);
    addTearDown(subscription.cancel);
    return states;
  }

  HomeUpcomingTransitsCubit build() {
    final cubit = HomeUpcomingTransitsCubit(repository, cache);
    addTearDown(cubit.close);
    return cubit;
  }

  Future<void> load(
    HomeUpcomingTransitsCubit cubit, {
    AstrologyMode mode = AstrologyMode.western,
  }) async {
    await cubit.load(ownerUserId: _owner, mode: mode, languageCode: 'en');
    // The state stream delivers asynchronously.
    await Future<void>.delayed(Duration.zero);
  }

  void cacheFor(AstrologyMode mode, List<TransitEvent> stored) =>
      cache.entries[(_owner, mode, 'en')] = stored;

  test('shows nothing until it knows whether a list is cached', () {
    expect(build().state, const HomeUpcomingTransitsState.initial());
  });

  group('with nothing cached', () {
    test('loads, shows and stores the transits', () async {
      final cubit = build();
      final states = record(cubit);

      await load(cubit);

      expect(states, [
        const HomeUpcomingTransitsState.loading(),
        HomeUpcomingTransitsState.success(transits),
      ]);
      expect(cache.entries[(_owner, AstrologyMode.western, 'en')], transits);
    });

    test('shows and stores a quiet window', () async {
      repository.upcoming = const [];
      final cubit = build();

      await load(cubit);

      expect(cubit.state, const HomeUpcomingTransitsState.empty());
      expect(cache.entries[(_owner, AstrologyMode.western, 'en')], isEmpty);
    });

    test('reports a failed read, and a retry recovers', () async {
      repository.upcomingFailure = const AppFailure(AppFailureReason.network);
      final cubit = build();
      await load(cubit);
      expect(cubit.state, const HomeUpcomingTransitsState.failure());
      expect(cache.writeCount, 0);

      final states = record(cubit);
      repository.upcomingFailure = null;
      await cubit.refresh();
      await Future<void>.delayed(Duration.zero);

      expect(states, [
        const HomeUpcomingTransitsState.loading(),
        HomeUpcomingTransitsState.success(transits),
      ]);
    });
  });

  group('with a cached list', () {
    test('publishes and caches a timing-only refresh', () async {
      final original = transits.first;
      final updated = original.copyWith(timing: UpcomingTransitTiming.ongoing);
      cacheFor(AstrologyMode.western, [original]);
      repository.upcoming = [updated];
      final cubit = build();
      final states = record(cubit);
      await load(cubit);
      expect(states, [
        HomeUpcomingTransitsState.success([original]),
        HomeUpcomingTransitsState.success([updated]),
      ]);
      expect(cache.entries[(_owner, AstrologyMode.western, 'en')], [updated]);
      expect(cache.writeCount, 1);
    });

    test('publishes chart connections added to the same cached card', () async {
      final original = transits.first;
      final updated = original.copyWith(
        why: const TransitWhy(mode: AstrologyMode.western),
      );
      cacheFor(AstrologyMode.western, [original]);
      repository.upcoming = [updated];
      final cubit = build();
      final states = record(cubit);

      await load(cubit);

      expect(states, [
        HomeUpcomingTransitsState.success([original]),
        HomeUpcomingTransitsState.success([updated]),
      ]);
      expect(
        cache.entries[(_owner, AstrologyMode.western, 'en')]!.single.why,
        updated.why,
      );
    });

    test('shows it at once, then the refreshed list', () async {
      cacheFor(AstrologyMode.western, cachedTransits);
      final gate = Completer<void>();
      repository.pendingUpcoming = gate.future;
      final cubit = build();
      final states = record(cubit);

      final loading = cubit.load(
        ownerUserId: _owner,
        mode: AstrologyMode.western,
        languageCode: 'en',
      );
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state, HomeUpcomingTransitsState.success(cachedTransits));

      gate.complete();
      await loading;
      await Future<void>.delayed(Duration.zero);

      expect(states, [
        HomeUpcomingTransitsState.success(cachedTransits),
        HomeUpcomingTransitsState.success(transits),
      ], reason: 'no loading state while the cached list is up');
      expect(cache.entries[(_owner, AstrologyMode.western, 'en')], transits);
    });

    test('renews freshness even when refreshed cards are the same', () async {
      cacheFor(AstrologyMode.western, transits);
      final cubit = build();
      final states = record(cubit);

      await load(cubit);

      expect(states, [HomeUpcomingTransitsState.success(transits)]);
      expect(cache.writeCount, 1);
      expect(cache.fetchedAt[(_owner, AstrologyMode.western, 'en')], isNotNull);
    });

    test('keeps showing it when the refresh fails, without an error', () async {
      cacheFor(AstrologyMode.western, cachedTransits);
      repository.upcomingFailure = const AppFailure(AppFailureReason.network);
      final cubit = build();
      final states = record(cubit);

      await load(cubit);

      expect(states, [HomeUpcomingTransitsState.success(cachedTransits)]);
      expect(
        cache.entries[(_owner, AstrologyMode.western, 'en')],
        cachedTransits,
      );
    });

    test('shows a cached quiet window as empty at once', () async {
      cacheFor(AstrologyMode.western, const []);
      repository.upcoming = const [];
      final cubit = build();
      final states = record(cubit);

      await load(cubit);

      expect(states, [const HomeUpcomingTransitsState.empty()]);
    });
  });

  group('on an app-language change', () {
    test(
      'clears English immediately and loads only Vietnamese cached content',
      () async {
        cache.entries[(_owner, AstrologyMode.western, 'en')] = transits;
        final vietnamese = [
          transits.last.copyWith(title: 'Vận trình tiếng Việt'),
        ];
        cache.entries[(_owner, AstrologyMode.western, 'vi')] = vietnamese;
        final cubit = build();
        await load(cubit);
        final gate = Completer<void>();
        repository
          ..pendingUpcoming = gate.future
          ..upcoming = vietnamese;
        final loading = cubit.load(
          ownerUserId: _owner,
          mode: AstrologyMode.western,
          languageCode: 'vi',
        );
        expect(cubit.state, const HomeUpcomingTransitsState.loading());
        await Future<void>.delayed(Duration.zero);
        expect(cubit.state, HomeUpcomingTransitsState.success(vietnamese));
        gate.complete();
        await loading;
      },
    );

    test(
      'a Vietnamese failure never keeps the English cache on screen',
      () async {
        cacheFor(AstrologyMode.western, transits);
        final cubit = build();
        await load(cubit);
        repository.upcomingFailure = const AppFailure(AppFailureReason.network);
        await cubit.load(
          ownerUserId: _owner,
          mode: AstrologyMode.western,
          languageCode: 'vi',
        );
        expect(cubit.state, const HomeUpcomingTransitsState.failure());
        expect(cache.entries[(_owner, AstrologyMode.western, 'vi')], isNull);
      },
    );

    test(
      'a late English response cannot replace or cache over Vietnamese',
      () async {
        final gate = Completer<void>();
        repository.pendingUpcoming = gate.future;
        final cubit = build();
        final englishLoad = cubit.load(
          ownerUserId: _owner,
          mode: AstrologyMode.western,
          languageCode: 'en',
        );
        await Future<void>.delayed(Duration.zero);
        final vietnamese = [
          transits.last.copyWith(title: 'Vận trình tiếng Việt'),
        ];
        repository
          ..pendingUpcoming = null
          ..upcoming = vietnamese;
        await cubit.load(
          ownerUserId: _owner,
          mode: AstrologyMode.western,
          languageCode: 'vi',
        );
        repository.upcoming = transits;
        gate.complete();
        await englishLoad;
        expect(cubit.state, HomeUpcomingTransitsState.success(vietnamese));
        expect(cache.entries[(_owner, AstrologyMode.western, 'en')], isNull);
        expect(
          cache.entries[(_owner, AstrologyMode.western, 'vi')],
          vietnamese,
        );
      },
    );
  });

  group('on an astrology-mode change', () {
    test('switches straight to the list cached for the new mode', () async {
      final vedic = [transits.last];
      cacheFor(AstrologyMode.vedic, vedic);
      repository.upcoming = transits;
      final cubit = build();
      await load(cubit);

      final states = record(cubit);
      final gate = Completer<void>();
      repository
        ..upcoming = vedic
        ..pendingUpcoming = gate.future;
      final loading = cubit.load(
        ownerUserId: _owner,
        mode: AstrologyMode.vedic,
        languageCode: 'en',
      );
      await Future<void>.delayed(Duration.zero);
      gate.complete();
      await loading;
      await Future<void>.delayed(Duration.zero);

      expect(states, [
        const HomeUpcomingTransitsState.loading(),
        HomeUpcomingTransitsState.success(vedic),
      ]);
    });

    test('loads afresh when the new mode has nothing cached', () async {
      final cubit = build();
      await load(cubit);

      final states = record(cubit);
      repository.upcoming = [transits.last];
      await load(cubit, mode: AstrologyMode.vedic);

      expect(states, [
        const HomeUpcomingTransitsState.loading(),
        HomeUpcomingTransitsState.success([transits.last]),
      ]);
      expect(cache.entries[(_owner, AstrologyMode.vedic, 'en')], [
        transits.last,
      ]);
      expect(
        cache.entries[(_owner, AstrologyMode.western, 'en')],
        transits,
        reason: 'the other mode keeps its own list',
      );
    });
  });

  test('a superseded answer never overwrites a newer load', () async {
    final first = Completer<void>();
    repository.pendingUpcoming = first.future;
    final cubit = build();

    final stale = cubit.load(
      ownerUserId: _owner,
      mode: AstrologyMode.western,
      languageCode: 'en',
    );
    await Future<void>.delayed(Duration.zero);
    repository
      ..pendingUpcoming = null
      ..upcoming = const [];
    await load(cubit, mode: AstrologyMode.vedic);
    expect(cubit.state, const HomeUpcomingTransitsState.empty());

    // The first request lands late, still holding the old transits.
    repository.upcoming = transits;
    first.complete();
    await stale;

    expect(cubit.state, const HomeUpcomingTransitsState.empty());
    expect(
      cache.entries[(_owner, AstrologyMode.western, 'en')],
      isNull,
      reason: 'a superseded answer is not stored either',
    );
  });

  test(
    'a response from the logged-out Home cannot recreate its cache',
    () async {
      final gate = Completer<void>();
      repository.pendingUpcoming = gate.future;
      var current = true;
      final cubit = build()..isSessionCurrent = () => current;
      final loading = cubit.load(
        ownerUserId: _owner,
        mode: AstrologyMode.western,
        languageCode: 'en',
      );
      await Future<void>.delayed(Duration.zero);
      current = false;
      await cache.clearOwner(ownerUserId: _owner);
      gate.complete();
      await loading;
      expect(cache.entries, isEmpty);
    },
  );

  test('an answer arriving after close is dropped', () async {
    final gate = Completer<void>();
    repository.pendingUpcoming = gate.future;
    final cubit = HomeUpcomingTransitsCubit(repository, cache);

    final loading = cubit.load(
      ownerUserId: _owner,
      mode: AstrologyMode.western,
      languageCode: 'en',
    );
    await Future<void>.delayed(Duration.zero);
    await cubit.close();
    gate.complete();

    await expectLater(loading, completes);
  });
}
