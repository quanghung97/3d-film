// REQ-RECT-05 (question-count-bounds): the Q&A conversation runs the engine
// after at least MIN_QUESTIONS answers, and never forwards more than
// MAX_QUESTIONS follow-up turns.
export const MIN_QUESTIONS = 3;
export const MAX_QUESTIONS = 14;

// Case A padding: knownTime ± KNOWN_TIME_PADDING_HOURS (documented choice,
// docs/specs/planning/vedic-partner-architecture/2026-08-21-plan.md Task 4).
export const KNOWN_TIME_PADDING_HOURS = 2;

// REQ-RECT-002/REQ-RECT-04(Workflow): free-swap window length after apply,
// counted in the user's device timezone (User.timezone), not birth_data.timezone.
export const FREE_SWAP_WINDOW_DAYS = 2;

// SSE framing (mirrors tmp/backend_demo/src/chat/chat.controller.ts).
export const SSE_HEADERS = {
  'Content-Type': 'text/event-stream',
  'Cache-Control': 'no-cache',
  Connection: 'keep-alive',
  'X-Accel-Buffering': 'no',
} as const;
export const HEARTBEAT_INTERVAL_MS = 15_000;
