import { Injectable, Optional } from '@nestjs/common';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';

import { SqsJob } from '@common/sqs/decorators';
import { SqsJobHandler } from '@common/sqs/interfaces';

import { PurgeExecutorService } from '@/modules/account-deletion/services/purge-executor.service';

/** Relayed from the outbox. Carries the request id ONLY — never a userId. */
export type AccountPurgeCommand = { deletionRequestId: string };

/**
 * Durable SQS adapter for the permanent account purge.
 *
 * The payload deliberately carries only `deletionRequestId`: putting the userId
 * in a durable queue row would re-introduce the very identifier this job exists
 * to erase, and a terminal failure would copy it into `worker_failed_jobs`.
 *
 * No `unique: true`. The executor is idempotent by construction — a redelivery
 * against an already-purged request short-circuits, and each phase is its own
 * short transaction so an interrupted purge resumes rather than restarts.
 *
 * A missing or malformed payload is TERMINAL, not retryable: redriving it can
 * only fill the DLQ with a row about an account we are trying to erase.
 */
@Injectable()
@SqsJob({
  type: 'account-purge',
  queue: 'account-purge',
  tries: 3,
  backoff: [30, 120, 300],
  // Generous: the purge walks ~28 tables across many short transactions.
  timeout: 280,
})
export class AccountPurgeJob implements SqsJobHandler {
  constructor(
    private readonly executor: PurgeExecutorService,
    @Optional()
    @InjectPinoLogger(AccountPurgeJob.name)
    private readonly logger?: PinoLogger,
  ) {}

  async handle(payload: AccountPurgeCommand): Promise<void> {
    if (!payload?.deletionRequestId) {
      this.logger?.warn?.('account-purge: missing deletionRequestId');
      return;
    }
    await this.executor.purge(payload.deletionRequestId);
  }
}
