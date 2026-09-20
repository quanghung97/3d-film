import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/constants/app_constants.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/rectification/entities/birth_period.dart';
import 'package:lifelight/domain/rectification/entities/birth_time_knowledge_case.dart';
import 'package:lifelight/domain/rectification/entities/rectification_turn_event.dart';
import 'package:lifelight/domain/rectification/i_rectification_repository.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

part 'rectification_screening_event.dart';
part 'rectification_screening_state.dart';
part 'rectification_screening_bloc.freezed.dart';

/// Owns Screen E2's screening selection (SRS `V-01`/`V-03`/`V-05`) and
/// submits it as the first rectification turn.
///
/// `@injectable` (factory), resolved at the route boundary via
/// `sl<RectificationScreeningBloc>()`, mirroring `OnboardingBloc`.
@injectable
class RectificationScreeningBloc
    extends Bloc<RectificationScreeningEvent, RectificationScreeningState> {
  RectificationScreeningBloc(this._repository)
    : super(const RectificationScreeningState()) {
    on<RectificationScreeningCaseSelected>(_onCaseSelected);
    on<RectificationScreeningTimeChanged>(_onTimeChanged);
    on<RectificationScreeningPeriodSelected>(_onPeriodSelected);
    on<RectificationScreeningCaseNoteToggled>(_onCaseNoteToggled);
    on<RectificationScreeningCaseNoteChanged>(_onCaseNoteChanged);
    on<RectificationScreeningPeriodNoteToggled>(_onPeriodNoteToggled);
    on<RectificationScreeningPeriodNoteChanged>(_onPeriodNoteChanged);
    on<RectificationScreeningContinueRequested>(_onContinueRequested);
  }

  final IRectificationRepository _repository;

  /// Rapid-double-submit guard. Reading `state.isSubmitting` is not reliable
  /// here: flutter_bloc dispatches events concurrently, so a second event can
  /// enter the handler before the first's `emit` is observable in `state`.
  /// A synchronous field set before the handler's first `await` cannot race —
  /// Dart runs the handler body up to that suspension point atomically.
  bool _isSubmitting = false;

  void _onCaseSelected(
    RectificationScreeningCaseSelected event,
    Emitter<RectificationScreeningState> emit,
  ) {
    // Switching case invalidates whichever range belonged to the previous
    // one, so V-05's "no range" gate re-engages until the user resolves the
    // newly selected case.
    emit(
      state.copyWith(
        selectedCase: event.knowledgeCase,
        pickedTime: event.knowledgeCase == BirthTimeKnowledgeCase.knownTime
            ? state.pickedTime ?? AppConstants.onboardingDefaultBirthTime
            : null,
        selectedPeriod: event.knowledgeCase == BirthTimeKnowledgeCase.knownTime
            ? null
            : state.selectedPeriod,
      ),
    );
  }

  void _onTimeChanged(
    RectificationScreeningTimeChanged event,
    Emitter<RectificationScreeningState> emit,
  ) {
    emit(state.copyWith(pickedTime: event.time));
  }

  void _onPeriodSelected(
    RectificationScreeningPeriodSelected event,
    Emitter<RectificationScreeningState> emit,
  ) {
    emit(state.copyWith(selectedPeriod: event.period));
  }

  void _onCaseNoteToggled(
    RectificationScreeningCaseNoteToggled event,
    Emitter<RectificationScreeningState> emit,
  ) {
    emit(state.copyWith(caseNoteExpanded: !state.caseNoteExpanded));
  }

  void _onCaseNoteChanged(
    RectificationScreeningCaseNoteChanged event,
    Emitter<RectificationScreeningState> emit,
  ) {
    emit(state.copyWith(caseNote: event.note));
  }

  void _onPeriodNoteToggled(
    RectificationScreeningPeriodNoteToggled event,
    Emitter<RectificationScreeningState> emit,
  ) {
    emit(state.copyWith(periodNoteExpanded: !state.periodNoteExpanded));
  }

  void _onPeriodNoteChanged(
    RectificationScreeningPeriodNoteChanged event,
    Emitter<RectificationScreeningState> emit,
  ) {
    emit(state.copyWith(periodNote: event.note));
  }

  Future<void> _onContinueRequested(
    RectificationScreeningContinueRequested event,
    Emitter<RectificationScreeningState> emit,
  ) async {
    if (!state.canContinue || _isSubmitting) return;
    _isSubmitting = true;

    emit(state.copyWith(status: AppBlocStatus.loading, error: null));

    final knownTime = state.selectedCase == BirthTimeKnowledgeCase.knownTime
        ? state.pickedTime!.toHHMM()
        : null;
    final estimatedWindow =
        state.selectedCase == BirthTimeKnowledgeCase.knownTime
        ? null
        : state.selectedPeriod!.window;

    try {
      String? sessionId;
      await for (final turnEvent in _repository.startSession(
        knownTime: knownTime,
        estimatedWindow: estimatedWindow,
      )) {
        if (turnEvent is RectificationSessionStartedTurnEvent) {
          sessionId = turnEvent.sessionId;
        }
      }
      if (emit.isDone) return;

      emit(state.copyWith(status: AppBlocStatus.success, sessionId: sessionId));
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
    } finally {
      _isSubmitting = false;
    }
  }
}
