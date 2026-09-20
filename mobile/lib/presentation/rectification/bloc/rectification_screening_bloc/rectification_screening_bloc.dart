import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/constants/app_constants.dart';
import 'package:lifelight/domain/rectification/entities/birth_period.dart';
import 'package:lifelight/domain/rectification/entities/birth_time_knowledge_case.dart';

part 'rectification_screening_event.dart';
part 'rectification_screening_state.dart';
part 'rectification_screening_bloc.freezed.dart';

/// Owns Screen E2's screening selection (SRS `V-01`/`V-03`/`V-05`).
///
/// It does NOT start the session: Continue navigates straight to Screen E3
/// carrying the selection, and `RectificationQaBloc` owns the
/// `startSession` stream from there, so the user is not held on this screen
/// while the engine's opening turn streams in. This bloc is therefore
/// purely synchronous — no repository, no loading/failure phase.
///
/// `@injectable` (factory), resolved at the route boundary via
/// `sl<RectificationScreeningBloc>()`, mirroring `OnboardingBloc`.
@injectable
class RectificationScreeningBloc
    extends Bloc<RectificationScreeningEvent, RectificationScreeningState> {
  RectificationScreeningBloc() : super(const RectificationScreeningState()) {
    on<RectificationScreeningCaseSelected>(_onCaseSelected);
    on<RectificationScreeningTimeChanged>(_onTimeChanged);
    on<RectificationScreeningPeriodSelected>(_onPeriodSelected);
    on<RectificationScreeningCaseNoteToggled>(_onCaseNoteToggled);
    on<RectificationScreeningCaseNoteChanged>(_onCaseNoteChanged);
    on<RectificationScreeningPeriodNoteToggled>(_onPeriodNoteToggled);
    on<RectificationScreeningPeriodNoteChanged>(_onPeriodNoteChanged);
  }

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
}
