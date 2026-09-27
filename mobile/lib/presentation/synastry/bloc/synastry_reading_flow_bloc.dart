import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/logging/app_talker.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/synastry/entities/synastry_stream_event.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/domain/synastry/i_synastry_repository.dart';

part 'synastry_reading_flow_bloc.freezed.dart';
part 'synastry_reading_flow_event.dart';
part 'synastry_reading_flow_state.dart';

/// Owns one reading from the sealed envelope (F-06) through the opened
/// reading (F-07): the single `open` command, and the narrative stream that
/// follows it.
///
/// This is a **flow-owned** bloc, provided once above both routes by the
/// router's synastry reading `ShellRoute` — not per route. That is the whole
/// point: the reading screen is reached with `pushReplacement`, and a
/// route-owned bloc would be closed by that replacement, cancelling the
/// subscription mid-narrative. The two screens are one flow over one turn, so
/// one bloc spans them (`bloc-patterns`: "let one BLoC span related routes
/// when leaving one step must not discard flow state").
///
/// It replaces `SynastryTurnOpenCubit`, which owned only the open round trip.
/// That cubit's reasoning still holds for what is kept out: the letters inbox
/// keeps its own bloc, because a paginated list has a different lifetime and
/// different retry semantics from one turn's reveal.
///
/// The stream is strictly a **presentation** of content the server already
/// authorized to stream: `open` must have transitioned the turn to an opened
/// state, while the backend still refuses sealed or locked turns. The client
/// does not use [SynastryTurn.contentAccess] as a stream gate; that projection
/// remains presentation metadata for the reading screen.
@injectable
class SynastryReadingFlowBloc
    extends Bloc<SynastryReadingFlowEvent, SynastryReadingFlowState> {
  SynastryReadingFlowBloc(this._repository)
    : super(const SynastryReadingFlowState()) {
    on<SynastryReadingFlowOpenRequested>(_onOpenRequested);
    on<SynastryReadingFlowStreamEventReceived>(_onStreamEvent);
    on<SynastryReadingFlowStreamFailed>(_onStreamFailed);
    on<SynastryReadingFlowStreamEnded>(_onStreamEnded);
  }

  final ISynastryRepository _repository;

  /// Synchronous rapid-double-tap guard, mirroring the cubit this replaces: a
  /// guard read from `state` would race the second tap against the first
  /// one's in-flight emit; a plain field set before the first `await` cannot.
  bool _isOpening = false;

  StreamSubscription<SynastryStreamEvent>? _streamSubscription;

  /// Discriminates frames from a superseded subscription, since cancelling
  /// does not retract events already scheduled onto the event queue.
  var _streamVersion = 0;

  void _debugLog(String message) {
    if (kDebugMode) appTalker.debug('[Synastry Reading] $message');
  }

  /// Opens [turnId]. The backend is idempotent for an already-opened turn
  /// (`SynastryService.openTurn` neither spends anything nor errors on a
  /// repeat call), so this guard only avoids a second in-flight request from
  /// a double tap; it does not protect account state.
  Future<void> _onOpenRequested(
    SynastryReadingFlowOpenRequested event,
    Emitter<SynastryReadingFlowState> emit,
  ) async {
    _debugLog('open requested turnId=${event.turnId}');
    if (_isOpening) {
      _debugLog('open ignored: another open request is already in flight');
      return;
    }
    _isOpening = true;
    emit(state.copyWith(status: AppBlocStatus.loading, error: null));
    _debugLog('open state=loading turnId=${event.turnId}');

    try {
      _debugLog('calling POST /synastry/${event.turnId}/open');
      final turn = await _repository.openTurn(event.turnId);
      _debugLog(
        'open response turnId=${turn.id} status=${turn.status.name} '
        'contentAccess=${turn.contentAccess?.name} '
        'resultTextLength=${turn.resultText?.length ?? 0} '
        'hasStructuredResult=${turn.result != null}',
      );
      if (isClosed) {
        _debugLog('open response ignored: bloc is closed');
        return;
      }
      emit(
        state.copyWith(status: AppBlocStatus.success, turn: turn, error: null),
      );
      _debugLog('open state=success turnId=${turn.id}');
      _subscribeToNarrative(turn);
    } on AppFailure catch (error, stackTrace) {
      if (kDebugMode) {
        // The wire status/code are already logged by the repository's failure
        // guard; this only adds which turn was being opened.
        appTalker.error(
          '[Synastry Reading] open failed turnId=${event.turnId} '
          'reason=${error.reason.name}',
          error,
          stackTrace,
        );
      }
      if (isClosed) {
        _debugLog('open error ignored: bloc is closed');
        return;
      }
      emit(state.copyWith(status: AppBlocStatus.failure, error: error));
      _debugLog('open state=failure turnId=${event.turnId}');
    } finally {
      _isOpening = false;
      _debugLog('open request finished turnId=${event.turnId}');
    }
  }

  void _onStreamEvent(
    SynastryReadingFlowStreamEventReceived event,
    Emitter<SynastryReadingFlowState> emit,
  ) {
    final frame = event.event;
    // Out-of-order or replayed frames must not append text twice.
    if (frame.sequence <= state.lastSequence) {
      _debugLog(
        'frame ignored turnId=${frame.turnId} sequence=${frame.sequence} '
        'lastSequence=${state.lastSequence}',
      );
      return;
    }

    switch (frame) {
      case SynastryTextDeltaStreamEvent(:final content):
        _debugLog(
          'frame text_delta turnId=${frame.turnId} sequence=${frame.sequence} '
          'deltaLength=${content.length} '
          'totalLength=${state.streamedText.length + content.length}',
        );
        emit(
          state.copyWith(
            streamedText: state.streamedText + content,
            lastSequence: frame.sequence,
            streamStatus: SynastryStreamStatus.streaming,
          ),
        );
      case SynastryDoneStreamEvent():
        _debugLog(
          'frame done turnId=${frame.turnId} sequence=${frame.sequence}',
        );
        emit(
          state.copyWith(
            lastSequence: frame.sequence,
            streamStatus: SynastryStreamStatus.completed,
          ),
        );
      case SynastryErrorStreamEvent(:final code):
        _debugLog(
          'frame error turnId=${frame.turnId} sequence=${frame.sequence} '
          'code=$code',
        );
        emit(
          state.copyWith(
            lastSequence: frame.sequence,
            streamStatus: SynastryStreamStatus.failed,
          ),
        );
    }
  }

  /// A stream failure is not a reading failure: `turn.resultText` already
  /// holds the whole narrative, so the screen falls back to it rather than
  /// showing an error over content the user is entitled to.
  void _onStreamFailed(
    SynastryReadingFlowStreamFailed event,
    Emitter<SynastryReadingFlowState> emit,
  ) {
    _debugLog('stream state=failed');
    emit(state.copyWith(streamStatus: SynastryStreamStatus.failed));
  }

  void _onStreamEnded(
    SynastryReadingFlowStreamEnded event,
    Emitter<SynastryReadingFlowState> emit,
  ) {
    if (state.streamStatus != SynastryStreamStatus.streaming) {
      _debugLog(
        'stream ended ignored currentStatus=${state.streamStatus.name}',
      );
      return;
    }
    // Closed without a terminal frame — treat it as a drop, not a completion.
    _debugLog('stream ended without terminal frame; state=failed');
    emit(state.copyWith(streamStatus: SynastryStreamStatus.failed));
  }

  /// Subscribes to the narrative after an opened turn is returned.
  ///
  /// `contentAccess` is intentionally not consulted here: the opened turn's
  /// narrative stream is available regardless of how the screen later lays
  /// out its settled data. Lifecycle status remains the local guard so sealed,
  /// pending, failed, and locked turns do not start a stream.
  void _subscribeToNarrative(SynastryTurn turn) {
    if (turn.status != SynastryTurnStatus.answeredOpened) {
      _debugLog(
        'SSE skipped turnId=${turn.id} status=${turn.status.name} '
        'contentAccess=${turn.contentAccess?.name}',
      );
      return;
    }

    final version = ++_streamVersion;
    _streamSubscription?.cancel();
    _debugLog(
      'SSE subscribing turnId=${turn.id} after=${state.lastSequence} '
      'version=$version',
    );
    _streamSubscription = _repository
        .streamTurn(turn.id, after: state.lastSequence)
        .listen(
          (event) {
            if (version == _streamVersion && !isClosed) {
              _debugLog(
                'SSE event received turnId=${event.turnId} '
                'sequence=${event.sequence} version=$version',
              );
              add(SynastryReadingFlowEvent.streamEventReceived(event));
            } else {
              _debugLog(
                'SSE event ignored: stale subscription or closed bloc '
                'turnId=${event.turnId} sequence=${event.sequence} '
                'version=$version currentVersion=$_streamVersion',
              );
            }
          },
          onError: (Object error, StackTrace stackTrace) {
            if (version == _streamVersion && !isClosed) {
              if (kDebugMode) {
                appTalker.error(
                  '[Synastry Reading] SSE error turnId=${turn.id} '
                  'version=$version',
                  error,
                  stackTrace,
                );
              }
              add(const SynastryReadingFlowEvent.streamFailed());
            }
          },
          onDone: () {
            if (version == _streamVersion && !isClosed) {
              _debugLog('SSE onDone turnId=${turn.id} version=$version');
              add(const SynastryReadingFlowEvent.streamEnded());
            }
          },
          cancelOnError: false,
        );
  }

  @override
  Future<void> close() async {
    _debugLog('closing bloc; cancelling SSE subscription');
    _streamVersion++;
    await _streamSubscription?.cancel();
    _debugLog('bloc closed');
    return super.close();
  }
}
