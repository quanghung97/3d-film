import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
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

  /// Opens [turnId]. The backend is idempotent for an already-opened turn
  /// (`SynastryService.openTurn` neither spends anything nor errors on a
  /// repeat call), so this guard only avoids a second in-flight request from
  /// a double tap; it does not protect account state.
  Future<void> _onOpenRequested(
    SynastryReadingFlowOpenRequested event,
    Emitter<SynastryReadingFlowState> emit,
  ) async {
    if (_isOpening) return;
    _isOpening = true;
    emit(state.copyWith(status: AppBlocStatus.loading, error: null));

    try {
      final turn = await _repository.openTurn(event.turnId);
      if (isClosed) return;
      emit(
        state.copyWith(status: AppBlocStatus.success, turn: turn, error: null),
      );
      _subscribeToNarrative(turn);
    } on ApiException catch (error) {
      if (isClosed) return;
      emit(state.copyWith(status: AppBlocStatus.failure, error: error));
    } finally {
      _isOpening = false;
    }
  }

  void _onStreamEvent(
    SynastryReadingFlowStreamEventReceived event,
    Emitter<SynastryReadingFlowState> emit,
  ) {
    final frame = event.event;
    // Out-of-order or replayed frames must not append text twice.
    if (frame.sequence <= state.lastSequence) return;

    switch (frame) {
      case SynastryTextDeltaStreamEvent(:final content):
        emit(
          state.copyWith(
            streamedText: state.streamedText + content,
            lastSequence: frame.sequence,
            streamStatus: SynastryStreamStatus.streaming,
          ),
        );
      case SynastryDoneStreamEvent():
        emit(
          state.copyWith(
            lastSequence: frame.sequence,
            streamStatus: SynastryStreamStatus.completed,
          ),
        );
      case SynastryErrorStreamEvent():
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
  ) => emit(state.copyWith(streamStatus: SynastryStreamStatus.failed));

  void _onStreamEnded(
    SynastryReadingFlowStreamEnded event,
    Emitter<SynastryReadingFlowState> emit,
  ) {
    if (state.streamStatus != SynastryStreamStatus.streaming) return;
    // Closed without a terminal frame — treat it as a drop, not a completion.
    emit(state.copyWith(streamStatus: SynastryStreamStatus.failed));
  }

  /// Subscribes to the narrative after an opened turn is returned.
  ///
  /// `contentAccess` is intentionally not consulted here: teaser projections
  /// may still have a narrative stream. Lifecycle status remains the local
  /// guard so sealed, pending, failed, and locked turns do not start a stream.
  void _subscribeToNarrative(SynastryTurn turn) {
    if (turn.status != SynastryTurnStatus.answeredOpened) return;

    final version = ++_streamVersion;
    _streamSubscription?.cancel();
    _streamSubscription = _repository
        .streamTurn(turn.id, after: state.lastSequence)
        .listen(
          (event) {
            if (version == _streamVersion && !isClosed) {
              add(SynastryReadingFlowEvent.streamEventReceived(event));
            }
          },
          onError: (Object _, StackTrace _) {
            if (version == _streamVersion && !isClosed) {
              add(const SynastryReadingFlowEvent.streamFailed());
            }
          },
          onDone: () {
            if (version == _streamVersion && !isClosed) {
              add(const SynastryReadingFlowEvent.streamEnded());
            }
          },
          cancelOnError: false,
        );
  }

  @override
  Future<void> close() async {
    _streamVersion++;
    await _streamSubscription?.cancel();
    return super.close();
  }
}
