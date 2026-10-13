import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import '../../../support/fake_lifemap_chart_repository.dart';
import '../../../support/chart_life_period_fixtures.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/chart_life_period.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/logging/app_talker.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';
import 'package:lifelight/domain/astrology/i_life_map_chart_repository.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';

void main() {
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

VedicPartnerChartResult _chart() => const VedicPartnerChartResult(
  houses: [VedicPartnerChartHouse(meaning: 'Self')],
);

final class _FakeLifeMapChartRepository implements ILifeMapChartRepository {
  _FakeLifeMapChartRepository(this.response);

  final PartnerChartResult? response;
  Object? failure;
  int loadCallCount = 0;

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
}
