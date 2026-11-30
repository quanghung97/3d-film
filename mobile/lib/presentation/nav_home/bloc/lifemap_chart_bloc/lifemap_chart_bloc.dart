import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:astara/core/bloc/app_bloc_status.dart';
import 'package:astara/core/logging/app_talker.dart';
import 'package:astara/domain/astrology/entities/partner_chart_result.dart';
import 'package:astara/domain/astrology/entities/chart_content_equality.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/astrology/entities/chart_life_period.dart';
import 'package:astara/domain/astrology/i_life_map_chart_repository.dart';
import 'package:astara/domain/core/failures/app_failure.dart';

part 'lifemap_chart_bloc.freezed.dart';

/// Loads the persisted chart and caches computed minor periods for its reader.
@injectable
class LifeMapChartBloc extends Bloc<LifeMapChartEvent, LifeMapChartState> {
  @factoryMethod
  LifeMapChartBloc(ILifeMapChartRepository repository)
    : this._(repository, false);

  /// Creates the instance used by Astara 3D's mode-free stored-chart reader.
  LifeMapChartBloc.forStoredChart(ILifeMapChartRepository repository)
    : this._(repository, true);

  LifeMapChartBloc._(this._repository, this.useStoredChart)
    : super(const LifeMapChartState()) {
    on<LifeMapChartStarted>(_onStarted);
    on<LifeMapChartRefreshed>(_onRefreshed);
    on<LifeMapMinorPeriodsRequested>(_onMinorPeriodsRequested);
  }

  final ILifeMapChartRepository _repository;

  /// Uses the mode-free stored-chart endpoint and bypasses mode-scoped cache.
  final bool useStoredChart;
  int _chartVersion = 0;
  bool _chartLoading = false;
  bool _chartRefreshPending = false;
  final _minorLoads = <String, Object>{};

  Future<void> _onMinorPeriodsRequested(
    LifeMapMinorPeriodsRequested event,
    Emitter<LifeMapChartState> emit,
  ) async {
    final key = minorPeriodsKey(event.parent, event.mode);
    if (_minorLoads.containsKey(key) ||
        (!event.force && state.minorStatuses[key] == AppBlocStatus.success)) {
      return;
    }
    final request = Object();
    _minorLoads[key] = request;
    bool isCurrent() => !emit.isDone && identical(_minorLoads[key], request);
    try {
      if (!state.minorPeriods.containsKey(key)) {
        final cached = await _repository.readCachedMinorPeriods(
          parent: event.parent,
          mode: event.mode,
        );
        if (!isCurrent()) return;
        if (cached != null) {
          emit(
            state.copyWith(
              minorStatuses: {
                ...state.minorStatuses,
                key: AppBlocStatus.success,
              },
              minorPeriods: {...state.minorPeriods, key: cached},
            ),
          );
        }
      }
      if (!state.minorPeriods.containsKey(key)) {
        emit(
          state.copyWith(
            minorStatuses: {...state.minorStatuses, key: AppBlocStatus.loading},
          ),
        );
      }
      final periods = await _repository.loadMinorPeriods(
        parent: event.parent,
        mode: event.mode,
      );
      if (!isCurrent()) return;
      final current = state.minorPeriods[key];
      if (current != null && lifePeriodsContentEquals(current, periods)) return;
      emit(
        state.copyWith(
          minorStatuses: {...state.minorStatuses, key: AppBlocStatus.success},
          minorPeriods: {...state.minorPeriods, key: periods},
        ),
      );
    } on AppFailure {
      if (!isCurrent() || state.minorPeriods.containsKey(key)) return;
      emit(
        state.copyWith(
          minorStatuses: {...state.minorStatuses, key: AppBlocStatus.failure},
        ),
      );
    } finally {
      if (identical(_minorLoads[key], request)) _minorLoads.remove(key);
    }
  }

  Future<void> _onStarted(
    LifeMapChartStarted event,
    Emitter<LifeMapChartState> emit,
  ) async {
    if (state.status == AppBlocStatus.loading ||
        state.status == AppBlocStatus.refreshing ||
        state.status == AppBlocStatus.success) {
      return;
    }
    await _load(emit);
  }

