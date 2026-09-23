part of 'rectification_qa_bloc.dart';

@freezed
sealed class RectificationQaEvent with _$RectificationQaEvent {
  /// Screen mount for an already-started session (deep link / return
  /// visit): hydrates it, loading its opening turn and any prior turns.
  const factory RectificationQaEvent.started(String sessionId) =
      RectificationQaStarted;

  /// Screen mount coming forward from screening, before a session exists:
  /// renders the user's screening recap immediately, then starts the
  /// session and streams The Priest's opening turn into the same history.
  const factory RectificationQaEvent.sessionRequested(
    RectificationQaStartArgs args,
  ) = RectificationQaSessionRequested;

  /// The composer's send action, submitting one answer turn.
  const factory RectificationQaEvent.answerSubmitted(String message) =
      RectificationQaAnswerSubmitted;

  /// The apply confirm sheet's Confirm action (`REQ-RECT-02`), applying
  /// [proposedTimeId] as the session's selected time.
  const factory RectificationQaEvent.applyRequested(String proposedTimeId) =
      RectificationQaApplyRequested;

  /// The retry action for a failed answer turn.
  const factory RectificationQaEvent.answerRetryRequested(String messageId) =
      RectificationQaAnswerRetryRequested;
}
