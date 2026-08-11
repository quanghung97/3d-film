/**
 * Public TypeScript shapes for the Jyotish interpretation chat gRPC contract.
 * Mirrors `interpretation-chat.proto` (see `sdk/proto/`) and the backend's
 * internal `ChatEvent` union field-for-field — kept in sync by convention,
 * not by import (this package must never depend on backend source).
 */

/** Public status labels streamed as coarse progress markers. */
export type ChatStatusLabel =
  | 'reading_chart'
  | 'preparing_context'
  | 'synthesizing'
  | 'completed'
  | 'model_thinking'
  | 'looking_up_details'
  | (string & {});

/** Public, sanitized error codes streamed on a terminal failure. */
export type ChatErrorCode =
  | 'INVALID_ARGUMENT'
  | 'SESSION_NOT_FOUND'
  | 'MODEL_UNAVAILABLE'
  | 'MODEL_FAILED'
  | 'INTERNAL';

export type ChatMode = 'vedic' | 'western';

/** Mirrors proto `response_length` — soft prompt hint only. */
export type ChatResponseLength = 'short' | 'medium' | 'long';

/**
 * Personal-agent voice selection — mirrors the backend's `PersonaId` union.
 * Unrecognized/empty values fall back to `digital-soulmate` server-side.
 */
export type PersonaId =
  | 'digital-soulmate'
  | 'classical-jyotishi'
  | 'practical-coach'
  | 'poetic-storyteller'
  | 'warm-friend'
  | 'beginner-friendly'
  | 'astro-mentor';

/** Mirrors proto `PersonaSummary` — one entry in the ListPersonas catalog. */
export interface PersonaSummary {
  id: string;
  label: string;
  description: string;
}

/** Mirrors proto `BirthData`. Required on first turn, optional on follow-up. */
export interface ChatBirthData {
  date: string;
  time: string;
  place: string;
  latitude?: number;
  longitude?: number;
  timezone?: string;
  gender: 'male' | 'female' | 'other';
  /** Only meaningful when gender is "other". */
  sexualOrientation?:
    | 'gay'
    | 'lesbian'
    | 'bisexual'
    | 'pansexual'
    | 'asexual'
    | 'other';
}

/** Mirrors proto `ChatRequest`. */
export interface ChatRequest {
  sessionId?: string;
  /** Required on first turn — resolves the subject's latest persisted chart.
   *  Omitted on a follow-up turn (the backend reuses the session's own birth
   *  info). */
  customerId?: string;
  message: string;
  mode?: ChatMode;
  language?: string;
  /** Soft prompt hint only; unrecognized/empty -> "long" server-side. */
  responseLength?: ChatResponseLength;
  /** Personal-agent voice; unrecognized/empty -> "digital-soulmate". */
  personaId?: PersonaId;
  /** Optional IANA tz — the subject's current-living timezone; falls back to
   *  the birth timezone when absent. Only read on a session's first turn. */
  currentTimezone?: string;
}

export interface ChatTokenUsage {
  prompt: number;
  completion: number;
  total: number;
}

/** Mirrors proto `UsageDetails`. */
export interface ChatTokenUsageDetails {
  promptTokens: number;
  completionTokens: number;
  totalTokens: number;
  cost: number;
  isByok: boolean;
  cachedTokens: number;
  reasoningTokens: number;
}

export interface SessionStartedEvent {
  sessionId: string;
}

export interface StatusEvent {
  label: ChatStatusLabel;
}

export interface TextDeltaEvent {
  content: string;
}

export interface ErrorEvent {
  code: ChatErrorCode;
  message: string;
}

export interface DoneEvent {
  sessionId: string;
  tokenUsage: ChatTokenUsage;
  usageDetails?: ChatTokenUsageDetails;
}