  Future<void> _onRefreshed(
    LifeMapChartRefreshed event,
    Emitter<LifeMapChartState> emit,
  ) => _load(emit, queueIfLoading: useStoredChart);

  Future<void> _load(
    Emitter<LifeMapChartState> emit, {
    bool queueIfLoading = false,
  }) async {
    if (_chartLoading) {
      if (queueIfLoading) _chartRefreshPending = true;
      return;
    }
    _chartLoading = true;
    final version = _chartVersion;
    bool isCurrent() => !emit.isDone && version == _chartVersion;
    try {
      if (state.status != AppBlocStatus.success) {
        if (useStoredChart) {
          emit(state.copyWith(status: AppBlocStatus.loading, chart: null));
        } else {
          final cached = await _repository.readCachedChart();
          if (!isCurrent()) return;
          if (cached != null) {
            emit(
              state.copyWith(status: AppBlocStatus.success, chart: cached.chart),
            );
          } else {
            emit(state.copyWith(status: AppBlocStatus.loading));
          }
        }
      }
      final chart = useStoredChart
          ? await _repository.loadStoredChart()
          : await _repository.loadChart();
      if (!isCurrent()) return;
      if (state.status == AppBlocStatus.success &&
          chartContentEquals(state.chart, chart)) {
        return;
      }
      ++_chartVersion;
      final retainedLoads = Map<String, Object>.of(_minorLoads);
      _minorLoads.clear();
      final validParents = <String>{
        if (chart != null)
          for (final major in chart.lifePeriods)
            for (final parent in major.children)
              minorPeriodsKey(parent, chart.mode),
      };
      _minorLoads.addEntries(
        retainedLoads.entries.where(
          (entry) => validParents.contains(entry.key),
        ),
      );
      emit(
        state.copyWith(
          status: AppBlocStatus.success,
          chart: chart,
          minorPeriods: {
            for (final entry in state.minorPeriods.entries)
              if (validParents.contains(entry.key)) entry.key: entry.value,
          },
          minorStatuses: {
            for (final entry in state.minorStatuses.entries)
              if (validParents.contains(entry.key) &&
                  (entry.value != AppBlocStatus.loading ||
                      _minorLoads.containsKey(entry.key)))
                entry.key: entry.value,
          },
        ),
      );
    } on AppFailure catch (error) {
      if (!isCurrent() ||
          _chartRefreshPending ||
          state.status == AppBlocStatus.success) {
        return;
      }
      if (!error.isCancelled) appTalker.error(error.toString());
      emit(state.copyWith(status: AppBlocStatus.failure, chart: null));
    } finally {
      _chartLoading = false;
      if (_chartRefreshPending) {
        _chartRefreshPending = false;
        if (!emit.isDone) await _load(emit);
      }
    }
  }
}

@freezed
sealed class LifeMapChartEvent with _$LifeMapChartEvent {
  const factory LifeMapChartEvent.started() = LifeMapChartStarted;

  const factory LifeMapChartEvent.refreshed() = LifeMapChartRefreshed;

  const factory LifeMapChartEvent.minorPeriodsRequested({
    required ChartLifePeriod parent,
    required AstrologyMode mode,
    @Default(false) bool force,
  }) = LifeMapMinorPeriodsRequested;
}

@freezed
abstract class LifeMapChartState with _$LifeMapChartState {
  const factory LifeMapChartState({
    @Default(AppBlocStatus.initial) AppBlocStatus status,
    PartnerChartResult? chart,
    @Default(<String, List<ChartLifePeriod>>{})
    Map<String, List<ChartLifePeriod>> minorPeriods,
    @Default(<String, AppBlocStatus>{})
    Map<String, AppBlocStatus> minorStatuses,
  }) = _LifeMapChartState;
}

String minorPeriodsKey(ChartLifePeriod parent, AstrologyMode mode) =>
    '${mode.wireValue}:${parent.id}';

extension LifeMapChartStateX on LifeMapChartState {
  bool get isEmpty => status == AppBlocStatus.success && chart == null;

  bool get isBusy =>
      status == AppBlocStatus.initial ||
      status == AppBlocStatus.loading ||
      status == AppBlocStatus.refreshing;
}
