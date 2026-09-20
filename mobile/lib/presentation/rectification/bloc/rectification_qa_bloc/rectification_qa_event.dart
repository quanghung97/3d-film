part of 'rectification_qa_bloc.dart';

@freezed
sealed class RectificationQaEvent with _$RectificationQaEvent {
  /// Screen mount: hydrates the session [RectificationScreeningBloc] already
  /// started, loading its opening turn and any prior turns.
  const factory RectificationQaEvent.started(String sessionId) =
      RectificationQaStarted;

  /// The composer's send action, submitting one answer turn.
  const factory RectificationQaEvent.answerSubmitted(String message) =
      RectificationQaAnswerSubmitted;

  /// The apply confirm sheet's Confirm action (`REQ-RECT-02`), applying
  /// [proposedTimeId] as the session's selected time.
  const factory RectificationQaEvent.applyRequested(String proposedTimeId) =
      RectificationQaApplyRequested;
}
