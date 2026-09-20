import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/user/i_interpretation_preferences_repository.dart';

part 'interpretation_preferences_bloc.freezed.dart';
part 'interpretation_preferences_event.dart';
part 'interpretation_preferences_state.dart';

@injectable
class InterpretationPreferencesBloc
    extends
        Bloc<InterpretationPreferencesEvent, InterpretationPreferencesState> {
  InterpretationPreferencesBloc(this._repository)
    : super(const InterpretationPreferencesState()) {
    on<InterpretationPreferencesInitial>(_onInitial);
    on<InterpretationPreferencesReadingVoiceChanged>(_onReadingVoiceChanged);
    on<InterpretationPreferencesReadingDepthChanged>(_onReadingDepthChanged);
    on<InterpretationPreferencesReadingVoiceSubmitted>(
      _onReadingVoiceSubmitted,
    );
    on<InterpretationPreferencesReadingDepthSubmitted>(
      _onReadingDepthSubmitted,
    );
  }

  final IInterpretationPreferencesRepository _repository;

  Future<void> _onReadingVoiceChanged(
    InterpretationPreferencesReadingVoiceChanged event,
    Emitter<InterpretationPreferencesState> emit,
  ) async {
    if (event.value == state.readingVoice) {
      return;
    }

    emit(state.copyWith(readingVoice: event.value));

    add(const InterpretationPreferencesReadingVoiceSubmitted());
  }

  Future<void> _onReadingDepthChanged(
    InterpretationPreferencesReadingDepthChanged event,
    Emitter<InterpretationPreferencesState> emit,
  ) async {
    if (event.value == state.readingDepth) {
      return;
    }

    emit(state.copyWith(readingDepth: event.value));

    add(const InterpretationPreferencesReadingDepthSubmitted());
  }

  Future<void> _onReadingVoiceSubmitted(
    InterpretationPreferencesReadingVoiceSubmitted event,
    Emitter<InterpretationPreferencesState> emit,
  ) async {
    emit(state.copyWith(status: AppBlocStatus.loading));

    try {
      final result = await _repository.updateReadingVoice(state.readingVoice);

      emit(state.copyWith(status: AppBlocStatus.success, user: result));
    } on ApiException catch (error) {
      emit(state.copyWith(status: AppBlocStatus.failure, error: error));
    }
  }

  Future<void> _onReadingDepthSubmitted(
    InterpretationPreferencesReadingDepthSubmitted event,
    Emitter<InterpretationPreferencesState> emit,
  ) async {
    emit(state.copyWith(status: AppBlocStatus.loading));

    try {
      final result = await _repository.updateReadingDepth(state.readingDepth);

      emit(state.copyWith(status: AppBlocStatus.success, user: result));
    } on ApiException catch (error) {
      emit(state.copyWith(status: AppBlocStatus.failure, error: error));
    }
  }

  Future<void> _onInitial(
    InterpretationPreferencesInitial event,
    Emitter<InterpretationPreferencesState> emit,
  ) async {
    emit(
      state.copyWith(
        readingVoice: event.readingVoice ?? state.readingVoice,
        readingDepth: event.readingDepth ?? state.readingDepth,
      ),
    );
  }
}
