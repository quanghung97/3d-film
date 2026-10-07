import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/domain/rectification/rectification_constants.dart';

part 'rectification_screening_event.dart';
part 'rectification_screening_state.dart';
part 'rectification_screening_bloc.freezed.dart';

/// Owns Screen E2's screening selection: the birth-time window the user
/// remembers and one free-text note.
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
    on<RectificationScreeningRangeStartChanged>(
      (event, emit) => emit(state.copyWith(rangeStart: event.time)),
    );
    on<RectificationScreeningRangeEndChanged>(
      (event, emit) => emit(state.copyWith(rangeEnd: event.time)),
    );
    on<RectificationScreeningNoteToggled>(
      (event, emit) => emit(state.copyWith(noteExpanded: !state.noteExpanded)),
    );
    on<RectificationScreeningNoteChanged>(
      (event, emit) => emit(state.copyWith(note: event.note)),
    );
  }
}
