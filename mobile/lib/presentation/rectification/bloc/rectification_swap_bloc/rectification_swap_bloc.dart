import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/analytics/analytics_event.dart';
import 'package:lifelight/core/analytics/analytics_param.dart';
import 'package:lifelight/core/analytics/analytics_value.dart';
import 'package:lifelight/core/analytics/i_analytics_service.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/domain/rectification/entities/proposed_time.dart';
import 'package:lifelight/domain/rectification/entities/rectification_recommendation.dart';
import 'package:lifelight/domain/rectification/i_rectification_repository.dart';

part 'rectification_swap_event.dart';
part 'rectification_swap_state.dart';
part 'rectification_swap_bloc.freezed.dart';

/// Owns Screen E8's swap list (`REQ-RECT-04` / `REQ-RECT-003`): loading the
/// applied session's candidates, tracking which one the deck currently has
/// locally selected, and committing a swap.
///
/// `@injectable` (factory), resolved at the route boundary via
/// `sl<RectificationSwapBloc>()`, mirroring `RectificationQaBloc`.
@injectable
class RectificationSwapBloc
    extends Bloc<RectificationSwapEvent, RectificationSwapState> {
  RectificationSwapBloc(this._repository, this._analytics)
    : super(const RectificationSwapState()) {
    on<RectificationSwapStarted>(_onStarted);
    on<RectificationSwapOptionSelected>(_onOptionSelected);
    on<RectificationSwapApplyRequested>(_onApplyRequested);
  }

  final IRectificationRepository _repository;
  final IAnalyticsService _analytics;

  /// Synchronous rapid-double-apply guard — see
  /// `RectificationQaBloc._isApplying` for why a synchronous field (not a
  /// `state.isApplying` read) is required.
  bool _isApplying = false;

  Future<void> _onStarted(
    RectificationSwapStarted event,
    Emitter<RectificationSwapState> emit,
  ) async {
    emit(state.copyWith(status: AppBlocStatus.loading, error: null));

    try {
      final recommendation = await _repository.loadRecommendation();
      if (emit.isDone) return;

      if (recommendation.appliedSessionId == null ||
          recommendation.proposedTimes.isEmpty ||
          !recommendation.isWithinFreeSwapWindow) {
        emit(
          state.copyWith(
            status: AppBlocStatus.failure,
            // Nothing on the account is inside the free-swap window.
            error: const AppFailure(AppFailureReason.resourceNotFound),
          ),
        );
        return;
      }

      emit(
        state.copyWith(
          status: AppBlocStatus.success,
          recommendation: recommendation,
          selectedTimeId: recommendation.topProposedTime?.id,
        ),
      );
    } on AppFailure catch (error) {
      if (emit.isDone) return;
      emit(state.copyWith(status: AppBlocStatus.failure, error: error));
    } catch (error) {
      if (emit.isDone) return;
      emit(
        state.copyWith(
          status: AppBlocStatus.failure,
          error: _asFailure(error),
        ),
      );
    }
  }

  void _onOptionSelected(
    RectificationSwapOptionSelected event,
    Emitter<RectificationSwapState> emit,
  ) {
    emit(state.copyWith(selectedTimeId: event.proposedTimeId));
  }

  Future<void> _onApplyRequested(
    RectificationSwapApplyRequested event,
    Emitter<RectificationSwapState> emit,
  ) async {
    final proposedTimeId = state.selectedTimeId;
    final sessionId = state.recommendation?.appliedSessionId;
    if (_isApplying || proposedTimeId == null || sessionId == null) return;
    _isApplying = true;
    emit(state.copyWith(applyStatus: AppBlocStatus.loading, error: null));

    try {
      await _repository.swap(
        sessionId: sessionId,
        proposedTimeId: proposedTimeId,
      );
      // Sheet 1 #17. `within_window` is true by construction: the backend
      // enforces the same window and would have thrown otherwise, so a
      // completed swap is always an in-window one.
      unawaited(
        _analytics.logEvent(
          AnalyticsEvent.rectificationSwap,
          parameters: {
            AnalyticsParam.sessionId: AnalyticsValue.text(sessionId),
            AnalyticsParam.withinWindow: const AnalyticsValue.flag(value: true),
          },
        ),
      );
      if (emit.isDone) return;
      emit(state.copyWith(applyStatus: AppBlocStatus.success));
    } on AppFailure catch (error) {
      if (emit.isDone) return;
      emit(state.copyWith(applyStatus: AppBlocStatus.failure, error: error));
    } catch (error) {
      if (emit.isDone) return;
      emit(
        state.copyWith(
          applyStatus: AppBlocStatus.failure,
          error: _asFailure(error),
        ),
      );
    } finally {
      _isApplying = false;
    }
  }

  /// The typed failure for something raised inside a handler.
  ///
  /// A repository or stream call has already been classified at the data
  /// boundary, so that verdict is kept; a fault raised locally has no
  /// business reason to report.
  static AppFailure _asFailure(Object error) => error is AppFailure
      ? error
      : const AppFailure(AppFailureReason.unknown);

}
