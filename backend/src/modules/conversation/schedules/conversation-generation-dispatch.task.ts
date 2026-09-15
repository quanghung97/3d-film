import { Injectable, Optional } from '@nestjs/common';
import { Cron } from '@nestjs/schedule';
import { EntityManager } from '@mikro-orm/postgresql';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';

import { JobDispatcher } from '@common/sqs/services';
import { advisoryLockKeys } from '@common/sqs/helpers';

import { Message } from '../entities/message.entity';
import { MessageRole, MessageStatus } from '../enums';
import {
  CONVERSATION_GENERATION_BATCH_SIZE,
  CONVERSATION_GENERATION_DISPATCH_DELAY_SECONDS,
} from '../services/conversation-generation.service';

const CONVERSATION_GENERATION_DISPATCH_LOCK =
  'conversation-generation-dispatch:single-flight';
const DISPATCH_LEASE_MS = 60 * 1000;
const MAX_BACKOFF_SECONDS = 5 * 60;

type DispatchRow = {
  id: string;
  nextDispatchAt?: Date | null;
  dispatchAttempts?: number;
  lastDispatchError?: string | null;
  [key: string]: unknown;
};

/**
 * Repairs the post-commit API→SQS gap for queued Conversation generations.
 *
 * The queue send happens outside the claim transaction. A crash after the send
 * may cause one duplicate command, which is harmless because the worker uses a
 * conditional QUEUED→GENERATING lease claim.
 */
@Injectable()
export class ConversationGenerationDispatchTask {
  constructor(
    @InjectPinoLogger(ConversationGenerationDispatchTask.name)
    @Optional()
    private readonly logger: PinoLogger | undefined,
    private readonly em: EntityManager,
    private readonly jobDispatcher: JobDispatcher,
  ) {}

  @Cron('*/5 * * * * *')
  async tick(): Promise<void> {
    const em = this.fork();
    const claimed = await em.transactional(async (tx) => {
      // Only one scheduler replica claims a batch at a time. The lock is
      // transactional and is deliberately released before SQS network I/O.
      const connection = tx.getConnection();
      const [a, b] = advisoryLockKeys(CONVERSATION_GENERATION_DISPATCH_LOCK);
      const lockRows = await connection.execute<Array<{ locked: boolean }>>(
        'select pg_try_advisory_xact_lock(?, ?) as locked',
        [a, b],
        'all',
        tx.getTransactionContext(),
      );
      if (!lockRows[0]?.locked) return [];

      const now = new Date();
      const rows = (await tx.find(
        Message,
        {
          role: MessageRole.ASSISTANT,
          status: MessageStatus.QUEUED,
          // A null value means the API dispatch succeeded (or no repair is
          // currently needed). New queued rows set this field immediately;
          // only due repair rows belong to this sweep.
          nextDispatchAt: { $lte: now },
        },
        {
          limit: CONVERSATION_GENERATION_BATCH_SIZE,
          orderBy: { nextDispatchAt: 'ASC', id: 'ASC' },
        },
      )) as unknown as DispatchRow[];

      for (const row of rows) {
        // Reuse nextDispatchAt as a short claim lease. A scheduler crash before
        // dispatch therefore makes the row eligible again on the next sweep.
        row.nextDispatchAt = new Date(now.getTime() + DISPATCH_LEASE_MS);
      }
      if (rows.length) await tx.flush();
      return rows;
    });

    for (const row of claimed) {
      try {
        await this.jobDispatcher.dispatch(
          'conversation-generate-reply',
          { assistantMessageId: row.id },
          { lane: 'low' },
        );
        await em.transactional(async (tx) => {
          const current = (await tx.findOne(Message, {
            id: row.id,
            status: MessageStatus.QUEUED,
          })) as unknown as DispatchRow | null;
          if (!current) return;
          current.nextDispatchAt = null;
          current.lastDispatchError = null;
          await tx.flush();
        });
      } catch (error) {
        const attempts = Number(row.dispatchAttempts ?? 0) + 1;
        const backoff = Math.min(
          CONVERSATION_GENERATION_DISPATCH_DELAY_SECONDS * 2 ** (attempts - 1),
          MAX_BACKOFF_SECONDS,
        );
        await em.transactional(async (tx) => {
          const current = (await tx.findOne(Message, {
            id: row.id,
            status: MessageStatus.QUEUED,
          })) as unknown as DispatchRow | null;
          if (!current) return;
          current.dispatchAttempts = attempts;
          current.nextDispatchAt = new Date(Date.now() + backoff * 1000);
          current.lastDispatchError = (
            error instanceof Error ? error.message : String(error)
          ).slice(0, 500);
          await tx.flush();
        });
        this.logger?.error?.(
          `conversation-generation-dispatch: failed for ${row.id} (attempt ${attempts})`,
          error instanceof Error ? error.stack : undefined,
        );
      }
    }
  }

  /** Alias kept for scheduler/unit callers that use the task role name. */
  async handleDispatch(): Promise<void> {
    return this.tick();
  }

  private fork(): EntityManager {
    const em = this.em as EntityManager & { fork?: () => EntityManager };
    return em.fork ? em.fork() : em;
  }
}
