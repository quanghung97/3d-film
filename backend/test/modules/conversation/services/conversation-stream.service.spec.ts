// @ts-nocheck
import { jest } from '@jest/globals';
import { NotFoundException } from '@nestjs/common';

import { ConversationStreamService } from '@/modules/conversation/services/conversation-stream.service';
import { Conversation } from '@/modules/conversation/entities/conversation.entity';
import { Message } from '@/modules/conversation/entities/message.entity';
import { StreamEvent } from '@/modules/conversation/entities/stream-event.entity';
import {
  MessageRole,
  MessageStatus,
  StreamEventKind,
} from '@/modules/conversation/enums';

async function collect<T>(source: AsyncIterable<T>): Promise<T[]> {
  const items: T[] = [];
  for await (const item of source) items.push(item);
  return items;
}

describe('ConversationStreamService', () => {
  it('replays only events after the supplied sequence and ends at done', async () => {
    const assistant = {
      id: 'assistant-1',
      conversationId: 'conversation-1',
      role: MessageRole.ASSISTANT,
      status: MessageStatus.COMPLETED,
    };
    const em = {
      fork: jest.fn(),
      clear: jest.fn(),
      findOne: jest.fn().mockImplementation((entity) => {
        if (entity === Message) return Promise.resolve(assistant);
        if (entity === Conversation) {
          return Promise.resolve({ id: 'conversation-1', userId: 'user-1' });
        }
        return Promise.resolve(null);
      }),
      find: jest.fn().mockResolvedValue([
        {
          assistantMessageId: 'assistant-1',
          sequence: 2,
          kind: StreamEventKind.TEXT_DELTA,
          content: 'world',
          payload: {},
        },
        {
          assistantMessageId: 'assistant-1',
          sequence: 3,
          kind: StreamEventKind.DONE,
          payload: { completedAt: '2026-09-15T00:00:00.000Z' },
        },
      ]),
    };
    em.fork.mockReturnValue(em);
    const service = new ConversationStreamService(em as never);

    const events = await collect(service.events('user-1', 'assistant-1', 1));

    expect(events.map((event) => event.sequence)).toEqual([2, 3]);
    expect(events[0]).toMatchObject({
      sequence: 2,
      kind: StreamEventKind.TEXT_DELTA,
      assistantMessageId: 'assistant-1',
      content: 'world',
    });
    expect(em.find).toHaveBeenCalledWith(
      StreamEvent,
      { assistantMessageId: 'assistant-1', sequence: { $gt: 1 } },
      expect.objectContaining({ orderBy: { sequence: 'ASC' } }),
    );
  });

  it('rejects an assistant message outside the caller conversation before polling', async () => {
    const em = {
      fork: jest.fn(),
      findOne: jest.fn().mockImplementation((entity) => {
        if (entity === Message) {
          return Promise.resolve({
            id: 'assistant-1',
            conversationId: 'conversation-1',
            role: MessageRole.ASSISTANT,
          });
        }
        if (entity === Conversation) return Promise.resolve(null);
        return Promise.resolve(null);
      }),
    };
    em.fork.mockReturnValue(em);
    const service = new ConversationStreamService(em as never);

    await expect(
      collect(service.events('other-user', 'assistant-1', 0)),
    ).rejects.toBeInstanceOf(NotFoundException);
  });

  it('stops an idle polling generator when its SSE connection aborts', async () => {
    const assistant = {
      id: 'assistant-1',
      conversationId: 'conversation-1',
      role: MessageRole.ASSISTANT,
      status: MessageStatus.GENERATING,
    };
    const em = {
      fork: jest.fn(),
      clear: jest.fn(),
      findOne: jest.fn().mockImplementation((entity) => {
        if (entity === Message) return Promise.resolve(assistant);
        if (entity === Conversation) {
          return Promise.resolve({ id: 'conversation-1', userId: 'user-1' });
        }
        return Promise.resolve(null);
      }),
      find: jest.fn().mockResolvedValue([]),
    };
    em.fork.mockReturnValue(em);
    const service = new ConversationStreamService(em as never);
    const abort = new AbortController();
    const result = collect(
      service.events('user-1', 'assistant-1', 0, abort.signal),
    );

    setTimeout(() => abort.abort(), 10);

    await expect(result).resolves.toEqual([]);
  });
});
