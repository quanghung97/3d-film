import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import '../../../support/fake_lifemap_chart_repository.dart';
import '../../../support/chart_life_period_fixtures.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/astrology/entities/chart_life_period.dart';
import 'package:astara/core/bloc/app_bloc_status.dart';
import 'package:astara/core/logging/app_talker.dart';
import 'package:astara/domain/astrology/entities/partner_chart_result.dart';
import 'package:astara/domain/astrology/i_life_map_chart_repository.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';

void main() {
  group('cache-first life cycles', () {
    test(
      'stored chart mode bypasses preference-scoped cache and POST path',
      () async {
        final repository = FakeLifeMapChartRepository(chart: _cyclesChart())
          ..cachedChart = (chart: _cyclesChart());
        final bloc = LifeMapChartBloc.forStoredChart(repository);
        addTearDown(bloc.close);

        bloc.add(const LifeMapChartEvent.started());
        await _settle();

        expect(bloc.state.chart, same(repository.chart));
        expect(repository.readCachedChartCallCount, 0);
        expect(repository.loadStoredCallCount, 1);
        expect(repository.loadCallCount, 0);
      },
    );

    test(
      'stored chart retry shows loading until the request completes',
      () async {
        final pending = Completer<void>();
        final repository = FakeLifeMapChartRepository(chart: _cyclesChart())
          ..failure = const AppFailure(AppFailureReason.network);
        final bloc = LifeMapChartBloc.forStoredChart(repository);
        addTearDown(bloc.close);

        bloc.add(const LifeMapChartEvent.started());
        await _settle();
        expect(bloc.state.status, AppBlocStatus.failure);

        repository
          ..failure = null
          ..pendingLoad = pending.future;
        bloc.add(const LifeMapChartEvent.refreshed());
        await _settle();
        expect(bloc.state.status, AppBlocStatus.loading);
        expect(bloc.state.chart, isNull);

        pending.complete();
        await _settle();
        expect(bloc.state.status, AppBlocStatus.success);
        expect(bloc.state.chart, same(repository.chart));
      },
    );

    test(
      'coalesces refreshes behind a cancelled stored-chart request',
      () async {
        final pending = Completer<void>();
        final repository = _CancelledFirstStoredLoadRepository(
          pending: pending,
          chart: _cyclesChart(meaning: 'Current language'),
        );
        final bloc = LifeMapChartBloc.forStoredChart(repository);
        final states = <LifeMapChartState>[];
        final subscription = bloc.stream.listen(states.add);
        addTearDown(subscription.cancel);
        addTearDown(() async {
          if (!pending.isCompleted) pending.complete();
          await bloc.close();
        });

        bloc.add(const LifeMapChartEvent.started());
        await _settle();
        expect(repository.loadStoredChartCallCount, 1);

        bloc
          ..add(const LifeMapChartEvent.refreshed())
          ..add(const LifeMapChartEvent.refreshed());
        await _settle();
        expect(repository.loadStoredChartCallCount, 1);
        expect(bloc.state.status, AppBlocStatus.loading);
        expect(bloc.state.chart, isNull);

        pending.complete();
        await _settle();
        expect(repository.loadStoredChartCallCount, 2);
        expect(
          states.any((state) => state.status == AppBlocStatus.failure),
          isFalse,
        );
        expect(bloc.state.status, AppBlocStatus.success);
        expect(bloc.state.chart, same(repository.chart));
      },
    );

    test(
      'does not retry a queued refresh after the chart bloc closes',
      () async {
        final pending = Completer<void>();
        final repository = _CancelledFirstStoredLoadRepository(
          pending: pending,
          chart: _cyclesChart(),
        );
        final bloc = LifeMapChartBloc.forStoredChart(repository);
        addTearDown(() async {
          if (!pending.isCompleted) pending.complete();
          await bloc.close();
        });

        bloc.add(const LifeMapChartEvent.started());
        await _settle();
        bloc.add(const LifeMapChartEvent.refreshed());
        await _settle();
        expect(repository.loadStoredChartCallCount, 1);

        final closing = bloc.close();
        pending.complete();
        await closing;
        expect(repository.loadStoredChartCallCount, 1);
        expect(bloc.state.chart, isNull);
      },
    );

    test(
      'hydrates before the network and emits nothing for equal data',
      () async {
        final remote = Completer<void>();
        final cached = _cyclesChart();
        final repository = FakeLifeMapChartRepository(chart: _cyclesChart())
          ..cachedChart = (chart: cached)
          ..pendingLoad = remote.future;
        final bloc = LifeMapChartBloc(repository);
        final states = <LifeMapChartState>[];
        final subscription = bloc.stream.listen(states.add);
        addTearDown(subscription.cancel);
        addTearDown(bloc.close);

        bloc.add(const LifeMapChartEvent.started());
        await _settle();
        expect(bloc.state.status, AppBlocStatus.success);
        expect(bloc.state.chart, same(cached));
        final hydratedCount = states.length;
        remote.complete();
        await _settle();
        expect(states.length, hydratedCount);
        expect(bloc.state.chart, same(cached));
      },
    );

    test('a changed meaning replaces cached content exactly once', () async {
      final remote = Completer<void>();
      final cached = _cyclesChart();
      final repository =
          FakeLifeMapChartRepository(
              chart: _cyclesChart(meaning: 'Updated meaning'),
            )
            ..cachedChart = (chart: cached)
            ..pendingLoad = remote.future;
      final bloc = LifeMapChartBloc(repository);
      final states = <LifeMapChartState>[];
      final subscription = bloc.stream.listen(states.add);
      addTearDown(subscription.cancel);
      addTearDown(bloc.close);

      bloc.add(const LifeMapChartEvent.started());
      await _settle();
      expect(bloc.state.chart, same(cached));
      final hydratedCount = states.length;
      remote.complete();
      await _settle();
      expect(states.length, hydratedCount + 1);
      expect(
        bloc.state.chart!.lifePeriods.single.meaning?['en'],
        'Updated meaning',
      );
    });

    test(
      'cached success survives a failed background refresh silently',
      () async {
        final remote = Completer<void>();
        final cached = _cyclesChart();
        final repository = FakeLifeMapChartRepository()
          ..cachedChart = (chart: cached)
          ..pendingLoad = remote.future
          ..failure = const AppFailure(AppFailureReason.network);
        final bloc = LifeMapChartBloc(repository);
        final states = <LifeMapChartState>[];
        final subscription = bloc.stream.listen(states.add);
        addTearDown(subscription.cancel);
        addTearDown(bloc.close);

        bloc.add(const LifeMapChartEvent.started());
        await _settle();
        expect(bloc.state.chart, same(cached));
        final hydratedCount = states.length;
        remote.complete();
        await _settle();
        expect(states.length, hydratedCount);
        expect(bloc.state.status, AppBlocStatus.success);
      },
    );

    test(
      'hydrates tier three without loading or repeating equal content',
      () async {
        final remote = Completer<void>();
        final parent = sampleLifePeriods().first.children.first;
        final cached = sampleLifePeriods();
        final repository = FakeLifeMapChartRepository()
          ..cachedMinorPeriods = cached
          ..minorPeriods = sampleLifePeriods()
          ..pendingMinorLoad = remote.future;
        final bloc = LifeMapChartBloc(repository);
        final states = <LifeMapChartState>[];
        final subscription = bloc.stream.listen(states.add);
        addTearDown(subscription.cancel);
        addTearDown(bloc.close);
        final key = minorPeriodsKey(parent, AstrologyMode.vedic);

        bloc.add(
          LifeMapChartEvent.minorPeriodsRequested(
            parent: parent,
            mode: AstrologyMode.vedic,
          ),
        );
        await _settle();
        expect(bloc.state.minorPeriods[key], same(cached));
        expect(bloc.state.minorStatuses[key], AppBlocStatus.success);
        expect(
          states.any(
            (state) => state.minorStatuses[key] == AppBlocStatus.loading,
          ),
          isFalse,
        );
        final hydratedCount = states.length;
        remote.complete();
        await _settle();
        expect(states.length, hydratedCount);
      },
    );

    for (final fails in [false, true]) {
      test(
        'tier-three refresh ${fails ? 'failure retains cache' : 'change replaces once'}',
        () async {
          final pending = Completer<void>();
          final parent = sampleLifePeriods().first.children.first;
          final cached = sampleLifePeriods();
          final repository = FakeLifeMapChartRepository()
            ..cachedMinorPeriods = cached
            ..minorPeriods = const []
            ..pendingMinorLoad = pending.future
            ..minorFailure = fails
                ? const AppFailure(AppFailureReason.network)
                : null;
          final bloc = LifeMapChartBloc(repository);
          final states = <LifeMapChartState>[];
          final subscription = bloc.stream.listen(states.add);
          addTearDown(subscription.cancel);
          addTearDown(bloc.close);
          bloc.add(
            LifeMapChartEvent.minorPeriodsRequested(
              parent: parent,
              mode: AstrologyMode.vedic,
            ),
          );
          await _settle();
          final hydratedCount = states.length;
          pending.complete();
          await _settle();
          final key = minorPeriodsKey(parent, AstrologyMode.vedic);
          expect(states.length, hydratedCount + (fails ? 0 : 1));
          expect(bloc.state.minorStatuses[key], AppBlocStatus.success);
          expect(bloc.state.minorPeriods[key], fails ? cached : isEmpty);
        },
      );
    }

    test(
      'equal chart refresh does not strand a pending third-tier load',
      () async {
        final parent = sampleLifePeriods().first.children.first;
        final pending = Completer<void>();
        final repository = FakeLifeMapChartRepository(chart: _cyclesChart())
          ..minorPeriods = sampleLifePeriods()
          ..pendingMinorLoad = pending.future;
        final bloc = LifeMapChartBloc(repository);
        addTearDown(bloc.close);
        bloc.add(const LifeMapChartEvent.started());
        await _settle();
        bloc.add(
          LifeMapChartEvent.minorPeriodsRequested(
            parent: parent,
            mode: AstrologyMode.vedic,
          ),
        );
        await _settle();
        bloc.add(const LifeMapChartEvent.refreshed());
        await _settle();
        pending.complete();
        await _settle();
        final key = minorPeriodsKey(parent, AstrologyMode.vedic);
        expect(bloc.state.minorStatuses[key], AppBlocStatus.success);
        expect(bloc.state.minorPeriods[key], isNotEmpty);
      },
    );

    test(
      'changed chart retains a valid cached parent pending revalidation',
      () async {
        final parent = sampleLifePeriods().first.children.first;
        final pending = Completer<void>();
        final cachedMinor = sampleLifePeriods();
        final repository = FakeLifeMapChartRepository(chart: _cyclesChart())
          ..cachedMinorPeriods = cachedMinor
          ..pendingMinorLoad = pending.future;
        final bloc = LifeMapChartBloc(repository);
        addTearDown(bloc.close);
        bloc.add(const LifeMapChartEvent.started());
        await _settle();
        bloc.add(
          LifeMapChartEvent.minorPeriodsRequested(
            parent: parent,
            mode: AstrologyMode.vedic,
          ),
        );
        await _settle();
        repository.chart = _cyclesChart(meaning: 'Changed chart');
        bloc.add(const LifeMapChartEvent.refreshed());
        await _settle();
        pending.complete();
        await _settle();
        final key = minorPeriodsKey(parent, AstrologyMode.vedic);
        expect(bloc.state.minorPeriods[key], isEmpty);
        expect(bloc.state.minorStatuses[key], AppBlocStatus.success);
      },
    );

    test(
      'equal chart refresh retains tier three and has no state emission',
      () async {
        final parent = sampleLifePeriods().first.children.first;
        final repository = FakeLifeMapChartRepository(chart: _cyclesChart())
          ..minorPeriods = sampleLifePeriods();
        final bloc = LifeMapChartBloc(repository);
        addTearDown(bloc.close);
        bloc.add(const LifeMapChartEvent.started());
        await _settle();
        bloc.add(
          LifeMapChartEvent.minorPeriodsRequested(
            parent: parent,
            mode: AstrologyMode.vedic,
          ),
        );
        await _settle();
        final original = bloc.state;
        final states = <LifeMapChartState>[];
        final subscription = bloc.stream.listen(states.add);
        addTearDown(subscription.cancel);
        repository.chart = _cyclesChart();
        bloc.add(const LifeMapChartEvent.refreshed());
        await _settle();
        expect(states, isEmpty);
        expect(bloc.state, same(original));
      },
    );
  });

  test(
    'minor periods send parent and mode once and reuse cached results',
    () async {
      final parent = sampleLifePeriods().first.children.first;
      final repository = FakeLifeMapChartRepository()
        ..minorPeriods = sampleLifePeriods();
      final bloc = LifeMapChartBloc(repository);
      addTearDown(bloc.close);
      bloc.add(
        LifeMapChartEvent.minorPeriodsRequested(
          parent: parent,
          mode: AstrologyMode.western,
        ),
      );
      await _settle();
      final key = minorPeriodsKey(parent, AstrologyMode.western);
      expect(repository.minorRequests, hasLength(1));
      expect(repository.minorRequests.single.parent, same(parent));
      expect(repository.minorRequests.single.mode, AstrologyMode.western);
      expect(bloc.state.minorPeriods[key], repository.minorPeriods);
      expect(bloc.state.minorStatuses[key], AppBlocStatus.success);
      bloc.add(
        LifeMapChartEvent.minorPeriodsRequested(
          parent: parent,
          mode: AstrologyMode.western,
        ),
      );
      await _settle();
      expect(repository.minorRequests, hasLength(1));
      bloc.add(
        LifeMapChartEvent.minorPeriodsRequested(
          parent: parent,
          mode: AstrologyMode.vedic,
        ),
      );
      await _settle();
      expect(repository.minorRequests, hasLength(2));
    },
  );

  test(
    'minor period requests deduplicate in flight and can retry failures',
    () async {
      final parent = sampleLifePeriods().first.children.first;
      final gate = Completer<void>();
      final repository = FakeLifeMapChartRepository()
        ..pendingMinorLoad = gate.future;
      final bloc = LifeMapChartBloc(repository);
      addTearDown(bloc.close);
      final event = LifeMapChartEvent.minorPeriodsRequested(
        parent: parent,
        mode: AstrologyMode.vedic,
      );
      bloc
        ..add(event)
        ..add(event);
      await _settle();
      expect(repository.minorRequests, hasLength(1));
      repository.minorFailure = const AppFailure(AppFailureReason.network);
      gate.complete();
      await _settle();
      final key = minorPeriodsKey(parent, AstrologyMode.vedic);
      expect(bloc.state.minorStatuses[key], AppBlocStatus.failure);
      repository
        ..minorFailure = null
        ..pendingMinorLoad = null;
      bloc.add(event);
      await _settle();
      expect(repository.minorRequests, hasLength(2));
      expect(bloc.state.minorStatuses[key], AppBlocStatus.success);
    },
  );

  test('refresh discards an old in-flight minor response', () async {
    final parent = sampleLifePeriods().first.children.first;
    final gate = Completer<void>();
    final repository = FakeLifeMapChartRepository()
      ..pendingMinorLoad = gate.future
      ..minorPeriods = sampleLifePeriods();
    final bloc = LifeMapChartBloc(repository);
    addTearDown(bloc.close);
    bloc.add(
      LifeMapChartEvent.minorPeriodsRequested(
        parent: parent,
        mode: AstrologyMode.vedic,
      ),
    );
    await _settle();
    bloc.add(const LifeMapChartEvent.refreshed());
    await _settle();
    gate.complete();
    await _settle();
    expect(bloc.state.minorPeriods, isEmpty);
    expect(bloc.state.minorStatuses, isEmpty);
  });

  test('loads the chart once and preserves the backend meaning', () async {
    final repository = _FakeLifeMapChartRepository(_chart());
    final bloc = LifeMapChartBloc(repository);
    addTearDown(bloc.close);

    bloc.add(const LifeMapChartEvent.started());
    await _settle();

    expect(bloc.state.status, AppBlocStatus.success);
    expect(
      (bloc.state.chart as VedicPartnerChartResult).houses!.single.meaning,
      'Self',
    );

    bloc.add(const LifeMapChartEvent.started());
    await _settle();
    expect(repository.loadCallCount, 1);
  });

  test(
    'represents a successful response without chart data as empty',
    () async {
      final bloc = LifeMapChartBloc(_FakeLifeMapChartRepository(null));
      addTearDown(bloc.close);

      bloc.add(const LifeMapChartEvent.started());
      await _settle();

      expect(bloc.state.status, AppBlocStatus.success);
      expect(bloc.state.chart, isNull);
      expect(bloc.state.isEmpty, isTrue);
    },
  );

  test('maps repository failures to a failure state', () async {
    final repository = _FakeLifeMapChartRepository(_chart())
      ..failure = const AppFailure(AppFailureReason.network);
    final bloc = LifeMapChartBloc(repository);
    addTearDown(bloc.close);

    bloc.add(const LifeMapChartEvent.started());
    await _settle();

    expect(bloc.state.status, AppBlocStatus.failure);
    expect(bloc.state.chart, isNull);
  });

  test('does not log a request cancelled during session teardown', () async {
    appTalker.cleanHistory();
    final repository = _FakeLifeMapChartRepository(_chart())
      ..failure = const AppFailure(AppFailureReason.cancelled);
    final bloc = LifeMapChartBloc(repository);
    addTearDown(bloc.close);

    bloc.add(const LifeMapChartEvent.started());
    await _settle();

    expect(bloc.state.status, AppBlocStatus.failure);
    expect(appTalker.history, isEmpty);
  });

  test('refreshes an already loaded chart when explicitly requested', () async {
    final repository = _FakeLifeMapChartRepository(_chart());
    final bloc = LifeMapChartBloc(repository);
    addTearDown(bloc.close);

    bloc.add(const LifeMapChartEvent.started());
    await _settle();
    bloc.add(const LifeMapChartEvent.refreshed());
    await _settle();

    expect(repository.loadCallCount, 2);
    expect(bloc.state.status, AppBlocStatus.success);
  });
}

