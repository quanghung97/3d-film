import { Injectable, Optional } from '@nestjs/common';
import { Cron } from '@nestjs/schedule';
import { EntityManager } from '@mikro-orm/postgresql';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';

import { Message } from '../entities/message.entity';
import { MessageRole, MessageStatus } from '../enums';
import {
  CONVERSATION_GENERATION_BATCH_SIZE,
  ConversationGenerationService,
} from '../services/conversation-generation.service';

type ExpiredGeneration = { id: string; leaseUntil?: Date | null };

/**
 * Recovers worker leases that expired while a process was interrupted. Empty
 * generations are requeued within the service's retry budget; partial output
 * (or exhausted attempts) is finalized as FAILED and refunded exactly once.
 */
@Injectable()
export class ConversationGenerationReconcileTask {
  constructor(
    @InjectPinoLogger(ConversationGenerationReconcileTask.name)
    @Optional()
    private readonly logger: PinoLogger | undefined,
    private readonly em: EntityManager,
    private readonly generation: ConversationGenerationService,
  ) {}

  @Cron('*/15 * * * * *')
  async tick(): Promise<void> {
    const em = this.fork();
    const now = new Date();
    const rows = (await em.find(
      Message,
      {
        role: MessageRole.ASSISTANT,
        status: MessageStatus.GENERATING,
        leaseUntil: { $lt: now },
      },
      {
        limit: CONVERSATION_GENERATION_BATCH_SIZE,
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
        `conversation-generation-reconcile: inspected ${rows.length}; requeued ${requeued}; failed ${failed}`,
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
