import { Injectable, Optional } from '@nestjs/common';
import { Cron } from '@nestjs/schedule';
import { EntityManager, QueryResult } from '@mikro-orm/postgresql';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';

import { CONVERSATION_STREAM_EVENT_RETENTION_MS } from '../services/conversation-generation.service';

/**
 * Deletes only old stream events belonging to terminal assistant messages.
 * Message content/status remains the durable detail/reconciliation source after
 * event retention, while queued/generating events remain replayable.
 */
@Injectable()
export class StreamEventCleanupTask {
  constructor(
    @InjectPinoLogger(StreamEventCleanupTask.name)
    @Optional()
    private readonly logger: PinoLogger | undefined,
    private readonly em: EntityManager,
  ) {}

  @Cron('0 15 3 * * *')
  async tick(): Promise<void> {
    const em = this.fork();
    const cutoff = new Date(
      Date.now() - CONVERSATION_STREAM_EVENT_RETENTION_MS,
    );

    // REASON: deleting all events for terminal messages requires a join against
    // messages; the ORM has no relation between the UUID-only fields in
    // this schema. Values are positional parameters, never interpolated. The
    // terminal timestamp, rather than an individual event timestamp, is the
    // retention boundary so a late event cannot preserve an already-terminal
    // stream indefinitely.
    const result = await em.getConnection().execute<QueryResult>(
      `DELETE FROM "stream_events"
        WHERE "assistant_message_id" IN (
          SELECT "id" FROM "messages"
          WHERE ("status" = ? AND "completed_at" < ?)
             OR ("status" = ? AND "failed_at" < ?)
        )`,
      ['completed', cutoff, 'failed', cutoff],
      'run',
    );
    const deleted = result.affectedRows ?? 0;
    if (deleted > 0) {
      this.logger?.info?.(
        `stream-event-cleanup: deleted ${deleted} terminal event(s)`,
      );
    }
  }

  async handleCleanup(): Promise<void> {
    return this.tick();
  }

  private fork(): EntityManager {
    const em = this.em as EntityManager & { fork?: () => EntityManager };
    return em.fork ? em.fork() : em;
  }
}
