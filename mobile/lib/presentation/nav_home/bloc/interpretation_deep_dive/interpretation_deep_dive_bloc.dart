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

/// Owns independent Home life-map reads and the currently selected domain.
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
  final _requestVersions = <InterpretationDomain, int>{};
  final _statuses = <InterpretationDomain, AppBlocStatus>{};
  final _streamSubscriptions =
      <InterpretationDomain, StreamSubscription<InterpretationStreamEvent>>{};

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
    if (!isRefresh &&
        _statuses.containsKey(domain) &&
        _statuses[domain] != AppBlocStatus.failure) {
      emit(state.copyWith(domain: domain, status: _statuses[domain]!));
      return;
    }
    final requestVersion = (_requestVersions[domain] ?? 0) + 1;
    _requestVersions[domain] = requestVersion;
    _statuses[domain] = AppBlocStatus.loading;

    final streamingContent = {...state.streamingContent}..remove(domain);
    emit(
      state.copyWith(
        status: AppBlocStatus.loading,
        domain: domain,
        streamingContent: streamingContent,
      ),
    );
    await _cancelStream(domain);
    if (emit.isDone || isClosed || requestVersion != _requestVersions[domain]) {
      return;
    }

    final stream = _repository.streamDeepDive(domain: domain, user: user);
    _streamSubscriptions[domain] = stream.listen(
      (event) {
        if (requestVersion == _requestVersions[domain] && !isClosed) {
          add(
            InterpretationDeepDiveEvent.streamEventReceived(
              domain: domain,
              event: event,
            ),
          );
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        if (requestVersion == _requestVersions[domain] && !isClosed) {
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
            status: state.domain == event.domain
                ? AppBlocStatus.loading
                : state.status,
            streamingContent: {
              ...state.streamingContent,
              event.domain: current + content,
            },
          ),
        );
      case InterpretationDoneStreamEvent(:final interpretation):
        _statuses[event.domain] = AppBlocStatus.success;
        if (kDebugMode) appTalker.debug('[Interpretation SSE] done');
        final streamingContent = {...state.streamingContent}
          ..remove(event.domain);
        emit(
          state.copyWith(
            status: state.domain == event.domain
                ? AppBlocStatus.success
                : state.status,
            mapInterpretation: {
              ...?state.mapInterpretation,
              event.domain: interpretation,
            },
            streamingContent: streamingContent,
          ),
        );
        await _cancelStream(event.domain);
      case InterpretationErrorStreamEvent(:final code):
        _statuses[event.domain] = AppBlocStatus.failure;
        if (kDebugMode) appTalker.debug('[Interpretation SSE] error: $code');
        emit(
          state.copyWith(
            status: state.domain == event.domain
                ? AppBlocStatus.failure
                : state.status,
          ),
        );
        await _cancelStream(event.domain);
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
    _statuses[event.domain] = AppBlocStatus.failure;
    emit(
      state.copyWith(
        status: state.domain == event.domain
            ? AppBlocStatus.failure
            : state.status,
      ),
    );
    await _cancelStream(event.domain);
  }

  Future<void> _cancelStream(InterpretationDomain domain) async {
    final subscription = _streamSubscriptions.remove(domain);
    await subscription?.cancel();
  }

  @override
  Future<void> close() async {
    _requestVersions.clear();
    await Future.wait([
      for (final domain in _streamSubscriptions.keys.toList())
        _cancelStream(domain),
    ]);
    return super.close();
  }
}
