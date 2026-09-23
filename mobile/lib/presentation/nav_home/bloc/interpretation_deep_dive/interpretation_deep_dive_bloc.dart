import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/logging/app_talker.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation_stream_event.dart';
import 'package:lifelight/domain/interpretation/i_interpretation_repository.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';

part 'interpretation_deep_dive_bloc.freezed.dart';
part 'interpretation_deep_dive_event.dart';
part 'interpretation_deep_dive_state.dart';

/// Owns the current Home life-map deep-dive read.
@injectable
class InterpretationDeepDiveBloc
    extends Bloc<InterpretationDeepDiveEvent, InterpretationDeepDiveState> {
  InterpretationDeepDiveBloc(this._repository)
    : super(const InterpretationDeepDiveState()) {
    on<InterpretationDeepDiveStarted>(_onStarted);
    on<InterpretationDeepDiveRefreshed>(_onRefreshed);
    on<InterpretationDeepDiveDomainChanged>(_onDomainChanged);
    on<InterpretationDeepDiveStreamEventReceived>(_onStreamEventReceived);
    on<InterpretationDeepDiveStreamFailed>(_onStreamFailed);
  }

  final IInterpretationRepository _repository;
  var _requestVersion = 0;
  var _streamVersion = 0;
  // Canceled when a newer request starts and when the bloc closes.
  // ignore: cancel_subscriptions
  StreamSubscription<InterpretationStreamEvent>? _streamSubscription;

  Future<void> _onStarted(
    InterpretationDeepDiveStarted event,
    Emitter<InterpretationDeepDiveState> emit,
  ) async {
    if (state.isBusy && state.domain == event.domain) return;
    if (state.hasData && state.domain == event.domain) return;
    await _load(emit, domain: event.domain, user: event.user);
  }

  Future<void> _onRefreshed(
    InterpretationDeepDiveRefreshed event,
    Emitter<InterpretationDeepDiveState> emit,
  ) => _load(emit, domain: event.domain, isRefresh: true, user: event.user);

  Future<void> _onDomainChanged(
    InterpretationDeepDiveDomainChanged event,
    Emitter<InterpretationDeepDiveState> emit,
  ) => _load(emit, domain: event.domain, user: event.user);

  Future<void> _load(
    Emitter<InterpretationDeepDiveState> emit, {
    required InterpretationDomain domain,
    required UserEntity user,
    bool isRefresh = false,
  }) async {
    final requestVersion = ++_requestVersion;

    final streamingContent = {...state.streamingContent}..remove(domain);
    emit(
      state.copyWith(
        status: AppBlocStatus.loading,
        domain: domain,
        streamingContent: streamingContent,
      ),
    );
    await _cancelStream();
    if (emit.isDone || isClosed || requestVersion != _requestVersion) return;

    //* If exist data for the current domain, return directly without reloading.
    if (!isRefresh && (state.mapInterpretation ?? {}).containsKey(domain)) {
      emit(state.copyWith(status: AppBlocStatus.success, domain: domain));
      return;
    }

    final streamVersion = ++_streamVersion;
    final stream = _repository.streamDeepDive(domain: domain, user: user);
    _streamSubscription = stream.listen(
      (event) {
        if (streamVersion == _streamVersion &&
            requestVersion == _requestVersion &&
            !isClosed) {
          add(
            InterpretationDeepDiveEvent.streamEventReceived(
              domain: domain,
              event: event,
            ),
          );
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        if (streamVersion == _streamVersion &&
            requestVersion == _requestVersion &&
            !isClosed) {
          add(
            InterpretationDeepDiveEvent.streamFailed(
              domain: domain,
              error: error,
            ),
          );
        }
      },
      cancelOnError: false,
    );
  }

  Future<void> _onStreamEventReceived(
    InterpretationDeepDiveStreamEventReceived event,
    Emitter<InterpretationDeepDiveState> emit,
  ) async {
    switch (event.event) {
      case InterpretationTextDeltaStreamEvent(:final content):
        final current = state.streamingContent[event.domain] ?? '';
        if (kDebugMode && current.isEmpty) {
          appTalker.debug('[Interpretation SSE] first text_delta');
        }
        emit(
          state.copyWith(
            status: AppBlocStatus.loading,
            domain: event.domain,
            streamingContent: {
              ...state.streamingContent,
              event.domain: current + content,
            },
          ),
        );
      case InterpretationDoneStreamEvent(:final interpretation):
        if (kDebugMode) appTalker.debug('[Interpretation SSE] done');
        final streamingContent = {...state.streamingContent}
          ..remove(event.domain);
        emit(
          state.copyWith(
            status: AppBlocStatus.success,
            domain: event.domain,
            mapInterpretation: {
              ...?state.mapInterpretation,
              event.domain: interpretation,
            },
            streamingContent: streamingContent,
          ),
        );
        await _cancelStream();
      case InterpretationErrorStreamEvent(:final code):
        if (kDebugMode) appTalker.debug('[Interpretation SSE] error: $code');
        emit(
          state.copyWith(status: AppBlocStatus.failure, domain: event.domain),
        );
        await _cancelStream();
    }
  }

  Future<void> _onStreamFailed(
    InterpretationDeepDiveStreamFailed event,
    Emitter<InterpretationDeepDiveState> emit,
  ) async {
    if (emit.isDone) return;
    if (kDebugMode) {
      appTalker.debug(
        '[Interpretation SSE] stream failed: ${event.error.runtimeType}',
      );
    }
    emit(state.copyWith(status: AppBlocStatus.failure, domain: event.domain));
    await _cancelStream();
  }

  Future<void> _cancelStream() async {
    _streamVersion++;
    final subscription = _streamSubscription;
    _streamSubscription = null;
    await subscription?.cancel();
  }

  @override
  Future<void> close() async {
    await _cancelStream();
    return super.close();
  }
}
