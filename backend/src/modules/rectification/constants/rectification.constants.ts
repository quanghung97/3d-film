// REQ-RECT-05 (question-count-bounds): the Q&A conversation never forwards
// more than MAX_QUESTIONS follow-up turns to the engine.
export const MAX_QUESTIONS = 14;

// Synthetic SSE error frame for the dual-failure-channel paths (a thrown
// `JyotishError` in `runTurn`, and a mid-stream throw surfaced by the
// controller's `streamWithHeartbeat`). 'INTERNAL' is the SDK's `ChatErrorCode`
// value (NOT an i18n lookup key — see docs/vedic-sdk-integration.md §4/§6), so
// both failure channels emit an identical frame from a single source.
import type { RectificationEvent } from 'public-vedic-sdk';

export const SYNTHETIC_INTERNAL_ERROR_EVENT: RectificationEvent = {
  kind: 'error',
  event: { code: 'INTERNAL', message: 'SRV-001' },
};

// HIGH-05: same dual-failure-channel shape as SYNTHETIC_INTERNAL_ERROR_EVENT,
// but for a transient engine outage (`JyotishModelError`, mapped by the SDK
// from gRPC UNAVAILABLE) — retry-able, so the session must NOT be abandoned.
// 'MODEL_UNAVAILABLE' is a valid ChatErrorCode value in the SDK's own types.
export const SYNTHETIC_MODEL_UNAVAILABLE_EVENT: RectificationEvent = {
  kind: 'error',
  event: { code: 'MODEL_UNAVAILABLE', message: 'AI-001' },
};

// Case A padding: knownTime ± KNOWN_TIME_PADDING_HOURS (documented choice,
// docs/specs/planning/vedic-partner-architecture/2026-08-21-plan.md Task 4).
export const KNOWN_TIME_PADDING_HOURS = 2;

// REQ-RECT-002/REQ-RECT-04(Workflow): free-swap window length after apply,
// counted in the user's device timezone (User.timezone), not birth_data.timezone.
export const FREE_SWAP_WINDOW_DAYS = 2;

// Temporary product policy: re-rectification is unrestricted in every
// environment. This JSON-safe value keeps the existing numeric mobile
// contract positive without adding a new wire field.
export const TEMPORARILY_UNLIMITED_RE_RECTIFICATION_QUOTA =
  Number.MAX_SAFE_INTEGER;

// core-vedic's `ConfidenceTier` is the only confidence signal the engine
// emits (no numeric score — see `node_modules/public-vedic-sdk/dist/types.d.ts`).
// `confidenceScore` is a backend-derived PRESENTATION CONVENTION, not an
// engine measurement — replace this mapping if core-vedic ever exposes a
// real numeric score.
export const CONFIDENCE_SCORE_BY_TIER: Record<
  'Very High' | 'High' | 'Moderate' | 'Low',
  number
> = {
  'Very High': 90,
  High: 65,
  Moderate: 42,
  Low: 20,
};

// SSE framing (mirrors tmp/backend_demo/src/chat/chat.controller.ts).
export const SSE_HEADERS = {
  'Content-Type': 'text/event-stream',
  'Cache-Control': 'no-cache',
  Connection: 'keep-alive',
  'X-Accel-Buffering': 'no',
} as const;
export const HEARTBEAT_INTERVAL_MS = 15_000;
