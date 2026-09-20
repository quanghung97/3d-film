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

  /// True while a turn is in flight and the assistant has not produced any
  /// text for it yet — the window the dotted pending bubble fills.
  ///
  /// The last message being the user's own is what distinguishes "waiting"
  /// from "already streaming": the stream upserts one assistant message and
  /// keeps rewriting it, so from the first `text_delta` the real bubble is
  /// on screen and the placeholder must step aside.
  bool get isAwaitingAssistantTurn =>
      (isLoadingFirstTurn || isSending) &&
      messages.lastOrNull?.author != RectificationMessageAuthor.assistant;

  /// True once `POST /rectification/sessions` refused the turn on quota —
  /// under either of its two shapes. Neither can be retried on this session,
  /// so both lock the composer.
  bool get isQuotaRefused => isQuotaExhausted || isUpgradeRequired;

  /// `QUOTA-001`/402 — the caller subscribes but has spent this month's
  /// re-rectification allowance, so the turn succeeds again next month.
  ///
  /// The status carries as much meaning as the code here: the backend
  /// returns the very same `QUOTA-001` with 429 for [isUpgradeRequired],
  /// which needs the opposite message.
  bool get isQuotaExhausted =>
      error?.code == AppErrorCodeConstants.quotaExceeded &&
      error?.errorCode == AppStatusCodeConstants.paymentRequired;

  /// `QUOTA-001`/429 — the caller's tier allows no re-rectification at all
  /// (a hard limit of 0), so only a subscription unblocks it. Reached only
  /// on a 2nd+ session: every account's first one is free regardless.
  bool get isUpgradeRequired =>
      error?.code == AppErrorCodeConstants.quotaExceeded &&
      error?.errorCode == AppStatusCodeConstants.tooManyRequests;

  /// SRS `REQ-RECT-05`: the dynamic Q&A field locks once the session has
  /// forwarded [RectificationConstants.maxQuestions] follow-up turns.
  bool get isComposerLocked =>
      answeredCount >= RectificationConstants.maxQuestions;

  /// The top (highest-confidence) candidate shown on the terminal result
  /// card; `null` until [hasResult].
  ProposedTime? get topProposedTime => proposedTimes.firstOrNull;
}
