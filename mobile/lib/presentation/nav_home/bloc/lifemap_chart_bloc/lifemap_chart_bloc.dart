import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/logging/app_talker.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/chart_life_period.dart';
import 'package:lifelight/domain/astrology/i_life_map_chart_repository.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';

part 'lifemap_chart_bloc.freezed.dart';

/// Loads the persisted chart and caches computed minor periods for its reader.
@injectable
class LifeMapChartBloc extends Bloc<LifeMapChartEvent, LifeMapChartState> {
  LifeMapChartBloc(this._repository) : super(const LifeMapChartState()) {
    on<LifeMapChartStarted>(_onStarted);
    on<LifeMapChartRefreshed>(_onRefreshed);
    on<LifeMapMinorPeriodsRequested>(_onMinorPeriodsRequested);
  }

  final ILifeMapChartRepository _repository;
  int _chartVersion = 0;

  Future<void> _onMinorPeriodsRequested(
    LifeMapMinorPeriodsRequested event,
    Emitter<LifeMapChartState> emit,
  ) async {
    final key = minorPeriodsKey(event.parent, event.mode);
    final status = state.minorStatuses[key];
    if (status == AppBlocStatus.loading ||
        (!event.force && status == AppBlocStatus.success)) {
      return;
    }
    final version = _chartVersion;
    emit(
      state.copyWith(
        minorStatuses: {...state.minorStatuses, key: AppBlocStatus.loading},
      ),
    );
    try {
      final periods = await _repository.loadMinorPeriods(
        parent: event.parent,
        mode: event.mode,
      );
      if (emit.isDone || version != _chartVersion) return;
      emit(
        state.copyWith(
          minorStatuses: {...state.minorStatuses, key: AppBlocStatus.success},
          minorPeriods: {...state.minorPeriods, key: periods},
        ),
      );
    } on AppFailure {
      if (emit.isDone || version != _chartVersion) return;
      emit(
        state.copyWith(
          minorStatuses: {...state.minorStatuses, key: AppBlocStatus.failure},
        ),
      );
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
  ) => _load(emit, isRefresh: true);

  Future<void> _load(
    Emitter<LifeMapChartState> emit, {
    bool isRefresh = false,
  }) async {
    final version = ++_chartVersion;
    emit(
      state.copyWith(
        minorPeriods: const {},
        minorStatuses: const {},
        status: isRefresh && state.chart != null
            ? AppBlocStatus.refreshing
            : AppBlocStatus.loading,
      ),
    );

    try {
      final chart = await _repository.loadChart();
      if (emit.isDone || version != _chartVersion) return;
      emit(state.copyWith(status: AppBlocStatus.success, chart: chart));
    } on AppFailure catch (error) {
      if (emit.isDone || version != _chartVersion) return;
      if (!error.isCancelled) {
        appTalker.error(error.toString());
      }
      emit(state.copyWith(status: AppBlocStatus.failure, chart: null));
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
