import { Injectable, Optional } from '@nestjs/common';
import { Cron } from '@nestjs/schedule';
import { EntityManager } from '@mikro-orm/postgresql';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';

import { AskMessage } from '../entities/ask-message.entity';
import { AskMessageRole, AskMessageStatus } from '../enums';
import {
  ASK_GENERATION_BATCH_SIZE,
  AskGenerationService,
} from '../services/ask-generation.service';

type ExpiredGeneration = { id: string; leaseUntil?: Date | null };

/**
 * Recovers worker leases that expired while a process was interrupted. Empty
 * generations are requeued within the service's retry budget; partial output
 * (or exhausted attempts) is finalized as FAILED and refunded exactly once.
 */
@Injectable()
export class AskGenerationReconcileTask {
  constructor(
    @InjectPinoLogger(AskGenerationReconcileTask.name)
    @Optional()
    private readonly logger: PinoLogger | undefined,
    private readonly em: EntityManager,
    private readonly generation: AskGenerationService,
  ) {}

  @Cron('*/15 * * * * *')
  async tick(): Promise<void> {
    const em = this.fork();
    const now = new Date();
    const rows = (await em.find(
      AskMessage,
      {
        role: AskMessageRole.ASSISTANT,
        status: AskMessageStatus.GENERATING,
        leaseUntil: { $lt: now },
      },
      {
        limit: ASK_GENERATION_BATCH_SIZE,
        orderBy: { leaseUntil: 'ASC', id: 'ASC' },
      },
    )) as unknown as ExpiredGeneration[];

    let requeued = 0;
    let failed = 0;
    for (const row of rows) {
      const result = await this.generation.reconcileExpired(row.id);
      if (result === 'requeued') requeued++;
      if (result === 'failed') failed++;
    }
    if (rows.length) {
      this.logger?.debug?.(
        `ask-generation-reconcile: inspected ${rows.length}; requeued ${requeued}; failed ${failed}`,
      );
    }
  }

  async handleReconciliation(): Promise<void> {
    return this.tick();
  }

  private fork(): EntityManager {
    const em = this.em as EntityManager & { fork?: () => EntityManager };
    return em.fork ? em.fork() : em;
  }
}
