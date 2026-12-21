import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:astara/core/analytics/event_tracking_manager.dart';
import 'package:astara/core/analytics/i_analytics_service.dart';
import 'package:astara/core/bloc/app_bloc_status.dart';
import 'package:astara/core/logging/app_talker.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/interpretation/entities/interpretation.dart';
import 'package:astara/domain/interpretation/entities/interpretation_stream_event.dart';
import 'package:astara/domain/interpretation/i_interpretation_repository.dart';
import 'package:astara/domain/onboarding/entities/onboarding_options.dart';

part 'interpretation_deep_dive_bloc.freezed.dart';
part 'interpretation_deep_dive_event.dart';
part 'interpretation_deep_dive_state.dart';

@injectable
class InterpretationDeepDiveBloc
    extends Bloc<InterpretationDeepDiveEvent, InterpretationDeepDiveState> {
  InterpretationDeepDiveBloc(
    this._repository,
    @factoryParam this.domain,
    this._analytics, {
    @factoryParam bool? streamingEnabled,
  }) : _streamingEnabled = streamingEnabled ?? true,
       super(const InterpretationDeepDiveState()) {
    on<InterpretationDeepDiveStarted>(_onStarted);
    on<InterpretationDeepDiveRefreshed>(_onRefreshed);
    on<InterpretationDeepDiveStreamEventReceived>(_onStreamEventReceived);
    on<InterpretationDeepDiveStreamFailed>(_onStreamFailed);
  }

  final IInterpretationRepository _repository;
  final InterpretationDomain domain;
  final IAnalyticsService _analytics;
  final bool _streamingEnabled;
  late final EventTrackingManager _eventTracking = EventTrackingManager(
    _analytics,
  );

  // ignore: cancel_subscriptions
  StreamSubscription<InterpretationStreamEvent>? _streamSubscription;

  int _requestVersion = 0;
  UserEntity? _readingSource;

  Future<void> _onStarted(
    InterpretationDeepDiveStarted event,
    Emitter<InterpretationDeepDiveState> emit,
  ) async {
    if (!event.isRetry &&
        event.user.hasVerifiedBirthTime &&
        (domain == InterpretationDomain.career ||
            domain == InterpretationDomain.finance)) {
      unawaited(_eventTracking.reportCareerFinanceViewed());
    }
    if (event.user.hasVerifiedBirthTime &&
        !event.isRetry &&
        (state.isBusy || state.hasData) &&
        _hasSameBirthSource(event.user)) {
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
    if (!_streamingEnabled) return;

    final requestVersion = ++_requestVersion;
    // Update before cancellation so a newer source or eligibility change wins.
    _readingSource = user.hasVerifiedBirthTime ? user : null;

    await _cancelStream();

    if (emit.isDone || isClosed || requestVersion != _requestVersion) {
      return;
    }

    if (!user.hasVerifiedBirthTime) {
      emit(const InterpretationDeepDiveState());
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

  bool _hasSameBirthSource(UserEntity user) {
    final source = _readingSource;
    return source != null &&
        source.id == user.id &&
        source.birthDate == user.birthDate &&
        source.birthCity == user.birthCity &&
        source.birthTimezone == user.birthTimezone &&
        source.birthLatitude == user.birthLatitude &&
        source.birthLongitude == user.birthLongitude &&
        source.birthHour == user.birthHour &&
        source.birthMinute == user.birthMinute;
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
      error is AppFailure && error.isCancelled;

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

  /// Sheet 1 #19 `interpretation_view`.
  ///
  /// Reported from the completed interpretation rather than from the request:
  /// the style and length the backend actually generated with are what the row
  /// describes, and a stream can still fail after the first delta arrives.
  void _reportView(Interpretation interpretation) {
    unawaited(_eventTracking.reportInterpretationViewed(interpretation));
  }
}
