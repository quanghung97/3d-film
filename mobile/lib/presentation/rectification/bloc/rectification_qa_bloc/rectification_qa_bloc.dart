import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/rectification/entities/proposed_time.dart';
import 'package:lifelight/domain/rectification/entities/rectification_message.dart';
import 'package:lifelight/domain/rectification/entities/rectification_turn_event.dart';
import 'package:lifelight/domain/rectification/i_rectification_repository.dart';
import 'package:lifelight/domain/rectification/rectification_constants.dart';

part 'rectification_qa_event.dart';
part 'rectification_qa_state.dart';
part 'rectification_qa_bloc.freezed.dart';

/// Owns Screen E3's Q&A-with-The-Priest conversation: hydrating the session
/// started by `RectificationScreeningBloc`, sending answer turns, and
/// tracking the SRS `REQ-RECT-05` question-count bound.
///
/// `@injectable` (factory), resolved at the route boundary via
/// `sl<RectificationQaBloc>()`, mirroring `RectificationScreeningBloc`.
@injectable
class RectificationQaBloc
    extends Bloc<RectificationQaEvent, RectificationQaState> {
  RectificationQaBloc(this._repository)
    : super(const RectificationQaState(sessionId: '')) {
    on<RectificationQaStarted>(_onStarted);
    on<RectificationQaAnswerSubmitted>(_onAnswerSubmitted);
    on<RectificationQaApplyRequested>(_onApplyRequested);
  }

  final IRectificationRepository _repository;

  /// Synchronous rapid-double-send guard.
  ///
  /// A guard read from `state` (e.g. `state.isSending`) races against
  /// flutter_bloc's default concurrent event dispatch: whether a second,
  /// near-simultaneous `answerSubmitted` event observes the first one's
  /// in-flight state before it resolves depends on how many microtask hops
  /// the first turn's stream needs to drain, which varies with how many
  /// events the repository yields. A plain synchronous field set as the
  /// first statement in the handler body has no such race — Dart cannot
  /// start a second event handler until the first suspends at its own
  /// `await`, by which point this field is already set.
  bool _isSendingAnswer = false;

  /// Synchronous rapid-double-confirm guard for [_onApplyRequested], same
  /// reasoning as [_isSendingAnswer].
  bool _isApplying = false;

  Future<void> _onStarted(
    RectificationQaStarted event,
    Emitter<RectificationQaState> emit,
  ) async {
    emit(
      state.copyWith(
        sessionId: event.sessionId,
        status: AppBlocStatus.loading,
        error: null,
      ),
    );

    try {
      final session = await _repository.loadCurrentSession();
      if (emit.isDone) return;

      if (session == null || session.id != event.sessionId) {
        emit(
          state.copyWith(
            status: AppBlocStatus.failure,
            error: ApiException.customError(
              errorMessage:
                  'Rectification session ${event.sessionId} not found',
            ),
          ),
        );
        return;
      }

      emit(
        state.copyWith(
          status: AppBlocStatus.success,
          messages: session.messages,
          proposedTimes: session.proposedTimes,
          answeredCount: session.questionCount,
        ),
      );
    } on ApiException catch (error) {
      if (emit.isDone) return;
      emit(state.copyWith(status: AppBlocStatus.failure, error: error));
    } catch (error, stackTrace) {
      if (emit.isDone) return;
      emit(
        state.copyWith(
          status: AppBlocStatus.failure,
          error: ApiException.error(error, stackTrace),
        ),
      );
    }
  }

  Future<void> _onAnswerSubmitted(
    RectificationQaAnswerSubmitted event,
    Emitter<RectificationQaState> emit,
  ) async {
    final message = event.message.trim();
    if (message.isEmpty) return;
    // Stops once the composer is locked or a result has already arrived
    // (nothing left to answer); see [_isSendingAnswer] for the
    // rapid-double-send guard.
    if (_isSendingAnswer || state.isComposerLocked || state.hasResult) return;
    _isSendingAnswer = true;

    final userMessage = RectificationMessage(
      id: 'local-user-${state.sessionId}-${state.answeredCount}',
      content: message,
      author: RectificationMessageAuthor.user,
      createdAt: DateTime.now(),
    );
    emit(
      state.copyWith(
        messages: [...state.messages, userMessage],
        answeredCount: state.answeredCount + 1,
        sendStatus: AppBlocStatus.loading,
        error: null,
      ),
    );

    try {
      await for (final turnEvent in _repository.sendAnswer(
        sessionId: state.sessionId,
        message: message,
      )) {
        if (emit.isDone) return;
        switch (turnEvent) {
          case RectificationMessageTurnEvent(:final message):
            emit(
              state.copyWith(
                messages: _upsertMessage(state.messages, message),
                sendStatus: AppBlocStatus.success,
              ),
            );
          case RectificationProposedTimesTurnEvent(:final proposedTimes):
            emit(
              state.copyWith(
                proposedTimes: proposedTimes,
                sendStatus: AppBlocStatus.success,
              ),
            );
          case RectificationSessionStartedTurnEvent():
            // Not yielded by `sendAnswer` (only `startSession` does).
            break;
        }
      }
    } on ApiException catch (error) {
      if (emit.isDone) return;
      emit(state.copyWith(sendStatus: AppBlocStatus.failure, error: error));
    } catch (error, stackTrace) {
      if (emit.isDone) return;
      emit(
        state.copyWith(
          sendStatus: AppBlocStatus.failure,
          error: ApiException.error(error, stackTrace),
        ),
      );
    } finally {
      _isSendingAnswer = false;
    }
  }

  /// Replaces the message sharing [message]'s id (a real streaming backend
  /// re-yields the same id across `text_delta` partials and the final
  /// frame), else appends. Without this, every partial stacks a new bubble
  /// for the same turn.
  List<RectificationMessage> _upsertMessage(
    List<RectificationMessage> messages,
    RectificationMessage message,
  ) {
    final index = messages.indexWhere((existing) => existing.id == message.id);
    if (index == -1) return [...messages, message];
    return [
      ...messages.sublist(0, index),
      message,
      ...messages.sublist(index + 1),
    ];
  }

  Future<void> _onApplyRequested(
    RectificationQaApplyRequested event,
    Emitter<RectificationQaState> emit,
  ) async {
    if (_isApplying) return;
    _isApplying = true;
    emit(state.copyWith(applyStatus: AppBlocStatus.loading, error: null));

    try {
      await _repository.apply(
        sessionId: state.sessionId,
        proposedTimeId: event.proposedTimeId,
      );
      if (emit.isDone) return;
      emit(state.copyWith(applyStatus: AppBlocStatus.success));
    } on ApiException catch (error) {
      if (emit.isDone) return;
      emit(state.copyWith(applyStatus: AppBlocStatus.failure, error: error));
    } catch (error, stackTrace) {
      if (emit.isDone) return;
      emit(
        state.copyWith(
          applyStatus: AppBlocStatus.failure,
          error: ApiException.error(error, stackTrace),
        ),
      );
    } finally {
      _isApplying = false;
    }
  }
}