Future<void> _settle() async {
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
}

VedicPartnerChartResult _cyclesChart({String meaning = 'Original meaning'}) =>
    VedicPartnerChartResult(
      lifePeriods: [
        ChartLifePeriod(
          planet: sampleLifePeriods().first.planet,
          start: DateTime.utc(2000),
          end: DateTime.utc(2020),
          meaning: {'en': meaning, 'vi': 'Ý nghĩa'},
          children: sampleLifePeriods().first.children,
        ),
      ],
    );

VedicPartnerChartResult _chart() => const VedicPartnerChartResult(
  houses: [VedicPartnerChartHouse(meaning: 'Self')],
);

final class _FakeLifeMapChartRepository implements ILifeMapChartRepository {
  _FakeLifeMapChartRepository(this.response);

  final PartnerChartResult? response;
  Object? failure;
  int loadCallCount = 0;

  @override
  Future<({PartnerChartResult? chart})?> readCachedChart() async => null;

  @override
  Future<List<ChartLifePeriod>?> readCachedMinorPeriods({
    required ChartLifePeriod parent,
    required AstrologyMode mode,
  }) async => null;

  @override
  Future<List<ChartLifePeriod>> loadMinorPeriods({
    required ChartLifePeriod parent,
    required AstrologyMode mode,
  }) async => const [];

