import 'reflect-metadata';

export const SQS_JOB_METADATA = 'SQS_JOB_METADATA';

export interface SqsPayloadSchema {
  safeParse(
    input: unknown,
  ):
    | { success: true; data: Record<string, unknown> }
    | { success: false; error: unknown };
}

/**
 * Metadata attached to a job class by @SqsJob.
 *
 * - `type`    — unique identifier used to route SQS messages to this handler.
 * - `queue`   — SQS queue name the job listens on (defaults to `type`).
 * - `tries`   — application-level max attempts before giving up. MUST be ≤
 *               the infra `RedrivePolicy.maxReceiveCount` (currently 3 in
 *               infra/localstack/init-sqs.sh) because actual retries are
 *               driven by SQS redrive, not the application layer.
 * - `backoff` — seconds to wait before the next retry. A single number is a
 *               flat delay; an array gives per-attempt (Laravel-style
 *               exponential) backoff, e.g. `[10, 30, 60]`. Enforced by the
 *               worker via ChangeMessageVisibility on a non-terminal failure.
 * - `timeout` — max seconds a single `handle()` may run before the worker
 *               stops awaiting it (treated as a transient failure → retry).
 *               REQUIRED: 0 (the field default) is rejected at boot by
 *               SqsBootstrap — an unbounded handler can outrun the visibility
 *               lease and be processed twice. Set it below the queue's
 *               VisibilityTimeout.
 * - `unique`  — when true, the worker holds a Postgres advisory lock keyed by
 *               `type` + the unique payload field(s) for the duration of
 *               `handle()`, so the same logical job never runs concurrently
 *               across instances (Laravel `WithoutOverlapping` / `ShouldBeUnique`).
 * - `uniqueBy`— payload field name(s) forming the uniqueness key. Defaults to
 *               the whole payload when omitted.
 */
export interface SqsJobMetadata {
  type: string;
  queue: string;
  /** Default: 3. Must be ≤ infra RedrivePolicy.maxReceiveCount (currently 3). */
  tries: number;
  /** Seconds. Flat (number) or per-attempt exponential (number[]). Default: 30. */
  backoff: number | number[];
  /** Seconds; stop awaiting handle() past this. REQUIRED (>0) — SqsBootstrap rejects 0. Field default: 0. */
  timeout: number;
  /** Serialize same-key runs across instances via advisory lock. Default: false. */
  unique: boolean;
  /** Payload field(s) forming the uniqueness key. Default: whole payload. */
  uniqueBy?: string[];
  /**
   * Payload field(s) forming the FIFO MessageGroupId, in order. Only used when the
   * job's resolved queue URL ends in `.fifo`; messages sharing a group are
   * processed strictly in order. Defaults to the job `type` (one global order)
   * when omitted on a FIFO queue.
   */
  fifoGroupBy?: string[];
  /** Validate and whitelist decoded payload before invoking the handler. */
  payloadSchema?: SqsPayloadSchema;
}

type SqsJobInput =
  | string
  | (Pick<SqsJobMetadata, 'type'> &
      Partial<
        Pick<
          SqsJobMetadata,
          | 'queue'
          | 'tries'
          | 'backoff'
          | 'timeout'
          | 'unique'
          | 'uniqueBy'
          | 'fifoGroupBy'
          | 'payloadSchema'
        >
      >);

/**
 * Marks a class as an SQS job handler.
 *
 * Dual-form support:
 *   - Legacy: `@SqsJob('notification')` — string shorthand; `queue` defaults to the type string.
 *   - Object:  `@SqsJob({ type: 'email', queue: 'email-queue', tries: 5, backoff: [10, 30, 60] })`.
 *
 * Omitted fields default to: queue=type, tries=3, backoff=30, timeout=0, unique=false.
 * The legacy string form is kept for backward compatibility, but because it
 * leaves timeout=0 — which SqsBootstrap now rejects — the object form with an
 * explicit `timeout` is required for any handler that must boot.
 */
export function SqsJob(input: SqsJobInput): ClassDecorator {
  const meta: SqsJobMetadata =
    typeof input === 'string'
      ? {
          type: input,
          queue: input,
          tries: 3,
          backoff: 30,
          timeout: 0,
          unique: false,
        }
      : {
          type: input.type,
          queue: input.queue ?? input.type,
          tries: input.tries ?? 3,
          backoff: input.backoff ?? 30,
          timeout: input.timeout ?? 0,
          unique: input.unique ?? false,
          uniqueBy: input.uniqueBy,
          fifoGroupBy: input.fifoGroupBy,
          payloadSchema: input.payloadSchema,
        };

  return (target) => {
    Reflect.defineMetadata(SQS_JOB_METADATA, meta, target);
  };
}

export function getSqsJobMetadata(
  // eslint-disable-next-line @typescript-eslint/no-unsafe-function-type -- decorator targets are Function (matches ClassDecorator/handler.constructor callers)
  target: Function,
): SqsJobMetadata | undefined {
  return Reflect.getMetadata(SQS_JOB_METADATA, target) as
    | SqsJobMetadata
    | undefined;
}
