import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/domain/transit/entities/transit_narrative_window.dart';
import 'package:lifelight/domain/transit/entities/upcoming_transit_timing.dart';
import 'package:lifelight/presentation/nav_home/cubit/home_upcoming_transits_cubit.dart';

import '../../../support/fake_transit_repository.dart';
import '../../../support/fake_upcoming_transit_cache.dart';
import '../../../support/upcoming_transit_fixtures.dart';

const _key = ('user-1', AstrologyMode.western, 'en');

void main() {
  late DateTime now;
  late FakeTransitRepository repository;
  late FakeUpcomingTransitCache cache;
  late HomeUpcomingTransitsCubit cubit;

  void build() {
    now = DateTime.utc(2026, 10, 16, 12);
    repository = FakeTransitRepository(upcoming: []);
    cache = FakeUpcomingTransitCache();
    cubit = HomeUpcomingTransitsCubit.withClock(
      repository,
      cache,
      () => now,
      refreshJitter: () => Duration.zero,
    );
  }

  tearDown(() async {
    if (!cubit.isClosed) await cubit.close();
  });

  Future<void> load({
    String context = '',
    String language = 'en',
    bool forceRefresh = false,
  }) => cubit.load(
    ownerUserId: _key.$1,
    mode: _key.$2,
    languageCode: language,
    contextKey: context,
    forceRefresh: forceRefresh,
  );

  void cacheFor(List<TransitEvent> transits, {String language = 'en'}) {
    final key = (_key.$1, _key.$2, language);
    cache.entries[key] = transits;
    cache.fetchedAt[key] = now;
    cache.contextKeys[key] = 'chart-a';
  }

  Future<void> recreate() async {
    await cubit.close();
    cubit = HomeUpcomingTransitsCubit.withClock(
      repository,
      cache,
      () => now,
      refreshJitter: () => Duration.zero,
    );
  }

  TransitEvent interval({required DateTime start, required DateTime end}) =>
      UpcomingTransitFixtures.transits.first.copyWith(
        narrativeWindow: TransitNarrativeWindow(
          startAtUtc: start,
          endAtUtc: end,
        ),
      );

  Future<void> advance(WidgetTester tester, Duration duration) async {
    now = now.add(duration);
    await tester.pump(duration);
  }

  test('repeated load reuses a successful same-context snapshot', () async {
    build();
    await load();
    await load();
    expect(repository.upcomingCallCount, 1);
  });

  test(
    'automatic load respects backoff; explicit retry may bypass it',
    () async {
      build();
      repository.upcomingFailure = const AppFailure(AppFailureReason.network);
      await load();
      await load();
      expect(repository.upcomingCallCount, 1);
      repository.upcomingFailure = null;
      await cubit.refresh();
      expect(repository.upcomingCallCount, 2);
      expect(cubit.state, const HomeUpcomingTransitsState.empty());
    },
  );

  test(
    'concurrent same-context triggers share one in-flight request',
    () async {
      build();
      final gate = Completer<void>();
      repository.pendingUpcoming = gate.future;
      final first = load();
      final second = load();
      await Future<void>.delayed(Duration.zero);
      expect(repository.upcomingCallCount, 1);
      gate.complete();
      await Future.wait([first, second]);
      expect(cache.writeCount, 1);
    },
  );

  test('fresh persisted snapshot is reused after cubit recreation', () async {
    build();
    await load(context: 'chart-a');
    await cubit.close();
    cubit = HomeUpcomingTransitsCubit.withClock(repository, cache, () => now);
    await load(context: 'chart-a');
    expect(repository.upcomingCallCount, 1);
  });

  test('ordinary cold start reuses fresh matching-language cards', () async {
    build();
    final cached = [UpcomingTransitFixtures.transits.last];
    cacheFor(cached);
    await load(context: 'chart-a');
    expect(cubit.state, HomeUpcomingTransitsState.success(cached));
    expect(repository.upcomingCallCount, 0);
    expect(cache.writeCount, 0);
  });

  test(
    'forced recreation retains fresh cached cards during its request',
    () async {
      build();
      final cached = [UpcomingTransitFixtures.transits.last];
      final updated = [cached.single.copyWith(title: 'Fresh English reading')];
      cacheFor(cached);
      await load(context: 'chart-a');
      await recreate();
      final gate = Completer<void>();
      repository
        ..pendingUpcoming = gate.future
        ..upcoming = updated;
      final loading = load(context: 'chart-a', forceRefresh: true);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state, HomeUpcomingTransitsState.success(cached));
      expect(repository.upcomingLanguages, ['en']);
      expect(cache.writeCount, 0);
      gate.complete();
      await loading;
      expect(cubit.state, HomeUpcomingTransitsState.success(updated));
      expect(cache.entries[_key], updated);
      expect(cache.fetchedAt[_key], now);
      expect(cache.contextKeys[_key], 'chart-a');
    },
  );

  test(
    'EN to VI to EN forced recreations refresh only the selected cache',
    () async {
      build();
      final english = [
        UpcomingTransitFixtures.transits.last.copyWith(title: 'Cached English'),
      ];
      final vietnamese = [
        english.single.copyWith(title: 'Nội dung tiếng Việt đã lưu'),
      ];
      cacheFor(english);
      cacheFor(vietnamese, language: 'vi');
      const viKey = ('user-1', AstrologyMode.western, 'vi');
      final requestedLanguages = <String>[];
      for (final language in ['en', 'vi', 'en']) {
        await recreate();
        final key = (_key.$1, _key.$2, language);
        final otherKey = language == 'en' ? viKey : _key;
        final cached = cache.entries[key]!;
        final otherCached = cache.entries[otherKey]!;
        final updated = [
          cached.single.copyWith(description: 'Fresh $language reading'),
        ];
        final gate = Completer<void>();
        repository
          ..pendingUpcoming = gate.future
          ..upcoming = updated;
        final loading = load(
          context: 'chart-a',
          language: language,
          forceRefresh: true,
        );
        await Future<void>.delayed(Duration.zero);
        expect(cubit.state, HomeUpcomingTransitsState.success(cached));
        requestedLanguages.add(language);
        expect(repository.upcomingLanguages, requestedLanguages);
        gate.complete();
        await loading;
        expect(cubit.state, HomeUpcomingTransitsState.success(updated));
        expect(cache.entries[key], updated);
        expect(cache.entries[otherKey], otherCached);
        expect(cache.fetchedAt[otherKey], now);
        expect(cache.contextKeys[otherKey], 'chart-a');
      }
      expect(repository.upcomingLanguages, ['en', 'vi', 'en']);
      expect(cache.writeCount, 3);
      expect(cache.clearedOwners, isEmpty);
    },
  );

  test('forced failure retains only matching-language fallback', () async {
    build();
    final english = [UpcomingTransitFixtures.transits.last];
    final vietnamese = [english.single.copyWith(title: 'Vận trình tiếng Việt')];
    cacheFor(english);
    cacheFor(vietnamese, language: 'vi');
    await load(context: 'chart-a');
    await recreate();
    repository.upcomingFailure = const AppFailure(AppFailureReason.network);
    await load(context: 'chart-a', language: 'vi', forceRefresh: true);
    expect(repository.upcomingLanguages, ['vi']);
    expect(cubit.state, HomeUpcomingTransitsState.success(vietnamese));
    expect(cache.entries[_key], english);
    expect(cache.entries[(_key.$1, _key.$2, 'vi')], vietnamese);
    expect(cache.writeCount, 0);
  });

  test(
    'parallel forced loads coalesce but a completed load can refresh',
    () async {
      build();
      cacheFor([UpcomingTransitFixtures.transits.last]);
      final gate = Completer<void>();
      repository.pendingUpcoming = gate.future;
      final first = load(context: 'chart-a', forceRefresh: true);
      final second = load(context: 'chart-a', forceRefresh: true);
      expect(identical(first, second), isTrue);
      await Future<void>.delayed(Duration.zero);
      final third = load(context: 'chart-a', forceRefresh: true);
      expect(identical(first, third), isTrue);
      expect(repository.upcomingCallCount, 1);
      gate.complete();
      await Future.wait([first, second, third]);
      expect(cache.writeCount, 1);
      repository.pendingUpcoming = null;
      await load(context: 'chart-a', forceRefresh: true);
      expect(repository.upcomingCallCount, 2);
      expect(cache.writeCount, 2);
    },
  );

  testWidgets(
    'background forced recreation revalidates fresh cache once on resume',
    (tester) async {
      build();
      final cached = [UpcomingTransitFixtures.transits.last];
      cacheFor(cached);
      await recreate();
      cubit.setForeground(false);
      await load(context: 'chart-a', forceRefresh: true);
      expect(cubit.state, HomeUpcomingTransitsState.success(cached));
      expect(repository.upcomingCallCount, 0);
      await advance(tester, const Duration(hours: 1));
      await load(context: 'chart-a');
      final gate = Completer<void>();
      repository.pendingUpcoming = gate.future;
      cubit.setForeground(true);
      cubit.setForeground(true);
      await tester.pump(Duration.zero);
      expect(repository.upcomingLanguages, ['en']);
      final loading = load(context: 'chart-a', forceRefresh: true);
      expect(repository.upcomingCallCount, 1);
      repository.pendingUpcoming = null;
      gate.complete();
      await tester.pump(Duration.zero);
      await loading;
      cubit.setForeground(false);
      cubit.setForeground(true);
      await tester.pump(Duration.zero);
      expect(repository.upcomingCallCount, 1);
      unawaited(cubit.close());
      await tester.pump(Duration.zero);
    },
  );

  testWidgets('forced same-context background load waits for resume', (
    tester,
  ) async {
    build();
    cacheFor([UpcomingTransitFixtures.transits.last]);
    await load(context: 'chart-a');
    cubit.setForeground(false);
    await load(context: 'chart-a', forceRefresh: true);
    await advance(tester, const Duration(hours: 1));
    expect(repository.upcomingCallCount, 0);
    cubit.setForeground(true);
    await tester.pump(Duration.zero);
    expect(repository.upcomingCallCount, 1);
    unawaited(cubit.close());
    await tester.pump(Duration.zero);
  });

  testWidgets('forced failure keeps the existing automatic retry budget', (
    tester,
  ) async {
    build();
    final cached = [UpcomingTransitFixtures.transits.last];
    cacheFor(cached);
    repository.upcomingFailure = const AppFailure(AppFailureReason.network);
    await load(context: 'chart-a', forceRefresh: true);
    expect(repository.upcomingCallCount, 1);
    expect(cubit.state, HomeUpcomingTransitsState.success(cached));
    await advance(tester, const Duration(seconds: 29));
    expect(repository.upcomingCallCount, 1);
    await advance(tester, const Duration(seconds: 1));
    expect(repository.upcomingCallCount, 2);
    await advance(tester, const Duration(hours: 1));
    expect(repository.upcomingCallCount, 2);
    repository.upcomingFailure = null;
    await load(context: 'chart-a', forceRefresh: true);
    expect(repository.upcomingCallCount, 3);
    expect(cubit.state, const HomeUpcomingTransitsState.empty());
    unawaited(cubit.close());
    await tester.pump(Duration.zero);
  });

  test('mismatched chart cache is never shown as stale fallback', () async {
    build();
    cache.entries[_key] = UpcomingTransitFixtures.transits;
    cache.fetchedAt[_key] = now;
    cache.contextKeys[_key] = 'chart-a';
    repository.upcomingFailure = const AppFailure(AppFailureReason.network);
    await load(context: 'chart-b');
    expect(cubit.state, const HomeUpcomingTransitsState.failure());
    expect(cache.writeCount, 0);
  });

  testWidgets('quiet windows expire at 24 hours, not at midnight', (
    tester,
  ) async {
    build();
    await load();
    await advance(tester, const Duration(hours: 23, minutes: 59));
    expect(repository.upcomingCallCount, 1);
    await advance(tester, const Duration(minutes: 1));
    expect(repository.upcomingCallCount, 2);
    unawaited(cubit.close());
    await tester.pump(Duration.zero);
  });

  testWidgets(
    'earliest boundary across all cards refreshes the full response',
    (tester) async {
      build();
      final start = now.add(const Duration(minutes: 5));
      repository.upcoming = [
        interval(
          start: now.add(const Duration(hours: 1)),
          end: now.add(const Duration(hours: 2)),
        ),
        interval(start: start, end: now.add(const Duration(minutes: 10))),
      ];
      await load();
      final updated = repository.upcoming.last.copyWith(
        timing: UpcomingTransitTiming.ongoing,
        description: 'Exact text from Core',
      );
      repository.upcoming = [updated];
      await advance(tester, const Duration(minutes: 4));
      expect(repository.upcomingCallCount, 1);
      await advance(tester, const Duration(minutes: 1));
      expect(repository.upcomingCallCount, 2);
      expect(cubit.state, HomeUpcomingTransitsState.success([updated]));
      await advance(tester, const Duration(minutes: 5));
      expect(repository.upcomingCallCount, 3);
      unawaited(cubit.close());
      await tester.pump(Duration.zero);
    },
  );

  testWidgets('a restored snapshot that crossed a boundary is already due', (
    tester,
  ) async {
    build();
    cache.entries[_key] = [
      interval(
        start: now.subtract(const Duration(minutes: 1)),
        end: now.add(const Duration(hours: 1)),
      ),
    ];
    cache.fetchedAt[_key] = now.subtract(const Duration(hours: 1));
    await load();
    expect(repository.upcomingCallCount, 1);
    unawaited(cubit.close());
    await tester.pump(Duration.zero);
  });

  testWidgets('point events refresh after equality without a request loop', (
    tester,
  ) async {
    build();
    repository.upcoming = [
      UpcomingTransitFixtures.transits.last.copyWith(
        occursAt: now.add(const Duration(minutes: 1)),
        narrativeWindow: null,
      ),
    ];
    await load();
    await advance(tester, const Duration(minutes: 1));
    expect(repository.upcomingCallCount, 1);
    await advance(tester, const Duration(seconds: 1));
    expect(repository.upcomingCallCount, 2);
    await advance(tester, const Duration(seconds: 30));
    expect(repository.upcomingCallCount, 2);
    unawaited(cubit.close());
    await tester.pump(Duration.zero);
  });

  testWidgets('background has no polling; expired resume coalesces triggers', (
    tester,
  ) async {
    build();
    repository.upcoming = [
      interval(
        start: now.add(const Duration(minutes: 1)),
        end: now.add(const Duration(minutes: 2)),
      ),
    ];
    await load();
    cubit.setForeground(false);
    await advance(tester, const Duration(hours: 2));
    expect(repository.upcomingCallCount, 1);
    cubit.setForeground(true);
    cubit.setForeground(true);
    await tester.pump(Duration.zero);
    expect(repository.upcomingCallCount, 2);
    cubit.setForeground(false);
    cubit.setForeground(true);
    await tester.pump(Duration.zero);
    expect(repository.upcomingCallCount, 2);
    unawaited(cubit.close());
    await tester.pump(Duration.zero);
  });

  testWidgets('initial background load waits until foreground', (tester) async {
    build();
    cubit.setForeground(false);
    await load();
    expect(repository.upcomingCallCount, 0);
    cubit.setForeground(true);
    await tester.pump(Duration.zero);
    expect(repository.upcomingCallCount, 1);
    unawaited(cubit.close());
    await tester.pump(Duration.zero);
  });

  testWidgets(
    'failed refresh retains cards and stops after one automatic retry',
    (tester) async {
      build();
      repository.upcoming = [
        interval(
          start: now.add(const Duration(minutes: 1)),
          end: now.add(const Duration(minutes: 2)),
        ),
      ];
      await load();
      final visible = cubit.state;
      repository.upcomingFailure = const AppFailure(AppFailureReason.network);
      await advance(tester, const Duration(minutes: 1));
      expect(cubit.state, visible);
      expect(repository.upcomingCallCount, 2);
      await advance(tester, const Duration(seconds: 29));
      expect(repository.upcomingCallCount, 2);
      await advance(tester, const Duration(seconds: 1));
      expect(repository.upcomingCallCount, 3);
      await advance(tester, const Duration(days: 2));
      await load();
      cubit.setForeground(false);
      cubit.setForeground(true);
      await tester.pump(Duration.zero);
      expect(repository.upcomingCallCount, 3);
      expect(cubit.state, visible);
      expect(cache.writeCount, 1);
      unawaited(cubit.close());
      await tester.pump(Duration.zero);
    },
  );

  testWidgets(
    'initial failure also stops after one retry without cached cards',
    (tester) async {
      build();
      repository.upcomingFailure = const AppFailure(AppFailureReason.network);
      await load();
      await advance(tester, const Duration(seconds: 30));
      expect(repository.upcomingCallCount, 2);
      await advance(tester, const Duration(days: 2));
      await load();
      cubit.setForeground(false);
      cubit.setForeground(true);
      await tester.pump(Duration.zero);
      expect(repository.upcomingCallCount, 2);
      expect(cubit.state, const HomeUpcomingTransitsState.failure());
      expect(cache.writeCount, 0);
      unawaited(cubit.close());
      await tester.pump(Duration.zero);
    },
  );

  testWidgets(
    'explicit retry and changed context each allow only one new retry',
    (tester) async {
      build();
      repository.upcomingFailure = const AppFailure(AppFailureReason.network);
      await load();
      await advance(tester, const Duration(seconds: 30));
      expect(repository.upcomingCallCount, 2);
      await cubit.refresh();
      expect(repository.upcomingCallCount, 3);
      await advance(tester, const Duration(seconds: 30));
      expect(repository.upcomingCallCount, 4);
      await advance(tester, const Duration(hours: 1));
      expect(repository.upcomingCallCount, 4);
      await load(context: 'changed-chart');
      expect(repository.upcomingCallCount, 5);
      await advance(tester, const Duration(seconds: 30));
      expect(repository.upcomingCallCount, 6);
      await advance(tester, const Duration(hours: 1));
      expect(repository.upcomingCallCount, 6);
      unawaited(cubit.close());
      await tester.pump(Duration.zero);
    },
  );

  testWidgets('successful retry resets the budget for the next due refresh', (
    tester,
  ) async {
    build();
    repository.upcomingFailure = const AppFailure(AppFailureReason.network);
    await load();
    repository.upcomingFailure = null;
    await advance(tester, const Duration(seconds: 30));
    expect(repository.upcomingCallCount, 2);
    expect(cache.writeCount, 1);
    repository.upcomingFailure = const AppFailure(AppFailureReason.network);
    await advance(tester, const Duration(hours: 24));
    expect(repository.upcomingCallCount, 3);
    await advance(tester, const Duration(seconds: 30));
    expect(repository.upcomingCallCount, 4);
    await advance(tester, const Duration(hours: 1));
    expect(repository.upcomingCallCount, 4);
    unawaited(cubit.close());
    await tester.pump(Duration.zero);
  });

  testWidgets('fresh resume does not call Core; closed cubit has no timer', (
    tester,
  ) async {
    build();
    await load();
    cubit.setForeground(false);
    await advance(tester, const Duration(hours: 1));
    cubit.setForeground(true);
    await tester.pump(Duration.zero);
    expect(repository.upcomingCallCount, 1);
    unawaited(cubit.close());
    await tester.pump(Duration.zero);
    await advance(tester, const Duration(days: 2));
    expect(repository.upcomingCallCount, 1);
  });

  testWidgets('session-ended timers cannot fetch or revive cached cards', (
    tester,
  ) async {
    build();
    var current = true;
    cubit.isSessionCurrent = () => current;
    await load();
    current = false;
    await cache.clearOwner(ownerUserId: _key.$1);
    await advance(tester, const Duration(days: 2));
    expect(repository.upcomingCallCount, 1);
    expect(cache.entries, isEmpty);
    unawaited(cubit.close());
    await tester.pump(Duration.zero);
  });

  testWidgets('a deadline crossed during network flight is refreshed again', (
    tester,
  ) async {
    build();
    final gate = Completer<void>();
    repository.pendingUpcoming = gate.future;
    repository.upcoming = [
      interval(
        start: now.add(const Duration(minutes: 1)),
        end: now.add(const Duration(hours: 1)),
      ),
    ];
    final loading = load();
    await tester.pump(Duration.zero);
    await advance(tester, const Duration(minutes: 2));
    repository.pendingUpcoming = null;
    gate.complete();
    await tester.pump(Duration.zero);
    await loading;
    await tester.pump(Duration.zero);
    expect(repository.upcomingCallCount, 2);
    unawaited(cubit.close());
    await tester.pump(Duration.zero);
  });
}
