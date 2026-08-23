import { Inject, Injectable } from '@nestjs/common';
import type { JyotishClient } from 'public-vedic-sdk';
import type {
  ChatEvent,
  ChatRequest,
  CheckCuspRequest,
  CheckCuspResponse,
  CompatibilityNarrativeRequest,
  DeepDiveEvent,
  DeepDiveRequest,
  MuhurtaRequest,
  MuhurtaResponse,
  PersonaSummary,
  PersonalizedCalendarRequest,
  PersonalizedCalendarResponse,
  RectificationEvent,
  RectifyBirthTimeRequest,
} from 'public-vedic-sdk';

/** DI token for the constructed `JyotishClient` — bound in `VedicModule` from
 *  config, so `VedicGrpcClient` can be unit-tested by swapping the client via
 *  the DI token (same pattern as `S3_GET_SIGNED_URL` in the storage module). */
export const JYOTISH_CLIENT = Symbol('JYOTISH_CLIENT');

/**
 * Thin wrapper around `JyotishClient` (public-vedic-sdk) — the gRPC side of
 * the core-vedic partner integration (`InterpretationChatService`).
 *
 * Streaming RPCs are consumed server-side only (never passed through to a
 * browser via SSE), so a transport/auth failure is left to **throw** the
 * underlying `JyotishError` out of the `for await…of` loop rather than being
 * converted into a synthetic in-stream error event — callers wrap in
 * try/catch and map to SRV-001/AI-001 themselves.
 * See backend/docs/vedic-sdk-integration.md §4/§6.
 */
@Injectable()
export class VedicGrpcClient {
  constructor(@Inject(JYOTISH_CLIENT) private readonly client: JyotishClient) {}

  chat(request: ChatRequest): AsyncIterable<ChatEvent> {
    return this.client.chat(request);
  }

  rectifyBirthTime(
    request: RectifyBirthTimeRequest,
  ): AsyncIterable<RectificationEvent> {
    return this.client.rectifyBirthTime(request);
  }

  /** Stream a deep-dive (life-map) interpretation. Same throw-on-error
   *  contract as `chat` — a transport/auth failure surfaces as a `JyotishError`
   *  out of the `for await…of` loop, not a synthetic in-stream event. */
  deepDive(request: DeepDiveRequest): AsyncIterable<DeepDiveEvent> {
    return this.client.deepDive(request);
  }

  /** Stream a couple-compatibility narrative. Reuses `DeepDiveEvent`; same
   *  throw-on-error contract as `chat`/`deepDive`. Gated to a saved
   *  `compatibilityId` (gRPC-only — no REST narrative route exists). */
  compatibilityNarrative(
    request: CompatibilityNarrativeRequest,
  ): AsyncIterable<DeepDiveEvent> {
    return this.client.compatibilityNarrative(request);
  }

  /** Unary — returns the catalog of available personas (`PersonaSummary[]`).
   *  No request args; the engine serves the full catalog. */
  listPersonas(): Promise<PersonaSummary[]> {
    return this.client.listPersonas();
  }

  /** Unary — decides whether a given known birth time is ambiguous enough to
   *  warrant rectification QA. Returns `{ needsQa, ascSign, confidenceTier }`.
   *  Throws the underlying `JyotishError` on transport/auth failure. */
  checkCusp(request: CheckCuspRequest): Promise<CheckCuspResponse> {
    return this.client.checkCusp(request);
  }

  /**
   * Unary — LLM-free day-by-day personalized planet/timing facts for a date
   * range. Resolves the subject's latest chart from `customerId`, so the
   * caller only forwards the resolved id (never raw birth data). Same
   * throw-on-error contract as `checkCusp`: a transport/auth failure surfaces
   * as a `JyotishError`, propagated to the global filter as a scrubbed 500.
   */
  personalizedCalendar(
    request: PersonalizedCalendarRequest,
  ): Promise<PersonalizedCalendarResponse> {
    return this.client.personalizedCalendar(request);
  }

  /**
   * Unary — LLM-free good/bad timing windows for a single purpose/day
   * (`MuhurtaRequest.purpose` keys the engine's purpose matrix). Same
   * throw-on-error contract as `checkCusp`/`personalizedCalendar`.
   */
  muhurta(request: MuhurtaRequest): Promise<MuhurtaResponse> {
    return this.client.muhurta(request);
  }
}
