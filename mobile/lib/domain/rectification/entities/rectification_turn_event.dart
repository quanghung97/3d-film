import 'proposed_time.dart';
import 'rectification_message.dart';

/// One event of a rectification turn's stream, mirroring the shape of the
/// backend's SSE-framed `RectificationEvent` oneof (`session_started` /
/// `status` / `text_delta` / `reasoning_delta` / `result` / `error` in
/// `public-vedic-sdk`'s `types.d.ts`), collapsed to what the UI actually
/// renders: an updating assistant [RectificationMessage] while streaming, and
/// a terminal set of [ProposedTime] candidates once the engine converges. A
/// stream failure is surfaced as a thrown [ApiException], not as an event —
/// see `IRectificationRepository`.
sealed class RectificationTurnEvent {
  const RectificationTurnEvent();
}

/// First event of a turn's stream, carrying the backend-issued session id
/// (mirrors the backend's `X-Rectification-Session-Id` response header /
/// `session_started` SSE frame). Callers keep this id to address every
/// subsequent [IRectificationRepository.sendAnswer] call.
final class RectificationSessionStartedTurnEvent
    extends RectificationTurnEvent {
  const RectificationSessionStartedTurnEvent(this.sessionId);

  final String sessionId;
}

/// The assistant message for this turn, updated as it streams in and once
/// more when it completes.
final class RectificationMessageTurnEvent extends RectificationTurnEvent {
  const RectificationMessageTurnEvent(this.message);

  final RectificationMessage message;
}

/// Terminal event: the engine converged on a final set of candidates.
final class RectificationProposedTimesTurnEvent extends RectificationTurnEvent {
  const RectificationProposedTimesTurnEvent(this.proposedTimes);

  final List<ProposedTime> proposedTimes;
}