  @override
  Future<PartnerChartResult?> loadChart() async {
    loadCallCount++;
    if (failure != null) throw failure!;
    return response;
  }

  @override
  Future<PartnerChartResult?> loadStoredChart() => loadChart();
}

final class _CancelledFirstStoredLoadRepository
    implements ILifeMapChartRepository {
  _CancelledFirstStoredLoadRepository({
    required this.pending,
    required this.chart,
  });

  final Completer<void> pending;
  final PartnerChartResult chart;
  int loadStoredChartCallCount = 0;

  @override
  Future<({PartnerChartResult? chart})?> readCachedChart() async => null;

  @override
  Future<List<ChartLifePeriod>?> readCachedMinorPeriods({
    required ChartLifePeriod parent,
    required AstrologyMode mode,
  }) async => null;

  @override
  Future<List<ChartLifePeriod>> loadMinorPeriods({
    required ChartLifePeriod parent,
    required AstrologyMode mode,
  }) async => const [];

  @override
  Future<PartnerChartResult?> loadChart() async => chart;

  @override
  Future<PartnerChartResult?> loadStoredChart() async {
    if (++loadStoredChartCallCount == 1) {
      await pending.future;
      throw const AppFailure(AppFailureReason.cancelled);
    }
    return chart;
  }
}
