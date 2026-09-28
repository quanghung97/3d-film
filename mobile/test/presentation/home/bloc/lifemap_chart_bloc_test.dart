import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/logging/app_talker.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';
import 'package:lifelight/domain/astrology/i_life_map_chart_repository.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';

void main() {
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
  Future<PartnerChartResult?> loadChart() async {
    loadCallCount++;
    if (failure != null) throw failure!;
    return response;
  }
}
