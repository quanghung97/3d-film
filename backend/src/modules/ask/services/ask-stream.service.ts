import { Injectable, NotFoundException } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';

import { AskConversation, AskMessage, AskStreamEvent } from '../entities';
import { AskMessageRole, AskMessageStatus, AskStreamEventKind } from '../enums';
import { AskStreamEventDto } from '../dto';

const EVENT_BATCH_SIZE = 100;
const POLL_INTERVAL_MS = 300;

/**
 * Replays PostgreSQL-backed Ask events. A generator is deliberately detached
 * from the gRPC worker: closing an HTTP response only ends this reader, never
 * cancels background generation.
 */
@Injectable()
export class AskStreamService {
  constructor(private readonly em: EntityManager) {}

  async assertOwned(userId: string, assistantMessageId: string): Promise<void> {
    await this.assertOwnedAssistant(this.em.fork(), userId, assistantMessageId);
  }

  async *events(
    userId: string,
    assistantMessageId: string,
    after: number,
    signal?: AbortSignal,
  ): AsyncGenerator<AskStreamEventDto> {
    const em = this.em.fork();
    const assistant = await this.assertOwnedAssistant(
      em,
      userId,
      assistantMessageId,
    );
    let sequence = after;

    while (true) {
      if (signal?.aborted) return;
      const rows = await em.find(
        AskStreamEvent,
        { assistantMessageId, sequence: { $gt: sequence } },
        { limit: EVENT_BATCH_SIZE, orderBy: { sequence: 'ASC' } },
      );
      if (rows.length > 0) {
        for (const row of rows) {
          sequence = row.sequence;
          const event = AskStreamEventDto.fromEntity(row);
          yield event;
          if (this.isTerminal(event.kind)) return;
        }
        em.clear();
        continue;
      }

      const current = await em.findOne(AskMessage, { id: assistant.id });
      if (
        !current ||
        current.status === AskMessageStatus.COMPLETED ||
        current.status === AskMessageStatus.FAILED
      ) {
        return;
      }

      em.clear();
      await this.waitForPoll(signal);
    }
  }

  async assertOwnedAssistant(
    em: EntityManager,
    userId: string,
    assistantMessageId: string,
  ): Promise<AskMessage> {
    const assistant = await em.findOne(AskMessage, {
      id: assistantMessageId,
      role: AskMessageRole.ASSISTANT,
    });
    if (!assistant) throw new NotFoundException(`Ask message not found`);
    const conversation = await em.findOne(AskConversation, {
      id: assistant.conversationId,
      userId,
    });
    if (!conversation) throw new NotFoundException(`Ask message not found`);
    return assistant;
  }

  private isTerminal(kind: AskStreamEventKind): boolean {
    return (
      kind === AskStreamEventKind.DONE || kind === AskStreamEventKind.ERROR
    );
  }

  private async waitForPoll(signal?: AbortSignal): Promise<void> {
    if (signal?.aborted) return;
    await new Promise<void>((resolve) => {
      const timer = setTimeout(done, POLL_INTERVAL_MS);
      const onAbort = () => done();
      function done() {
        clearTimeout(timer);
        signal?.removeEventListener('abort', onAbort);
        resolve();
      }
      signal?.addEventListener('abort', onAbort, { once: true });
    });
  }
}
