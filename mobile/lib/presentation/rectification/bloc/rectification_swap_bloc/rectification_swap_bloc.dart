import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/rectification/entities/proposed_time.dart';
import 'package:lifelight/domain/rectification/entities/rectification_session.dart';
import 'package:lifelight/domain/rectification/entities/rectification_status.dart';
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
  RectificationSwapBloc(this._repository)
    : super(const RectificationSwapState(sessionId: '')) {
    on<RectificationSwapStarted>(_onStarted);
    on<RectificationSwapOptionSelected>(_onOptionSelected);
    on<RectificationSwapApplyRequested>(_onApplyRequested);
  }

  final IRectificationRepository _repository;

  /// Synchronous rapid-double-apply guard — see
  /// `RectificationQaBloc._isApplying` for why a synchronous field (not a
  /// `state.isApplying` read) is required.
  bool _isApplying = false;

  Future<void> _onStarted(
    RectificationSwapStarted event,
    Emitter<RectificationSwapState> emit,
  ) async {
    emit(
      state.copyWith(
        sessionId: event.sessionId,
        status: AppBlocStatus.loading,
        error: null,
      ),
    );

    try {
      final session = await _repository.loadCurrentSession();
      if (emit.isDone) return;

      if (session == null ||
          session.id != event.sessionId ||
          session.status != RectificationStatus.applied) {
        emit(
          state.copyWith(
            status: AppBlocStatus.failure,
            error: ApiException.customError(
              errorMessage:
                  'Applied rectification session ${event.sessionId} not '
                  'found',
            ),
          ),
        );
        return;
      }

      emit(
        state.copyWith(
          status: AppBlocStatus.success,
          session: session,
          selectedTimeId: session.selectedTimeId,
        ),
      );
    } on ApiException catch (error) {
      if (emit.isDone) return;
      emit(state.copyWith(status: AppBlocStatus.failure, error: error));
    } catch (error, stackTrace) {
      if (emit.isDone) return;
      emit(
        state.copyWith(
          status: AppBlocStatus.failure,
          error: ApiException.error(error, stackTrace),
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
    if (_isApplying || proposedTimeId == null) return;
    _isApplying = true;
    emit(state.copyWith(applyStatus: AppBlocStatus.loading, error: null));

    try {
      final session = await _repository.swap(
        sessionId: state.sessionId,
        proposedTimeId: proposedTimeId,
      );
      if (emit.isDone) return;
      emit(
        state.copyWith(applyStatus: AppBlocStatus.success, session: session),
      );
    } on ApiException catch (error) {
      if (emit.isDone) return;
      emit(state.copyWith(applyStatus: AppBlocStatus.failure, error: error));
    } catch (error, stackTrace) {
      if (emit.isDone) return;
      emit(
        state.copyWith(
          applyStatus: AppBlocStatus.failure,
          error: ApiException.error(error, stackTrace),
        ),
      );
    } finally {
      _isApplying = false;
    }
  }
}
