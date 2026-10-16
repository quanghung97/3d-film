// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';

import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { ConversationController } from '@/modules/conversation/controllers/conversation.controller';
import { ConversationService } from '@/modules/conversation/services/conversation.service';
import { ConversationStreamService } from '@/modules/conversation/services/conversation-stream.service';
import {
  ConversationMode,
  MessageStatus,
  StreamEventKind,
} from '@/modules/conversation/enums';

async function* asyncEvents(items) {
  for (const item of items) yield item;
}

describe('ConversationController realtime contract', () => {
  let controller: ConversationController;
  let conversation: any;
  let stream: any;

  beforeEach(async () => {
    conversation = {
      createConversation: jest
        .fn()
        .mockResolvedValue({ assistantMessageId: 'a1' }),
      sendMessage: jest.fn().mockResolvedValue({ assistantMessageId: 'a2' }),
      listConversations: jest.fn().mockResolvedValue({ data: [], meta: {} }),
      getConversation: jest.fn().mockResolvedValue({ conversationId: 'c1' }),
      markRead: jest.fn().mockResolvedValue(undefined),
      report: jest.fn().mockResolvedValue({ id: 'r1' }),
      retryGeneration: jest
        .fn()
        .mockResolvedValue({ assistantMessageId: 'a1' }),
    };
    stream = {
      assertOwned: jest.fn().mockResolvedValue(undefined),
      events: jest.fn().mockReturnValue(
        asyncEvents([
          {
            sequence: 2,
            kind: StreamEventKind.DONE,
            assistantMessageId: 'a1',
            completedAt: new Date('2026-09-15T00:00:00.000Z'),
          },
        ]),
      ),
    };
    const moduleRef = await Test.createTestingModule({
      controllers: [ConversationController],
      providers: [
        { provide: ConversationService, useValue: conversation },
        { provide: ConversationStreamService, useValue: stream },
      ],
    })
      .overrideGuard(JwtAuthGuard)
      .useValue({ canActivate: () => true })
      .compile();
    controller = moduleRef.get(ConversationController);
  });

  it('delegates create/follow-up/list/detail/read/report with the authenticated user id', async () => {
    const create = {
      clientMessageId: '11111111-1111-4111-8111-111111111111',
      message: 'hello',
      mode: ConversationMode.WESTERN,
      readingVoice: 'beginner_friendly',
      readingLength: 'brief',
      language: 'en',
      currentLatitude: 0,
      currentLongitude: 0,
    };
    const followup = {
      clientMessageId: '11111111-1111-4111-8111-111111111112',
      message: 'more please',
    };
    const list = { after: 'opaque', limit: 10 };
    const detail = { after: 'older', limit: 10 };

    await controller.createConversation('u1', create);
    await controller.sendMessage('u1', { conversationId: 'c1' }, followup);
    await controller.listConversations('u1', list);
    await controller.getConversation('u1', { conversationId: 'c1' }, detail);
    await controller.markRead('u1', { conversationId: 'c1' }, undefined);
    await controller.markRead(
      'u1',
      { conversationId: 'c1' },
      { assistantMessageId: 'a1' },
    );
    await controller.report(
      'u1',
      { assistantMessageId: 'a1' },
      { reason: 'bad' },
    );
    await controller.retryGeneration('u1', {
      conversationId: 'c1',
      userMessageId: 'u-msg-1',
    });

    expect(conversation.createConversation).toHaveBeenCalledWith('u1', create);
    expect(conversation.sendMessage).toHaveBeenCalledWith('u1', 'c1', followup);
    expect(conversation.listConversations).toHaveBeenCalledWith('u1', list);
    expect(conversation.getConversation).toHaveBeenCalledWith(
      'u1',
      'c1',
      detail,
    );
    expect(conversation.markRead).toHaveBeenCalledWith('u1', 'c1', undefined);
    expect(conversation.markRead).toHaveBeenCalledWith('u1', 'c1', 'a1');
    expect(conversation.report).toHaveBeenCalledWith('u1', 'a1', {
      reason: 'bad',
    });
    expect(conversation.retryGeneration).toHaveBeenCalledWith(
      'u1',
      'c1',
      'u-msg-1',
    );
  });

  it('writes replayable SSE id/data frames and closes after a terminal event', async () => {
    const response = {
      setHeader: jest.fn(),
      writeHead: jest.fn(),
      write: jest.fn().mockReturnValue(true),
      end: jest.fn(),
      on: jest.fn(),
      removeListener: jest.fn(),
      writableEnded: false,
      destroyed: false,
      once: jest.fn(),
    };

    await controller.streamEvents(
      'u1',
      { assistantMessageId: 'a1' },
      { after: 1 },
      undefined,
      response,
    );

    expect(stream.events).toHaveBeenCalledWith(
      'u1',
      'a1',
      1,
      expect.any(AbortSignal),
    );
    expect(response.writeHead).toHaveBeenCalledWith(200, expect.any(Object));
    expect(response.write).toHaveBeenCalledWith(
      expect.stringContaining('id: 2\ndata: '),
    );
    expect(response.end).toHaveBeenCalled();
  });

  it('releases a backpressured SSE write when the client closes before drain', async () => {
    let onClose: (() => void) | undefined;
    const response = {
      setHeader: jest.fn(),
      writeHead: jest.fn(),
      write: jest.fn().mockReturnValue(false),
      end: jest.fn(),
      on: jest.fn((event, listener) => {
        if (event === 'close') onClose = listener;
      }),
      removeListener: jest.fn(),
      writableEnded: false,
      destroyed: false,
      once: jest.fn(),
    };
    const pending = controller.streamEvents(
      'u1',
      { assistantMessageId: 'a1' },
      { after: 1 },
      undefined,
      response,
    );

    await Promise.resolve();
    onClose?.();

    await expect(pending).resolves.toBeUndefined();
    expect(response.end).toHaveBeenCalled();
  });
});
