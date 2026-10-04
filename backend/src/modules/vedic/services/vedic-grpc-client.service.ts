import { Inject, Injectable } from '@nestjs/common';
import type { JyotishClient } from 'public-vedic-sdk';
import type { AppConfig } from '../../../config/app.config';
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
  UpcomingTransitsRequest,
  UpcomingTransitsResponse,
} from 'public-vedic-sdk';

/** DI token for the constructed `JyotishClient` — bound in `VedicModule` from
 *  config, so `VedicGrpcClient` can be unit-tested by swapping the client via
 *  the DI token (same pattern as `S3_GET_SIGNED_URL` in the storage module). */
export const JYOTISH_CLIENT = Symbol('JYOTISH_CLIENT');

/**
 * HIGH-25: thrown by `VedicGrpcClient` when a call exceeds its configured
 * deadline. `public-vedic-sdk`'s `JyotishClient` exposes no per-call
 * options/deadline parameter (confirmed against its `.d.ts` — neither the
 * unary methods nor `JyotishClientOptions` accept one), so this is an
 * application-level timeout, not a native gRPC deadline. Every existing
 * catch site around these calls (`life-map.service.ts`'s `generateDeepDive`,
 * `rectification.service.ts`'s `runTurn`) already treats an arbitrary thrown
 * error the same as a `JyotishError` transport failure, so no new call-site
 * handling is required.
 */
export class VedicGrpcTimeoutError extends Error {
  constructor(timeoutMs: number) {
    super(`core-vedic gRPC call timed out after ${timeoutMs}ms`);
    this.name = 'VedicGrpcTimeoutError';
  }
}

/**
 * Thin wrapper around `JyotishClient` (public-vedic-sdk) — the gRPC side of
 * the core-vedic partner integration (`InterpretationChatService`).
 *
 * Streaming RPCs remain consumed server-side; feature controllers may relay
 * sanitized text deltas through their own SSE contracts. A transport/auth
 * failure is left to **throw** the underlying `JyotishError` out of the
 * `for await…of` loop rather than being converted into a synthetic engine
 * event — callers wrap in try/catch and map to SRV-001/AI-001 themselves.
 * See backend/docs/vedic-sdk-integration.md §4/§6.
 *
 * HIGH-25 (report2.md §5.11): every call made on a synchronous request path
 * now carries an explicit application-level deadline. Unary calls race a
 * plain timer (`withUnaryTimeout`) — a flat deadline is safe since none of
 * them are LLM generation. Streaming calls use an IDLE timeout instead
 * (`withStreamIdleTimeout`, reset on every yielded event) rather than a
 * total-duration cap, so a legitimately long narrative generation is not cut
 * off — only a stalled/hung connection (no events at all within the window)
 * trips it.
 */
@Injectable()
export class VedicGrpcClient {
  private readonly unaryTimeoutMs: number;
  private readonly streamIdleTimeoutMs: number;

  constructor(
    @Inject(JYOTISH_CLIENT) private readonly client: JyotishClient,
    @Inject('APP_CONFIG') config: AppConfig,
  ) {
    this.unaryTimeoutMs = config.vedic.grpcUnaryTimeoutMs;
    this.streamIdleTimeoutMs = config.vedic.grpcStreamIdleTimeoutMs;
  }

  chat(request: ChatRequest): AsyncIterable<ChatEvent> {
    return this.withStreamIdleTimeout(this.client.chat(request));
  }

  rectifyBirthTime(
    request: RectifyBirthTimeRequest,
  ): AsyncIterable<RectificationEvent> {
    return this.withStreamIdleTimeout(this.client.rectifyBirthTime(request));
  }

  /** Stream a deep-dive (life-map) interpretation. Same throw-on-error
   *  contract as `chat` — a transport/auth failure surfaces as a `JyotishError`
   *  out of the `for await…of` loop, not a synthetic in-stream event. */
  deepDive(request: DeepDiveRequest): AsyncIterable<DeepDiveEvent> {
    return this.withStreamIdleTimeout(this.client.deepDive(request));
  }

  /** Stream a couple-compatibility narrative. Reuses `DeepDiveEvent`; same
   *  throw-on-error contract as `chat`/`deepDive`. Gated to a saved
   *  `compatibilityId` (gRPC-only — no REST narrative route exists). */
  compatibilityNarrative(
    request: CompatibilityNarrativeRequest,
  ): AsyncIterable<DeepDiveEvent> {
    return this.withStreamIdleTimeout(
      this.client.compatibilityNarrative(request),
    );
  }

  /** Unary — returns the catalog of available personas (`PersonaSummary[]`).
   *  No request args; the engine serves the full catalog. */
  listPersonas(): Promise<PersonaSummary[]> {
    return this.withUnaryTimeout(this.client.listPersonas());
  }

  /** Unary — decides whether a given known birth time is ambiguous enough to
   *  warrant rectification QA. Returns `{ needsQa, ascSign, confidenceTier }`.
   *  Throws the underlying `JyotishError` on transport/auth failure. */
  checkCusp(request: CheckCuspRequest): Promise<CheckCuspResponse> {
    return this.withUnaryTimeout(this.client.checkCusp(request));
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
    return this.withUnaryTimeout(this.client.personalizedCalendar(request));
  }

  /**
   * Unary — LLM-free page of the chart's upcoming transit cards (planet
   * ingresses + transit-transit aspects). The cursor is request-bound: a
   * continuation must repeat `customerId`/`chartId`/`mode`/`horizonDays`/
   * `currentTimezone` exactly. Same throw-on-error contract as `checkCusp`.
   */
  upcomingTransits(
    request: UpcomingTransitsRequest,
  ): Promise<UpcomingTransitsResponse> {
    return this.withUnaryTimeout(this.client.upcomingTransits(request));
  }

  /**
   * Unary — LLM-free good/bad timing windows for a single purpose/day
   * (`MuhurtaRequest.purpose` keys the engine's purpose matrix). Same
   * throw-on-error contract as `checkCusp`/`personalizedCalendar`.
   */
  muhurta(request: MuhurtaRequest): Promise<MuhurtaResponse> {
    return this.withUnaryTimeout(this.client.muhurta(request));
  }

  /** Races a unary call against a flat deadline; rejects with
   *  `VedicGrpcTimeoutError` if the call hasn't settled in time. */
  private withUnaryTimeout<T>(promise: Promise<T>): Promise<T> {
    let timer: ReturnType<typeof setTimeout>;
    const timeout = new Promise<never>((_, reject) => {
      timer = setTimeout(
        () => reject(new VedicGrpcTimeoutError(this.unaryTimeoutMs)),
        this.unaryTimeoutMs,
      );
    });
    return Promise.race([promise, timeout]).finally(() => clearTimeout(timer));
  }

  /** Wraps a streaming call so each `next()` is raced against an IDLE
   *  timeout — the timer resets after every yielded event, so only a
   *  connection that stalls (no event at all within the window) times out. */
  private withStreamIdleTimeout<T>(source: AsyncIterable<T>): AsyncIterable<T> {
    const idleMs = this.streamIdleTimeoutMs;
    return {
      [Symbol.asyncIterator]() {
        const it = source[Symbol.asyncIterator]();
        return {
          async next(): Promise<IteratorResult<T>> {
            let timer: ReturnType<typeof setTimeout>;
            const timeout = new Promise<never>((_, reject) => {
              timer = setTimeout(
                () => reject(new VedicGrpcTimeoutError(idleMs)),
                idleMs,
              );
            });
            try {
              return await Promise.race([it.next(), timeout]);
            } finally {
              clearTimeout(timer!);
            }
          },
        };
      },
    };
  }
}
