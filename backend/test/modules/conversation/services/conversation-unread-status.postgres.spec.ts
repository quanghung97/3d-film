// @ts-nocheck
import { randomUUID } from 'node:crypto';
import { jest } from '@jest/globals';
import { MikroORM } from '@mikro-orm/postgresql';

import { ConversationService } from '@/modules/conversation/services/conversation.service';
import {
  Conversation,
  conversationSchema,
} from '@/modules/conversation/entities/conversation.entity';
import {
  Message,
  messageSchema,
} from '@/modules/conversation/entities/message.entity';
import { CONVERSATIONS_LIST_WINDOW_MS } from '@/modules/conversation/constants';
import { EncryptedType } from '@common/database/encrypted.type';

const enabled = process.env.CONVERSATION_UNREAD_DATABASE_TEST === 'true';
if (
  enabled &&
  !process.env.DATABASE_NAME?.startsWith('lifelight_conversation_unread_')
) {
  throw new Error(
    'Unread tests require a disposable lifelight_conversation_unread_ database.',
  );
}
const describeDatabase = enabled ? describe : describe.skip;
const USER_ID = '11111111-1111-4111-8111-111111111111';
const OTHER_USER_ID = '11111111-1111-4111-8111-111111111112';
const NOW = new Date('2026-10-23T12:00:00.000Z');
const COMPLETED = new Date('2026-10-23T11:00:00.000Z');