/** Mirrors proto `ChatEvent` oneof. */
export type ChatEvent =
  | { kind: 'session_started'; event: SessionStartedEvent }
  | { kind: 'status'; event: StatusEvent }
  | { kind: 'text_delta'; event: TextDeltaEvent }
  | { kind: 'reasoning_delta'; event: { content: string } }
  | { kind: 'error'; event: ErrorEvent }
  | { kind: 'done'; event: DoneEvent };

// --- Deep Dive event types ------------------------------------------------

/** Mirrors proto `DeepDiveRequest`. */
export interface DeepDiveRequest {
  sessionId?: string;
  /** Required on first turn — resolves the subject's latest persisted chart.
   *  Omitted on a follow-up turn. */
  customerId?: string;
  topic: string;
  mode?: ChatMode;
  language?: string;
  /** Personal-agent voice; unrecognized/empty -> "digital-soulmate". */
  personaId?: PersonaId;
  /** Optional IANA tz — same semantics as `ChatRequest.currentTimezone`. */
  currentTimezone?: string;
}

// --- Compatibility narrative ----------------------------------------------

/** Mirrors proto `CompatibilityNarrativeRequest`. The response reuses
 *  `DeepDiveEvent` (identical oneof shape), so no new event type is needed. */
export interface CompatibilityNarrativeRequest {
  /** Reuse a saved CoupleCompatibility (required). */
  compatibilityId: string;
  mode?: ChatMode;
  language?: string;
  /** Link to an existing customer (optional). */
  customerId?: string;
  /** Personal-agent voice; unrecognized/empty -> "digital-soulmate". */
  personaId?: PersonaId;
  /** When present, folds a condensed Dasha timeline summary into the narrative context. */
  windowPreset?: '3y' | '7y' | '1y';
}

// --- Daily muhurta guidance -----------------------------------------------

/** Mirrors proto `DailyGuidanceRequest`. The response reuses `DeepDiveEvent`. */
export interface DailyGuidanceRequest {
  /** Resolve the latest chart for this customer (required). */
  customerId: string;
  mode?: ChatMode;
  language?: string;
  /** Personal-agent voice; unrecognized/empty -> "digital-soulmate". */
  personaId?: PersonaId;
  /** Optional IANA tz — the subject's current-living timezone; falls back to
   *  the birth timezone when absent. Single-shot, always read fresh. */
  currentTimezone?: string;
}

// --- Mundane (Medini Jyotish) period reading -------------------------------

/** Mirrors proto `MundaneReadingRequest`. The response reuses `DeepDiveEvent`
 *  (identical oneof shape), so no new event type is needed. One-shot — no
 *  session_id (mirrors DailyGuidanceRequest/CompatibilityNarrativeRequest). */
export interface MundaneReadingRequest {
  /** ISO8601, local to `timezone`. */
  from: string;
  /** ISO8601, local to `timezone`. */
  to: string;
  /** IANA tz; server defaults to "UTC" when absent. */
  timezone?: string;
  mode?: ChatMode;
  /** Whitelisted mundane topic; server defaults to "overview" when absent. */
  topic?: string;
  /** Personal-agent voice; unrecognized/empty -> "digital-soulmate". */
  personaId?: PersonaId;
  /** Server defaults to "en" when absent. */
  language?: string;
}

// --- Persona catalog -------------------------------------------------------

/** Mirrors proto `ListPersonasResponse`. */
export interface ListPersonasResponse {
  personas: PersonaSummary[];
}

/** Mirrors proto `DeepDiveEvent` oneof. */
export type DeepDiveEvent =
  | { kind: 'session_started'; event: SessionStartedEvent }
  | { kind: 'status'; event: StatusEvent }
  | { kind: 'text_delta'; event: TextDeltaEvent }
  | { kind: 'reasoning_delta'; event: { content: string } }
  | { kind: 'error'; event: ErrorEvent }
  | { kind: 'done'; event: DoneEvent };

// --- Birth-time rectification event types ---------------------------------

