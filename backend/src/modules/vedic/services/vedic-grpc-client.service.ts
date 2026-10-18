import { Inject, Injectable } from '@nestjs/common';
import type { JyotishClient } from 'public-vedic-sdk';
import type { AppConfig } from '../../../config/app.config';
import type {
  JyotishCallOptions,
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

function rejectionError(reason: unknown): Error {
  return reason instanceof Error ? reason : new Error(String(reason));
}

/** The per-call unary deadline or streaming idle deadline expired. */
export class VedicGrpcTimeoutError extends Error {
  constructor(timeoutMs: number) {
    super(`core-vedic gRPC call timed out after ${timeoutMs}ms`);
    this.name = 'VedicGrpcTimeoutError';
  }
}

/** Core RPC wrapper: native cancellation plus bounded unary/stream idle waits. */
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

  chat(
    request: ChatRequest,
    options: JyotishCallOptions = {},
  ): AsyncIterable<ChatEvent> {
    return this.withStreamIdleTimeout(
      (callOptions) => this.client.chat(request, callOptions),
      options,
    );
  }

  rectifyBirthTime(
    request: RectifyBirthTimeRequest,
    options: JyotishCallOptions = {},
  ): AsyncIterable<RectificationEvent> {
    return this.withStreamIdleTimeout(
      (callOptions) => this.client.rectifyBirthTime(request, callOptions),
      options,
    );
  }

  /** Stream a deep-dive (life-map) interpretation. Same throw-on-error
   *  contract as `chat` — a transport/auth failure surfaces as a `JyotishError`
   *  out of the `for await…of` loop, not a synthetic in-stream event. */
  deepDive(
    request: DeepDiveRequest,
    options: JyotishCallOptions = {},
  ): AsyncIterable<DeepDiveEvent> {
    return this.withStreamIdleTimeout(
      (callOptions) => this.client.deepDive(request, callOptions),
      options,
    );
  }

  /** Stream a couple-compatibility narrative. Reuses `DeepDiveEvent`; same
   *  throw-on-error contract as `chat`/`deepDive`. Gated to a saved
   *  `compatibilityId` (gRPC-only — no REST narrative route exists). */
  compatibilityNarrative(
    request: CompatibilityNarrativeRequest,
    options: JyotishCallOptions = {},
  ): AsyncIterable<DeepDiveEvent> {
    return this.withStreamIdleTimeout(
      (callOptions) => this.client.compatibilityNarrative(request, callOptions),
      options,
    );
  }

  /** Unary — returns the catalog of available personas (`PersonaSummary[]`).
   *  No request args; the engine serves the full catalog. */
  listPersonas(options: JyotishCallOptions = {}): Promise<PersonaSummary[]> {
    return this.withUnaryTimeout(
      (callOptions) => this.client.listPersonas(callOptions),
      options,
    );
  }

  /** Unary — decides whether a given known birth time is ambiguous enough to
   *  warrant rectification QA. Returns `{ needsQa, ascSign, confidenceTier }`.
   *  Throws the underlying `JyotishError` on transport/auth failure. */
  checkCusp(
    request: CheckCuspRequest,
    options: JyotishCallOptions = {},
  ): Promise<CheckCuspResponse> {
    return this.withUnaryTimeout(
      (callOptions) => this.client.checkCusp(request, callOptions),
      options,
    );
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
    options: JyotishCallOptions = {},
  ): Promise<PersonalizedCalendarResponse> {
    return this.withUnaryTimeout(
      (callOptions) => this.client.personalizedCalendar(request, callOptions),
      options,
    );
  }

  /**
   * Unary — LLM-free page of the chart's upcoming transit cards (planet
   * ingresses + transit-transit aspects). The cursor is request-bound: a
   * continuation must repeat `customerId`/`chartId`/`mode`/`horizonDays`/
   * `currentTimezone` exactly. Same throw-on-error contract as `checkCusp`.
   */
  upcomingTransits(
    request: UpcomingTransitsRequest,
    options: JyotishCallOptions = {},
  ): Promise<UpcomingTransitsResponse> {
    return this.withUnaryTimeout(
      (callOptions) => this.client.upcomingTransits(request, callOptions),
      options,
    );
  }

  /**
   * Unary — LLM-free good/bad timing windows for a single purpose/day
   * (`MuhurtaRequest.purpose` keys the engine's purpose matrix). Same
   * throw-on-error contract as `checkCusp`/`personalizedCalendar`.
   */
  muhurta(
    request: MuhurtaRequest,
    options: JyotishCallOptions = {},
  ): Promise<MuhurtaResponse> {
    return this.withUnaryTimeout(
      (callOptions) => this.client.muhurta(request, callOptions),
      options,
    );
  }

  private withUnaryTimeout<T>(
    start: (options: JyotishCallOptions) => Promise<T>,
    options: JyotishCallOptions,
  ): Promise<T> {
    const controller = new AbortController();
    const relayAbort = () => controller.abort(options.signal?.reason);
    options.signal?.addEventListener('abort', relayAbort, { once: true });
    if (options.signal?.aborted) relayAbort();
    const timeout = new VedicGrpcTimeoutError(this.unaryTimeoutMs);
    const configuredDeadline = Date.now() + this.unaryTimeoutMs;
    const requestedDeadline =
      options.deadline instanceof Date
        ? options.deadline.getTime()
        : (options.deadline ?? Infinity);
    const deadline = new Date(Math.min(configuredDeadline, requestedDeadline));
    let timer: ReturnType<typeof setTimeout> | undefined;
    let abort: () => void;
    return new Promise<T>((resolve, reject) => {
      abort = () => reject(rejectionError(controller.signal.reason));
      controller.signal.addEventListener('abort', abort, { once: true });
      if (controller.signal.aborted) {
        abort();
        return;
      }
      timer = setTimeout(
        () => controller.abort(timeout),
        Math.max(0, deadline.getTime() - Date.now()),
      );
      try {
        start({ signal: controller.signal, deadline }).then(
          resolve,
          (error: unknown) => {
            // Native gRPC can report its deadline before the JS timer runs.
            if ((error as { code?: number })?.code === 4) reject(timeout);
            else
              reject(
                rejectionError(
                  controller.signal.aborted ? controller.signal.reason : error,
                ),
              );
          },
        );
      } catch (error) {
        reject(rejectionError(error));
      }
    }).finally(() => {
      if (timer) clearTimeout(timer);
      options.signal?.removeEventListener('abort', relayAbort);
      controller.signal.removeEventListener('abort', abort!);
    });
  }

  private withStreamIdleTimeout<T>(
    start: (options: JyotishCallOptions) => AsyncIterable<T>,
    options: JyotishCallOptions,
  ): AsyncIterable<T> {
    const idleMs = this.streamIdleTimeoutMs;
    return {
      [Symbol.asyncIterator]() {
        const controller = new AbortController();
        const relayAbort = () => controller.abort(options.signal?.reason);
        options.signal?.addEventListener('abort', relayAbort, { once: true });
        if (options.signal?.aborted) relayAbort();
        let iterator: AsyncIterator<T> | undefined;
        let ended = false;
        let returned = false;
        let sourceClosed = false;
        const cleanup = () =>
          options.signal?.removeEventListener('abort', relayAbort);
        const close = (reason?: unknown) => {
          ended = true;
          controller.abort(reason);
          cleanup();
          if (!sourceClosed && iterator?.return) {
            sourceClosed = true;
            // The SDK cancels synchronously; a legacy iterator may be stuck in
            // next(). Teardown must never wait for that orphaned operation.
            void Promise.resolve(iterator.return()).catch(() => undefined);
          }
        };
        return {
          async next(): Promise<IteratorResult<T>> {
            if (ended) return { value: undefined, done: true };
            let timer: ReturnType<typeof setTimeout> | undefined;
            let onAbort: () => void;
            try {
              controller.signal.throwIfAborted();
              iterator ??= start({ ...options, signal: controller.signal })[
                Symbol.asyncIterator
              ]();
              const aborted = new Promise<never>((_, reject) => {
                onAbort = () =>
                  reject(rejectionError(controller.signal.reason));
                controller.signal.addEventListener('abort', onAbort, {
                  once: true,
                });
                if (controller.signal.aborted) onAbort();
              });
              timer = setTimeout(
                () => controller.abort(new VedicGrpcTimeoutError(idleMs)),
                idleMs,
              );
              const result = await Promise.race([iterator.next(), aborted]);
              if (returned) return { value: undefined, done: true };
              controller.signal.throwIfAborted();
              if (result.done) {
                ended = true;
                cleanup();
              }
              return result;
            } catch (error) {
              if (returned) return { value: undefined, done: true };
              const cause = controller.signal.aborted
                ? controller.signal.reason
                : error;
              close(cause);
              throw cause;
            } finally {
              if (timer) clearTimeout(timer);
              controller.signal.removeEventListener('abort', onAbort!);
            }
          },
          async return(): Promise<IteratorResult<T>> {
            returned = true;
            close();
            return { value: undefined, done: true };
          },
          async throw(error: unknown): Promise<IteratorResult<T>> {
            returned = true;
            close(error);
            throw error;
          },
        };
      },
    };
  }
}
