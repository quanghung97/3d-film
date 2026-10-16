// @ts-nocheck
import { jest } from '@jest/globals';

import { ConversationService } from '@/modules/conversation/services/conversation.service';
import { Conversation } from '@/modules/conversation/entities/conversation.entity';
import { Message } from '@/modules/conversation/entities/message.entity';
import { MessageRole, MessageStatus } from '@/modules/conversation/enums';
import { EncryptedType } from '@/common/database/encrypted.type';

const USER_ID = '11111111-1111-4111-8111-111111111111';
const CONVERSATION_ID = '22222222-2222-4222-8222-222222222222';
const FIRST = '33333333-3333-4333-8333-333333333331';
const SECOND = '33333333-3333-4333-8333-333333333332';
const T1 = new Date('2026-10-01T10:00:00.000Z');
const T2 = new Date('2026-10-01T11:00:00.000Z');

/**
 * Deterministic in-memory EntityManager: `nativeUpdate` really evaluates the
 * `{ id, userId, $or: [{lastReadAt: null}, {lastReadAt: {$lt}}] }` predicate
 * against the stored row, as one atomic step, so ack ordering is observable
 * through listConversations rather than asserted on call shapes.
 */
function makeStore() {
  const conversation: any = {
    id: CONVERSATION_ID,
    userId: USER_ID,
    title: 'Question',
    lastReadAt: null,
    lastMessageAt: new Date(),
    createdAt: new Date(),
  };
  const messages: any[] = [
    {
      id: FIRST,
      conversationId: CONVERSATION_ID,
      role: MessageRole.ASSISTANT,
      status: MessageStatus.COMPLETED,
      completedAt: T1,
    },
    {
      id: SECOND,
      conversationId: CONVERSATION_ID,
      role: MessageRole.ASSISTANT,
      status: MessageStatus.COMPLETED,
      completedAt: T2,
    },
  ];
  const encrypted = new EncryptedType();
  let latestId = FIRST;

  const matches = (where: any) =>
    where.id === conversation.id &&
    where.userId === conversation.userId &&
    where.$or.some((c: any) =>
      c.lastReadAt === null
        ? conversation.lastReadAt === null
        : conversation.lastReadAt !== null &&
          conversation.lastReadAt < c.lastReadAt.$lt,
    );

  const em: any = {
    findOne: jest.fn(async (Entity: unknown, where: any) => {
      await Promise.resolve(); // yield so concurrent acks interleave
      if (Entity === Conversation) {
        return where.id === conversation.id && where.userId === USER_ID
          ? conversation
          : null;
      }
      if (Entity === Message) {
        return (
          messages.find(
            (m) =>
              m.id === where.id &&
              m.conversationId === where.conversationId &&
              m.role === where.role,
          ) ?? null
        );
      }
      return null;
    }),
    nativeUpdate: jest.fn(async (_Entity: unknown, where: any, data: any) => {
      if (!matches(where)) return 0;
      conversation.lastReadAt = data.lastReadAt;
      return 1;
    }),
    findByCursor: jest.fn(async () => ({
      items: [conversation],
      totalCount: undefined,
      startCursor: null,
      endCursor: null,
      hasNextPage: false,
      hasPrevPage: false,
    })),
    getConnection: jest.fn(() => ({
      execute: jest.fn(async () => {
        const latest = messages.find((m) => m.id === latestId);
        return [
          {
            conversationId: CONVERSATION_ID,
            userContent: encrypted.convertToDatabaseValue('Question'),
            assistantContent: encrypted.convertToDatabaseValue('Reply'),
            assistantStatus: latest.status,
            assistantCompletedAt: latest.completedAt,
          },
        ];
      }),
    })),
    flush: jest.fn(),
  };
  return {
    em,
    conversation,
    setLatest: (id: string) => (latestId = id),
  };
}

describe('conversation scoped read acknowledgement behavior', () => {
  const originalKey = process.env.ENCRYPTION_KEY;
  let store: ReturnType<typeof makeStore>;
  let service: ConversationService;

  beforeEach(() => {
    process.env.ENCRYPTION_KEY = '0'.repeat(64);
    store = makeStore();
    service = new ConversationService(store.em, {}, {});
  });

  afterAll(() => {
    if (originalKey === undefined) delete process.env.ENCRYPTION_KEY;
    else process.env.ENCRYPTION_KEY = originalKey;
  });

  async function unread(): Promise<boolean> {
    const page = await service.listConversations(USER_ID, { limit: 20 });
    return page.data[0].hasUnreadReply;
  }

  it('acking the latest answer clears unread; duplicate ack keeps it cleared', async () => {
    store.setLatest(FIRST);
    expect(await unread()).toBe(true);

    await service.markRead(USER_ID, CONVERSATION_ID, FIRST);
    await service.markRead(USER_ID, CONVERSATION_ID, FIRST);

    expect(store.conversation.lastReadAt).toBe(T1);
    expect(await unread()).toBe(false);
  });

  it('a delayed ack for an older answer does not swallow a newer unseen completion', async () => {
    await service.markRead(USER_ID, CONVERSATION_ID, FIRST);
    store.setLatest(SECOND); // newer answer completes afterwards

    expect(await unread()).toBe(true);
    // The old ack is replayed late; the newer answer must stay unread.
    await service.markRead(USER_ID, CONVERSATION_ID, FIRST);

    expect(store.conversation.lastReadAt).toBe(T1);
    expect(await unread()).toBe(true);
  });

  it('an out-of-order older ack after a newer ack never regresses the marker', async () => {
    store.setLatest(SECOND);
    await service.markRead(USER_ID, CONVERSATION_ID, SECOND);
    await service.markRead(USER_ID, CONVERSATION_ID, FIRST);

    expect(store.conversation.lastReadAt).toBe(T2);
    expect(await unread()).toBe(false);
  });

  it.each([
    ['newer first', [SECOND, FIRST]],
    ['older first', [FIRST, SECOND]],
  ])(
    'concurrent acks converge on the newest completedAt (%s)',
    async (_n, ids) => {
      store.setLatest(SECOND);

      await Promise.all(
        ids.map((id) => service.markRead(USER_ID, CONVERSATION_ID, id)),
      );

      expect(store.conversation.lastReadAt).toBe(T2);
      expect(await unread()).toBe(false);
    },
  );

  it('a non-owner can neither read nor move the marker', async () => {
    await expect(
      service.markRead('other-user', CONVERSATION_ID, FIRST),
    ).rejects.toMatchObject({ status: 404 });
    expect(store.conversation.lastReadAt).toBeNull();
  });
});
