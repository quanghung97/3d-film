import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/analytics/analytics_event.dart';
import 'package:lifelight/core/analytics/analytics_param.dart';
import 'package:lifelight/core/analytics/analytics_reporting.dart';
import 'package:lifelight/core/analytics/analytics_user_property.dart';
import 'package:lifelight/core/analytics/i_analytics_service.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/logging/app_talker.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation_stream_event.dart';
import 'package:lifelight/domain/interpretation/i_interpretation_repository.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';

part 'interpretation_deep_dive_bloc.freezed.dart';
part 'interpretation_deep_dive_event.dart';
part 'interpretation_deep_dive_state.dart';

@injectable
class InterpretationDeepDiveBloc
    extends Bloc<InterpretationDeepDiveEvent, InterpretationDeepDiveState> {
  InterpretationDeepDiveBloc(
    this._repository,
    @factoryParam this.domain,
    this._analytics,
  ) : super(const InterpretationDeepDiveState()) {
    on<InterpretationDeepDiveStarted>(_onStarted);
    on<InterpretationDeepDiveRefreshed>(_onRefreshed);
    on<InterpretationDeepDiveStreamEventReceived>(_onStreamEventReceived);
    on<InterpretationDeepDiveStreamFailed>(_onStreamFailed);
  }

  final IInterpretationRepository _repository;
  final InterpretationDomain domain;
  final IAnalyticsService _analytics;

  // ignore: cancel_subscriptions
  StreamSubscription<InterpretationStreamEvent>? _streamSubscription;

  int _requestVersion = 0;

  Future<void> _onStarted(
    InterpretationDeepDiveStarted event,
    Emitter<InterpretationDeepDiveState> emit,
  ) async {
    if (!event.isRetry && (state.isBusy || state.hasData)) {
      return;
    }

    await _load(emit, user: event.user);
  }

  Future<void> _onRefreshed(
    InterpretationDeepDiveRefreshed event,
    Emitter<InterpretationDeepDiveState> emit,
  ) {
    return _load(emit, user: event.user, isRefresh: true);
  }

  Future<void> _load(
    Emitter<InterpretationDeepDiveState> emit, {
    required UserEntity user,
    bool isRefresh = false,
  }) async {
    final requestVersion = ++_requestVersion;

    await _cancelStream();

    if (emit.isDone || isClosed || requestVersion != _requestVersion) {
      return;
    }

    emit(
      state.copyWith(
        status: isRefresh ? AppBlocStatus.refreshing : AppBlocStatus.loading,
        interpretation: null,
        streamingContent: '',
      ),
    );

    final stream = _repository.streamDeepDive(domain: domain, user: user);

    _streamSubscription = stream.listen(
      (streamEvent) {
        if (isClosed || requestVersion != _requestVersion) {
          return;
        }

        add(
          InterpretationDeepDiveEvent.streamEventReceived(
            requestVersion: requestVersion,
            event: streamEvent,
          ),
        );
      },
      onError: (Object error, StackTrace stackTrace) {
        if (isClosed || requestVersion != _requestVersion) {
          return;
        }

        add(
          InterpretationDeepDiveEvent.streamFailed(
            requestVersion: requestVersion,
            error: error,
          ),
        );
      },
      cancelOnError: false,
    );
  }

  Future<void> _onStreamEventReceived(
    InterpretationDeepDiveStreamEventReceived event,
    Emitter<InterpretationDeepDiveState> emit,
  ) async {
    // Ignore stale events from the previous domain/request.
    if (event.requestVersion != _requestVersion) {
      return;
    }

    switch (event.event) {
      case InterpretationTextDeltaStreamEvent(:final content):
        if (kDebugMode && state.streamingContent.isEmpty) {
          appTalker.debug('[Interpretation SSE] first text_delta');
        }

        emit(
          state.copyWith(
            status: AppBlocStatus.loading,
            streamingContent: state.streamingContent + content,
          ),
        );

      case InterpretationDoneStreamEvent(:final interpretation):
        if (kDebugMode) {
          appTalker.debug('[Interpretation SSE] done');
        }

        _reportView(interpretation);

        emit(
          state.copyWith(
            status: AppBlocStatus.success,
            interpretation: interpretation,
            streamingContent: '',
          ),
        );

        await _cancelStream();

      case InterpretationErrorStreamEvent(:final code):
        if (kDebugMode) {
          appTalker.debug('[Interpretation SSE] error: $code');
        }

        emit(state.copyWith(status: AppBlocStatus.failure));

        await _cancelStream();
    }
  }

  Future<void> _onStreamFailed(
    InterpretationDeepDiveStreamFailed event,
    Emitter<InterpretationDeepDiveState> emit,
  ) async {
    if (emit.isDone || event.requestVersion != _requestVersion) {
      return;
    }

    if (kDebugMode && !_isCancelled(event.error)) {
      appTalker.debug(
        '[Interpretation SSE] stream failed: '
        '${event.error.runtimeType}',
      );
    }

    emit(
      state.copyWith(
        status: AppBlocStatus.failure,
        errorCode: _asFailure(event.error),
      ),
    );

    await _cancelStream();
  }

  /// The typed failure for a stream error.
  ///
  /// The SSE data source already classified anything it raised; a fault from
  /// elsewhere on the stream has no business reason to report.
  static AppFailure _asFailure(Object error) =>
      error is AppFailure ? error : const AppFailure(AppFailureReason.unknown);

  static bool _isCancelled(Object error) =>
      (error is AppFailure && error.isCancelled) ||
      error is DioException && error.type == DioExceptionType.cancel;

  Future<void> _cancelStream() async {
    final subscription = _streamSubscription;
    _streamSubscription = null;

    await subscription?.cancel();
  }

  @override
  Future<void> close() async {
    _requestVersion++;

    await _cancelStream();

    return super.close();
  }

  /// Sheet 1 #19 `interpretation_view`, plus the Sheet 3 properties it
  /// triggers.
  ///
  /// Reported from the completed interpretation rather than from the request:
  /// the style and length the backend actually generated with are what the row
  /// describes, and a stream can still fail after the first delta arrives.
  void _reportView(Interpretation interpretation) {
    unawaited(
      _analytics.logEvent(
        AnalyticsEvent.interpretationView,
        parameters: {
          AnalyticsParam.domain: interpretation.domain.analyticsValue,
          AnalyticsParam.period: interpretation.timeScope.analyticsValue,
          AnalyticsParam.style:
              interpretation.interpretationStyle.analyticsValue,
        },
      ),
    );
    unawaited(
      _analytics.setUserProperty(
        AnalyticsUserProperty.interpretationStyle,
        interpretation.interpretationStyle.analyticsValue,
      ),
    );
    unawaited(
      _analytics.setUserProperty(
        AnalyticsUserProperty.interpretationLength,
        interpretation.interpretationLength.analyticsValue,
      ),
    );
  }
}