/** Mirrors proto `TimeWindow`. */
export interface TimeWindow {
  /** HH:MM local. */
  start: string;
  /** HH:MM local. */
  end: string;
}

/** Mirrors proto `RectifyBirthTimeRequest`. */
export interface RectifyBirthTimeRequest {
  sessionId?: string;
  /** Required on the first turn of a session; omitted on a follow-up turn
   *  (the backend reuses the session's own birth info). */
  date?: string;
  /** Required on the first turn; omitted on a follow-up turn. */
  place?: string;
  latitude?: number;
  longitude?: number;
  timezone?: string;
  /** Required on the first turn; omitted on a follow-up turn. */
  gender?: 'male' | 'female' | 'other';
  /** Only meaningful when gender is "other". */
  sexualOrientation?:
    | 'gay'
    | 'lesbian'
    | 'bisexual'
    | 'pansexual'
    | 'asexual'
    | 'other';
  mode?: ChatMode;
  language?: string;
  /** Case A; mutually exclusive with estimatedWindow. */
  knownTime?: string;
  /** Case B; required when knownTime is empty. */
  estimatedWindow?: TimeWindow;
  /** Client's answer on a follow-up turn. */
  message?: string;
  /** Acting customer — persisted on the created session so admin stats can
   *  attribute rectification turns. Absent on follow-up turns (session reused). */
  customerId?: string;
}

export type ConfidenceTier = 'Very High' | 'High' | 'Moderate' | 'Low';

/** Mirrors proto `RectificationResultEvent` — terminal payload. */
export interface RectificationResultEvent {
  ascSign: string;
  narrowedWindow?: TimeWindow;
  confidenceTier: ConfidenceTier;
  remainingCandidateCount: number;
  rationale: string;
  truncated: boolean;
  /** "HH:MM:00" local, always present — the pada-resolved final pick. */
  finalTime: string;
  /** Vedic-mode only: winning ASC nakshatra pada, 1-4. */
  ascendantPada?: number;
  /** Western-mode only: winning ASC lunar-mansion quarter, 1-4. */
  ascendantQuarter?: number;
  /** Vedic-mode only: resolved nakshatra name for the winning pada. */
  ascendantNakshatra?: string;
  /** Western-mode only: resolved lunar-mansion English name for the winning quarter. */
  ascendantLunarMansion?: string;
  /** Deepest tier resolved: 'pada' (full), 'station' (pada defaulted), 'sign' (sign-only fallback). */
  ascendantResolutionPhase?: 'sign' | 'station' | 'pada';
}

/** Mirrors proto `RectificationEvent` oneof. */
export type RectificationEvent =
  | { kind: 'session_started'; event: SessionStartedEvent }
  | { kind: 'status'; event: StatusEvent }
  | { kind: 'text_delta'; event: TextDeltaEvent }
  | { kind: 'reasoning_delta'; event: { content: string } }
  | { kind: 'result'; event: RectificationResultEvent }
  | { kind: 'error'; event: ErrorEvent };

// --- Cusp check (LLM-free) --------------------------------------------------

/** Mirrors proto `CheckCuspRequest`. */
export interface CheckCuspRequest {
  date: string;
  place: string;
  latitude?: number;
  longitude?: number;
  timezone?: string;
  gender: 'male' | 'female' | 'other';
  /** Only meaningful when gender is "other". */
  sexualOrientation?:
    | 'gay'
    | 'lesbian'
    | 'bisexual'
    | 'pansexual'
    | 'asexual'
    | 'other';
  mode?: ChatMode;
  /** HH:MM:SS — required. */
  knownTime: string;
}

/** Mirrors proto `CheckCuspResponse`. */
export interface CheckCuspResponse {
  /** true = ambiguous, rectification recommended. */
  needsQa: boolean;
  /** Set when needsQa=false (resolved). */
  ascSign: string;
  /** "Very High" when needsQa=false; empty when needsQa=true. */
  confidenceTier: ConfidenceTier | '';
}
