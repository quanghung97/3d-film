import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/constants/app_error_code_constants.dart';
import 'package:lifelight/core/constants/app_status_code_constants.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/rectification/entities/proposed_time.dart';
import 'package:lifelight/domain/rectification/entities/rectification_message.dart';
import 'package:lifelight/domain/rectification/entities/rectification_turn_event.dart';
import 'package:lifelight/domain/rectification/i_rectification_repository.dart';
import 'package:lifelight/domain/rectification/rectification_constants.dart';
import 'package:lifelight/presentation/rectification/qa/rectification_qa_start_args.dart';

part 'rectification_qa_event.dart';
part 'rectification_qa_state.dart';
part 'rectification_qa_bloc.freezed.dart';

/// Owns Screen E3's Q&A-with-The-Priest conversation end to end.
@injectable
class RectificationQaBloc
    extends Bloc<RectificationQaEvent, RectificationQaState> {
  RectificationQaBloc(this._repository)
    : super(const RectificationQaState(sessionId: '')) {
    on<RectificationQaStarted>(_onStarted);
    on<RectificationQaSessionRequested>(_onSessionRequested);
    on<RectificationQaAnswerSubmitted>(_onAnswerSubmitted);
    on<RectificationQaAnswerRetryRequested>(_onAnswerRetryRequested);
    on<RectificationQaApplyRequested>(_onApplyRequested);
  }

  static const localScreeningSummaryId = 'local-screening-summary';
  static const localScreeningCaseNoteId = 'local-screening-case-note';
  static const localScreeningPeriodNoteId = 'local-screening-period-note';

  final IRectificationRepository _repository;

  /// Synchronous guard because flutter_bloc processes events concurrently
  /// by default.
  bool _isSendingAnswer = false;

  bool _isStartingSession = false;

  bool _isApplying = false;

  bool get _hasFailedUserMessage {
    return state.messages.any(
      (message) =>
          message.author == RectificationMessageAuthor.user &&
          message.deliveryStatus == MessageDeliveryStatus.failed,
    );
  }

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

  Future<void> _onSessionRequested(
    RectificationQaSessionRequested event,
    Emitter<RectificationQaState> emit,
  ) async {
    if (_isStartingSession) return;

    _isStartingSession = true;

    final args = event.args;

    emit(
      state.copyWith(
        messages: [..._localScreeningMessages(args)],
        status: AppBlocStatus.loading,
        error: null,
      ),
    );

    try {
      await for (final turnEvent in _repository.startSession(
        knownTime: args.knownTime,
        estimatedWindow: args.estimatedWindow,
      )) {
        if (emit.isDone) return;

        switch (turnEvent) {
          case RectificationSessionStartedTurnEvent(:final sessionId):
            emit(state.copyWith(sessionId: sessionId));

          case RectificationMessageTurnEvent(:final message):
            emit(
              state.copyWith(
                messages: _upsertMessage(state.messages, message),
                status: AppBlocStatus.success,
              ),
            );

          case RectificationProposedTimesTurnEvent(:final proposedTimes):
            emit(
              state.copyWith(
                proposedTimes: proposedTimes,
                status: AppBlocStatus.success,
              ),
            );
        }
      }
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
    } finally {
      if (!emit.isDone && state.status == AppBlocStatus.loading) {
        emit(state.copyWith(status: AppBlocStatus.success));
      }
      _isStartingSession = false;
    }
  }

  List<RectificationMessage> _localScreeningMessages(
    RectificationQaStartArgs args,
  ) {
    final createdAt = DateTime.now();

    RectificationMessage message(String id, String content) {
      return RectificationMessage(
        id: id,
        content: content,
        author: RectificationMessageAuthor.user,
        createdAt: createdAt,
      );
    }

    return [
      message(localScreeningSummaryId, args.summary),
      if (args.caseNote.trim().isNotEmpty)
        message(localScreeningCaseNoteId, args.caseNote.trim()),
      if (args.periodNote.trim().isNotEmpty)
        message(localScreeningPeriodNoteId, args.periodNote.trim()),
    ];
  }

  Future<void> _onAnswerSubmitted(
    RectificationQaAnswerSubmitted event,
    Emitter<RectificationQaState> emit,
  ) async {
    final content = event.message.trim();

    if (content.isEmpty) return;

    if (_isSendingAnswer ||
        _hasFailedUserMessage ||
        state.isComposerLocked ||
        state.hasResult) {
      return;
    }

    final createdAt = DateTime.now();

    final userMessage = RectificationMessage(
      id: 'local-user-${state.sessionId}-${createdAt.microsecondsSinceEpoch}',
      content: content,
      author: RectificationMessageAuthor.user,
      createdAt: createdAt,
      deliveryStatus: MessageDeliveryStatus.sending,
    );

    emit(
      state.copyWith(
        messages: [...state.messages, userMessage],
        sendStatus: AppBlocStatus.loading,
        error: null,
      ),
    );

    await _sendUserMessage(
      messageId: userMessage.id,
      content: userMessage.content,
      emit: emit,
    );
  }

  Future<void> _onAnswerRetryRequested(
    RectificationQaAnswerRetryRequested event,
    Emitter<RectificationQaState> emit,
  ) async {
    if (_isSendingAnswer || state.hasResult) return;

    final message = _findMessage(event.messageId);

    if (message == null) return;

    if (message.author != RectificationMessageAuthor.user ||
        message.deliveryStatus != MessageDeliveryStatus.failed) {
      return;
    }

    emit(
      state.copyWith(
        messages: _updateMessage(
          state.messages,
          message.id,
          (message) =>
              message.copyWith(deliveryStatus: MessageDeliveryStatus.sending),
        ),
        sendStatus: AppBlocStatus.loading,
        error: null,
      ),
    );

    await _sendUserMessage(
      messageId: message.id,
      content: message.content,
      emit: emit,
    );
  }

  Future<void> _sendUserMessage({
    required String messageId,
    required String content,
    required Emitter<RectificationQaState> emit,
  }) async {
    if (_isSendingAnswer) return;

    _isSendingAnswer = true;

    var accepted = false;

    try {
      await for (final turnEvent in _repository.sendAnswer(
        sessionId: state.sessionId,
        message: content,
      )) {
        if (emit.isDone) return;

        if (turnEvent is RectificationSessionStartedTurnEvent) {
          if (accepted) continue;
          accepted = true;
          emit(
            state.copyWith(
              messages: _updateMessage(
                state.messages,
                messageId,
                (message) => message.copyWith(
                  deliveryStatus: MessageDeliveryStatus.sent,
                ),
              ),
              answeredCount: state.answeredCount + 1,
              error: null,
            ),
          );
          continue;
        }

        if (!accepted) {
          accepted = true;
          emit(
            state.copyWith(
              messages: _updateMessage(
                state.messages,
                messageId,
                (message) => message.copyWith(
                  deliveryStatus: MessageDeliveryStatus.sent,
                ),
              ),
              answeredCount: state.answeredCount + 1,
              error: null,
            ),
          );
        }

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
            // The response header was handled above.
            break;
        }
      }
    } on ApiException catch (error) {
      if (emit.isDone) return;

      _emitSendFailure(
        messageId: messageId,
        accepted: accepted,
        error: error,
        emit: emit,
      );
    } catch (error, stackTrace) {
      if (emit.isDone) return;

      _emitSendFailure(
        messageId: messageId,
        accepted: accepted,
        error: ApiException.error(error, stackTrace),
        emit: emit,
      );
    } finally {
      if (!emit.isDone && state.sendStatus == AppBlocStatus.loading) {
        emit(state.copyWith(sendStatus: AppBlocStatus.success));
      }
      _isSendingAnswer = false;
    }
  }

  void _emitSendFailure({
    required String messageId,
    required bool accepted,
    required ApiException error,
    required Emitter<RectificationQaState> emit,
  }) {
    emit(
      state.copyWith(
        messages: accepted
            ? state.messages
            : _updateMessage(
                state.messages,
                messageId,
                (message) => message.copyWith(
                  deliveryStatus: MessageDeliveryStatus.failed,
                ),
              ),
        sendStatus: AppBlocStatus.failure,
        error: error,
      ),
    );
  }

  RectificationMessage? _findMessage(String messageId) {
    for (final message in state.messages) {
      if (message.id == messageId) {
        return message;
      }
    }

    return null;
  }

  List<RectificationMessage> _updateMessage(
    List<RectificationMessage> messages,
    String messageId,
    RectificationMessage Function(RectificationMessage message) update,
  ) {
    return [
      for (final message in messages)
        if (message.id == messageId) update(message) else message,
    ];
  }

  /// Replaces a backend message sharing [message]'s stable id, otherwise
  /// appends it.
  List<RectificationMessage> _upsertMessage(
    List<RectificationMessage> messages,
    RectificationMessage message,
  ) {
    final index = messages.indexWhere((existing) => existing.id == message.id);

    if (index == -1) {
      return [...messages, message];
    }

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
