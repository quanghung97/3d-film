import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/analytics/analytics_event.dart';
import 'package:lifelight/core/analytics/analytics_param.dart';
import 'package:lifelight/core/analytics/analytics_reporting.dart';
import 'package:lifelight/core/analytics/analytics_user_property.dart';
import 'package:lifelight/core/analytics/analytics_value.dart';
import 'package:lifelight/core/analytics/i_analytics_service.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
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
  InterpretationPreferencesBloc(this._repository, this._analytics)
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
    on<InterpretationPreferencesAstrologyModeChanged>(_onAstrologyModeChanged);
    on<InterpretationPreferencesAstrologyModeSubmitted>(
      _onAstrologyModeSubmitted,
    );
  }

  final IInterpretationPreferencesRepository _repository;
  final IAnalyticsService _analytics;

  /// The value in effect before the change now being saved.
  ///
  /// Held here because the optimistic emit overwrites `state` before the
  /// submit handler runs, and Sheet 1 #38/#39 report `from_*` as well as
  /// `to_*` — a change from an unknown origin is not the reported shape.
  ReadingVoiceEnum? _previousReadingVoice;
  ReadingDepthEnum? _previousReadingDepth;

  Future<void> _onReadingVoiceChanged(
    InterpretationPreferencesReadingVoiceChanged event,
    Emitter<InterpretationPreferencesState> emit,
  ) async {
    if (event.value == state.readingVoice) {
      return;
    }

    _previousReadingVoice = state.readingVoice;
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

    _previousReadingDepth = state.readingDepth;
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

      _reportStyleChange(state.readingVoice);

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

      _reportLengthChange(state.readingDepth);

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
        astrologyMode: event.astrologyMode ?? state.astrologyMode,
      ),
    );
  }

  void _onAstrologyModeChanged(
    InterpretationPreferencesAstrologyModeChanged event,
    Emitter<InterpretationPreferencesState> emit,
  ) {
    if (event.mode == state.astrologyMode) {
      return;
    }

    emit(state.copyWith(astrologyMode: event.mode));

    add(const InterpretationPreferencesEvent.onAstrologyModeSubmitted());
  }

  Future<void> _onAstrologyModeSubmitted(
    InterpretationPreferencesAstrologyModeSubmitted event,
    Emitter<InterpretationPreferencesState> emit,
  ) async {
    emit(state.copyWith(status: AppBlocStatus.loading, error: null));

    try {
      final result = await _repository.updateAstrologyMode(state.astrologyMode);

      emit(state.copyWith(status: AppBlocStatus.success, user: result));
    } on ApiException catch (error) {
      emit(state.copyWith(status: AppBlocStatus.failure, error: error));
    }
  }

  /// Sheet 1 #38 `interpretation_style_change` plus Sheet 3's
  /// `interpretation_style`, reported only once the backend has accepted the
  /// change — the optimistic emit is not a saved preference.
  void _reportStyleChange(ReadingVoiceEnum voice) {
    final previous = _previousReadingVoice;
    _previousReadingVoice = null;
    if (previous != null) {
      unawaited(
        _analytics.logEvent(
          AnalyticsEvent.interpretationStyleChange,
          parameters: {
            AnalyticsParam.fromStyle: previous.analyticsValue,
            AnalyticsParam.toStyle: voice.analyticsValue,
            AnalyticsParam.source: const AnalyticsValue.text('settings'),
          },
        ),
      );
    }
    unawaited(
      _analytics.setUserProperty(
        AnalyticsUserProperty.interpretationStyle,
        voice.analyticsValue,
      ),
    );
  }

  /// Sheet 1 #39 `interpretation_length_change` plus Sheet 3's
  /// `interpretation_length`.
  void _reportLengthChange(ReadingDepthEnum depth) {
    final previous = _previousReadingDepth;
    _previousReadingDepth = null;
    if (previous != null) {
      unawaited(
        _analytics.logEvent(
          AnalyticsEvent.interpretationLengthChange,
          parameters: {
            AnalyticsParam.fromLength: previous.analyticsValue,
            AnalyticsParam.toLength: depth.analyticsValue,
            AnalyticsParam.source: const AnalyticsValue.text('settings'),
          },
        ),
      );
    }
    unawaited(
      _analytics.setUserProperty(
        AnalyticsUserProperty.interpretationLength,
        depth.analyticsValue,
      ),
    );
  }
}