/** Real PostgreSQL predicates and list parity; never loads the app's DB config. */
describeDatabase('Conversation unread status PostgreSQL behavior', () => {
  let orm;
  const originalKey = process.env.ENCRYPTION_KEY;
  const sql = (query, params = []) =>
    orm.em.getConnection().execute(query, params);
  const service = () => new ConversationService(orm.em.fork(), {}, {});

  beforeAll(async () => {
    process.env.ENCRYPTION_KEY = '0'.repeat(64);
    orm = await MikroORM.init({
      host: process.env.DATABASE_HOST ?? '127.0.0.1',
      port: Number(process.env.DATABASE_PORT ?? 5432),
      user: process.env.DATABASE_USER ?? 'postgres',
      password: process.env.DATABASE_PASSWORD ?? 'postgres',
      dbName: process.env.DATABASE_NAME,
      entities: [conversationSchema, messageSchema],
    });
    await orm.schema.drop();
    await orm.schema.create();
  });

  beforeEach(async () => {
    await sql('truncate table messages, conversations');
    jest.spyOn(Date, 'now').mockReturnValue(NOW.getTime());
  });
  afterEach(() => jest.restoreAllMocks());
  afterAll(async () => {
    await orm?.close(true);
    if (originalKey === undefined) delete process.env.ENCRYPTION_KEY;
    else process.env.ENCRYPTION_KEY = originalKey;
  });

  async function conversation(overrides = {}) {
    const em = orm.em.fork();
    const row = em.create(
      Conversation,
      {
        id: randomUUID(),
        userId: USER_ID,
        mode: 'western',
        personaId: 'warm_friend',
        language: 'en',
        currentLatitude: null,
        currentLongitude: null,
        title: 'Controlled question',
        lastMessageAt: NOW,
        initialClientMessageId: randomUUID(),
        ...overrides,
      },
      { partial: true },
    );
    em.persist(row);
    await em.flush();
    return row;
  }

  async function turn(
    conversationId,
    ordinal = 1,
    status = 'completed',
    completedAt = COMPLETED,
    overrides = {},
  ) {
    const em = orm.em.fork();
    const user = em.create(
      Message,
      {
        id: randomUUID(),
        conversationId,
        ordinal,
        role: 'user',
        status: 'completed',
        content: 'Controlled question',
        ...overrides.user,
      },
      { partial: true },
    );
    const assistant = em.create(
      Message,
      {
        id: randomUUID(),
        conversationId,
        ordinal: ordinal + 1,
        role: 'assistant',
        replyToMessageId: user.id,
        status,
        completedAt,
        content: 'Controlled reply',
        ...overrides.assistant,
      },
      { partial: true },
    );
    em.persist([user, assistant]);
    await em.flush();
    return assistant;
  }

  async function expectStatus(expected, userId = USER_ID) {
    const result = await service().getUnreadStatus(userId);
    expect(result).toEqual({ hasUnreadReply: expected });
    const page = await service().listConversations(userId, { limit: 100 });
    expect(page.data.some((row) => row.hasUnreadReply)).toBe(expected);
  }

  it('returns false for an empty history', async () => {
    await expectStatus(false);
  });

  it('isolates owners even when another owner has an unread reply', async () => {
    const row = await conversation({ userId: OTHER_USER_ID });
    await turn(row.id);
    await expectStatus(false);
    await expectStatus(true, OTHER_USER_ID);
  });

  it('finds a completed unread reply after read conversations without a page-size cap', async () => {
    for (let i = 0; i < 21; i++) {
      await conversation({ lastReadAt: NOW });
    }
    const row = await conversation({
      lastMessageAt: new Date(NOW.getTime() - 1),
    });
    await turn(row.id);
    const firstPage = await service().listConversations(USER_ID, { limit: 20 });
    expect(firstPage.data.some((item) => item.hasUnreadReply)).toBe(false);
    await expectStatus(true);
  });

  it.each(['queued', 'generating', 'failed'])(
    'does not count a %s reply, even when it has a completion timestamp',
    async (status) => {
      const row = await conversation();
      await turn(row.id, 1, status);
      await expectStatus(false);
    },
  );

  it.each(['queued', 'generating', 'failed'])(
    'ignores an older unread completion when the latest user turn is %s',
    async (status) => {
      const row = await conversation();
      await turn(row.id);
      await turn(row.id, 3, status);
      await expectStatus(false);
    },
  );

  it('uses user ordinal rather than assistant completion order for the latest turn', async () => {
    const row = await conversation({ lastReadAt: COMPLETED });
    await turn(row.id, 1, 'completed', NOW);
    await turn(row.id, 3, 'completed', COMPLETED);
    await expectStatus(false);
  });

  it('does not count a stale answer when the latest user turn has no assistant', async () => {
    const row = await conversation();
    await turn(row.id);
    const em = orm.em.fork();
    em.persist(
      em.create(
        Message,
        {
          id: randomUUID(),
          conversationId: row.id,
          role: 'user',
          ordinal: 3,
          content: 'Latest unanswered question',
          status: 'completed',
        },
        { partial: true },
      ),
    );
    await em.flush();
    await expectStatus(false);
  });

  it.each([
    ['before', new Date(COMPLETED.getTime() - 1), true],
    ['same', COMPLETED, false],
    ['after', NOW, false],
  ])(
    'uses a strict completion boundary when lastReadAt is %s completion',
    async (_label, lastReadAt, expected) => {
      const row = await conversation({ lastReadAt });
      await turn(row.id);
      await expectStatus(expected);
    },
  );

  it.each([
    [null, true],
    [COMPLETED, false],
  ])(
    'mirrors list semantics for a legacy completion without completedAt and marker %s',
    async (lastReadAt, expected) => {
      const row = await conversation({ lastReadAt });
      await turn(row.id, 1, 'completed', null);
      await expectStatus(expected);
    },
  );

  it.each([
    ['before', -1, false],
    ['at', 0, true],
    ['after', 1, true],
  ])(
    'uses the same inclusive 30-day eligibility boundary (%s)',
    async (_label, delta, expected) => {
      const row = await conversation({
        lastMessageAt: new Date(
          NOW.getTime() - CONVERSATIONS_LIST_WINDOW_MS + delta,
        ),
      });
      await turn(row.id);
      await expectStatus(expected);
    },
  );

  it('excludes a soft-deleted conversation as the list does', async () => {
    const row = await conversation({ deletedAt: NOW });
    await turn(row.id);
    await expectStatus(false);
  });

  it.each(['user', 'assistant'])(
    'preserves existing list semantics for soft-deleted %s message rows',
    async (role) => {
      const row = await conversation();
      await turn(row.id, 1, 'completed', COMPLETED, {
        [role]: { deletedAt: NOW },
      });
      await expectStatus(true);
    },
  );

  it('issues one projected bounded SELECT without decrypting content or changing read state', async () => {
    const row = await conversation();
    await turn(row.id);
    const execute = jest.spyOn(orm.em.getConnection(), 'execute');
    const decrypt = jest.spyOn(EncryptedType.prototype, 'convertToJSValue');
    const em = orm.em.fork();
    const flush = jest.spyOn(em, 'flush');
    const update = jest.spyOn(em, 'nativeUpdate');
    expect(
      await new ConversationService(em, {}, {}).getUnreadStatus(USER_ID),
    ).toEqual({ hasUnreadReply: true });
    expect(execute).toHaveBeenCalledTimes(1);
    const [query, params] = execute.mock.calls[0];
    expect(query).toMatch(/^select /i);
    expect(query).toMatch(/limit/i);
    expect(query).not.toMatch(/content|title|\*/i);
    expect(decrypt).not.toHaveBeenCalled();
    expect(flush).not.toHaveBeenCalled();
    expect(update).not.toHaveBeenCalled();
    const plan = await sql(
      `explain (analyze, buffers) ${String(query)}`,
      params,
    );
    expect(plan.map((row) => row['QUERY PLAN']).join('\n')).toMatch(/Limit/);
    expect(
      (
        await sql('select last_read_at from conversations where id = ?', [
          row.id,
        ])
      )[0].last_read_at,
    ).toBeNull();
  });
});
