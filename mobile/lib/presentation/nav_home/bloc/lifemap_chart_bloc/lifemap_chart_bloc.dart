import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/logging/app_talker.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';
import 'package:lifelight/domain/astrology/i_life_map_chart_repository.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';

part 'lifemap_chart_bloc.freezed.dart';

/// Loads the persisted chart only while the Life Map detail sheet is open.
@injectable
class LifeMapChartBloc extends Bloc<LifeMapChartEvent, LifeMapChartState> {
  LifeMapChartBloc(this._repository) : super(const LifeMapChartState()) {
    on<LifeMapChartStarted>(_onStarted);
    on<LifeMapChartRefreshed>(_onRefreshed);
  }

  final ILifeMapChartRepository _repository;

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
    emit(
      state.copyWith(
        status: isRefresh && state.chart != null
            ? AppBlocStatus.refreshing
            : AppBlocStatus.loading,
      ),
    );

    try {
      final chart = await _repository.loadChart();
      if (emit.isDone) return;
      emit(state.copyWith(status: AppBlocStatus.success, chart: chart));
    } on AppFailure catch (error) {
      if (emit.isDone) return;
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
}

@freezed
abstract class LifeMapChartState with _$LifeMapChartState {
  const factory LifeMapChartState({
    @Default(AppBlocStatus.initial) AppBlocStatus status,
    PartnerChartResult? chart,
  }) = _LifeMapChartState;
}

extension LifeMapChartStateX on LifeMapChartState {
  bool get isEmpty => status == AppBlocStatus.success && chart == null;

  bool get isBusy =>
      status == AppBlocStatus.initial ||
      status == AppBlocStatus.loading ||
      status == AppBlocStatus.refreshing;
}
