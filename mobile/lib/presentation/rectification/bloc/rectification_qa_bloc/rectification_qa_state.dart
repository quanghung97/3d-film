part of 'rectification_qa_bloc.dart';

@freezed
abstract class RectificationQaState with _$RectificationQaState {
  const factory RectificationQaState({
    /// Empty until a session exists: adopted from the
    /// `RectificationSessionStartedTurnEvent` on the `sessionRequested`
    /// path, or supplied up front by `started` on a deep link.
    required String sessionId,

    /// First-load phase: loading the session's opening turn.
    @Default(AppBlocStatus.initial) AppBlocStatus status,

    /// One answer-turn round-trip phase, independent of [status] so a
    /// send failure never re-triggers the first-load loading UI.
    @Default(AppBlocStatus.initial) AppBlocStatus sendStatus,
    @Default(<RectificationMessage>[]) List<RectificationMessage> messages,
    @Default(<ProposedTime>[]) List<ProposedTime> proposedTimes,

    /// SRS `REQ-RECT-05`'s dynamic-turn counter, shown as `n/14` in the
    /// eyebrow row and bounded by [RectificationConstants.maxQuestions].
    @Default(0) int answeredCount,

    /// The apply confirm sheet's `REQ-RECT-02` round-trip phase, independent
    /// of [status]/[sendStatus] so it never re-triggers the first-load or
    /// per-turn loading UI.
    @Default(AppBlocStatus.initial) AppBlocStatus applyStatus,
    ApiException? error,
  }) = _RectificationQaState;
}

extension RectificationQaStateX on RectificationQaState {
  bool get isLoadingFirstTurn => status == AppBlocStatus.loading;
  bool get isSending => sendStatus == AppBlocStatus.loading;
  bool get hasResult => proposedTimes.isNotEmpty;

  /// SRS `REQ-RECT-05`: the dynamic Q&A field locks once the session has
  /// forwarded [RectificationConstants.maxQuestions] follow-up turns.
  bool get isComposerLocked =>
      answeredCount >= RectificationConstants.maxQuestions;

  /// The top (highest-confidence) candidate shown on the terminal result
  /// card; `null` until [hasResult].
  ProposedTime? get topProposedTime => proposedTimes.firstOrNull;
}
