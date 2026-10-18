/**
 * Structural type used by the registry. Every @SqsJob handler must satisfy this.
 *
 * A handler is a plain DI-managed service: Nest injects its deps, and the worker
 * calls `handle(payload)` with the decoded message payload. The payload is passed
 * as an argument — a handler never carries it as instance state. Dispatch is done
 * by `type + payload` via `JobDispatcher.dispatch(type, payload)`.
 *
 * A handler may narrow the payload type on its own `handle` signature (e.g.
 * `handle(payload: { notificationId: string })`); the `Record<string, unknown>`
 * here is the erased shape the worker calls through.
 */
export interface SqsJobExecutionContext {
  /** Aborted before a timed-out delivery is released for retry. */
  signal: AbortSignal;
}

export interface SqsJobHandler {
  /** Process the job payload. Throw to trigger SQS retry (visibility timeout → DLQ). */
  handle(
    payload: Record<string, unknown>,
    context?: SqsJobExecutionContext,
  ): Promise<void>;
}
