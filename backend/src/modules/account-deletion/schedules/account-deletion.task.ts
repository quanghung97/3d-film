import { Inject, Injectable } from '@nestjs/common';
import { Cron } from '@nestjs/schedule';
import { LockMode, QueryOrder } from '@mikro-orm/core';
import { EntityManager } from '@mikro-orm/postgresql';

import type { AppConfig } from '@/config/app.config';
import { AccountDeletionRequest } from '../entities/account-deletion-request.entity';
import { DeletionRequestState } from '../enums';
import {
  ACCOUNT_PURGE_JOB_TYPE,
  OUTBOX,
  type OutboxWriter,
} from '../interfaces';

/** A database deadline, not a 30-day queue delay, survives restarts and retries. */
@Injectable()
export class AccountDeletionTask {
  constructor(
    private readonly em: EntityManager,
    @Inject(OUTBOX) private readonly outbox: OutboxWriter,
    @Inject('APP_CONFIG') private readonly config: AppConfig,
  ) {}

  @Cron('*/5 * * * *')
  async dispatchDue(now: Date = new Date()): Promise<void> {
    if (!this.config.accountDeletion?.purgeEnabled) return;
    await this.em.fork().transactional(async (tx) => {
      const requests = await tx.find(
        AccountDeletionRequest,
        { state: DeletionRequestState.PENDING, restoreUntil: { $lte: now } },
        {
          limit: 100,
          orderBy: { restoreUntil: QueryOrder.ASC, id: QueryOrder.ASC },
          lockMode: LockMode.PESSIMISTIC_PARTIAL_WRITE,
        },
      );
      for (const request of requests) {
        request.state = DeletionRequestState.PURGING;
        this.outbox.enqueue(tx, ACCOUNT_PURGE_JOB_TYPE, {
          deletionRequestId: request.id,
        });
      }
      await tx.flush();
    });
  }
}
