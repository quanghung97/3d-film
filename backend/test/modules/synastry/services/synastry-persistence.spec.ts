// @ts-nocheck
import { jest } from '@jest/globals';
import { randomUUID } from 'node:crypto';
import { MikroORM } from '@mikro-orm/postgresql';
import { SynastryService } from '@/modules/synastry/services/synastry.service';
import { SynastryWalletService } from '@/modules/synastry/services/synastry-wallet.service';
import {
  SynastryTurn,
  synastryTurnSchema,
} from '@/modules/synastry/entities/synastry-turn.entity';
import {
  SynastryProfile,
  synastryProfileSchema,
} from '@/modules/synastry/entities/synastry-profile.entity';
import {
  SynastryWallet,
  synastryWalletSchema,
} from '@/modules/synastry/entities/synastry-wallet.entity';
import {
  SynastryEntitlementBalance,
  synastryEntitlementBalanceSchema,
} from '@/modules/synastry/entities/synastry-entitlement-balance.entity';
import {
  SynastryStreamEvent,
  synastryStreamEventSchema,
} from '@/modules/synastry/entities/synastry-stream-event.entity';
import { SynastryReplyJob } from '@/worker/jobs/handlers/synastry-reply.job';
import { User } from '@/modules/users/entities/user.entity';
import { OutboxService } from '@common/outbox';
import {
  OutboxMessage,
  outboxMessageSchema,
} from '@common/outbox/entities/outbox-message.entity';
import { OutboxRelayTask } from '@common/outbox/schedules/outbox-relay.task';
import { Migration20261018090300 } from '@/migrations/Migration20261018090300';
import { Migration20261018090100 } from '@/migrations/Migration20261018090100';

const enabled = process.env.SYNASTRY_DATABASE_TEST === 'true';
if (enabled && !process.env.DATABASE_NAME?.startsWith('lifelight_synastry_')) {
  throw new Error(
    'Synastry persistence tests require a disposable lifelight_synastry_ database.',
  );
}
const databaseSuite = enabled ? describe : describe.skip;
const deferred = () => {
  let resolve;
  const promise = new Promise((r) => {
    resolve = r;
  });
  return { promise, resolve };
};

databaseSuite(
  'Synastry reservations and leases on PostgreSQL (pool max 2)',
  () => {
    let orm;
    const outbox = new OutboxService();
    const logger = { warn: jest.fn(), error: jest.fn() };
    const notifications = {
      recordIntent: jest.fn(async () => randomUUID()),
      dispatchPending: jest.fn(async () => {}),
    };
    const userId = randomUUID();
    let profileId;
    let walletId;

    beforeAll(async () => {
      process.env.ENCRYPTION_KEY = '71'.repeat(32);
      orm = await MikroORM.init({
        dbName: process.env.DATABASE_NAME,
        host: process.env.DATABASE_HOST ?? 'localhost',
        port: Number(process.env.DATABASE_PORT ?? 5432),
        user: process.env.DATABASE_USER ?? 'postgres',
        password: process.env.DATABASE_PASSWORD ?? 'postgres',
        entities: [
          synastryTurnSchema,
          synastryProfileSchema,
          synastryWalletSchema,
          synastryEntitlementBalanceSchema,
          synastryStreamEventSchema,
          outboxMessageSchema,
        ],
        pool: { min: 0, max: 2, acquireTimeoutMillis: 1500 },
      });
      await orm.schema.refresh();
      // Only preference hydration is stubbed; turn, wallet, entitlement and
      // outbox persistence use the real application schema.
      const findOne = orm.em.getDriver().findOne.bind(orm.em.getDriver());
      jest
        .spyOn(orm.em.getDriver(), 'findOne')
        .mockImplementation((entity, ...args) =>
          entity === User.name
            ? Promise.resolve({ id: userId, language: 'en' })
            : findOne(entity, ...args),
        );
    });
    afterAll(async () => {
      jest.restoreAllMocks();
      await orm?.close(true);
    });
    beforeEach(async () => {
      notifications.recordIntent.mockClear();
      await orm.em
        .getConnection()
        .execute(
          'truncate synastry_turns, synastry_wallets, synastry_profiles, synastry_stream_events, outbox_messages, synastry_entitlement_balances, subscription_lineages',
        );
      const em = orm.em.fork();
      await em
        .getConnection()
        .execute(
          "insert into users (id, created_at, updated_at, language, timezone) values (?, now(), now(), 'en', 'UTC') on conflict (id) do nothing",
          [userId],
        );
      const wallet = em.create(SynastryWallet, {
        userId,
        freeTurnsRemaining: 4,
        profilesUsed: 1,
      });
      const profile = em.create(SynastryProfile, {
        userId,
        name: 'Fixture',
        birthDate: '1992-04-18',
        birthTime: '07:30',
        birthCity: 'Hanoi',
        timezone: 'Asia/Ho_Chi_Minh',
        latitude: 21,
        longitude: 105,
        gender: 'female',
      });
      em.persist([wallet, profile]);
      await em.flush();
      walletId = wallet.id;
      profileId = profile.id;
    });
    const service = () => {
      const em = orm.em.fork();
      return new SynastryService(em, new SynastryWalletService(em), outbox);
    };
    const reserve = (intent = 'love') =>
      service().sendTurn(userId, { profileId, relationshipIntent: intent });
    const job = (stream, rest = {}, identity = {}) =>
      new SynastryReplyJob(
        orm.em.fork(),
        { compatibilityNarrative: stream },
        new SynastryWalletService(orm.em.fork()),
        notifications,
        outbox,
        logger,
        identity,
        rest,
      );
    const ready = async (intent) => {
      const dto = await reserve(intent);
      await orm.em
        .fork()
        .nativeUpdate(
          SynastryTurn,
          { id: dto.id },
          { compatibilityId: 'saved-comp' },
        );
      return dto.id;
    };

    it('spends with a single available pool connection inside the reservation transaction', async () => {
      const single = await MikroORM.init({
        ...orm.config.getAll(),
        pool: { min: 0, max: 1, acquireTimeoutMillis: 500 },
      });
      try {
        const em = single.em.fork();
        await expect(
          em.transactional((tx) =>
            new SynastryWalletService(em).spendInTransaction(tx, userId),
          ),
        ).resolves.toMatchObject({ paidTurn: false });
      } finally {
        await single.close(true);
      }
    });

    it('two same-shape requests with enough balance for both spend once and commit one durable command', async () => {
      const turns = await Promise.all([reserve(), reserve()]);
      expect(turns[0].id).toBe(turns[1].id);
      const em = orm.em.fork();
      expect(await em.count(SynastryTurn, {})).toBe(1);
      expect(await em.count(OutboxMessage, { type: 'synastry-reply' })).toBe(1);
      expect(
        (await em.findOneOrFail(OutboxMessage, { type: 'synastry-reply' }))
          .subjectUserId,
      ).toBe(userId);
      expect(
        (await em.findOneOrFail(SynastryWallet, { id: walletId }))
          .freeTurnsRemaining,
      ).toBe(3);
    });

    it('deduplicates a paid spend and refunds only the recorded paid bucket once', async () => {
      const em = orm.em.fork();
      const lineageId = randomUUID();
      await em.nativeUpdate(
        SynastryWallet,
        { id: walletId },
        { freeTurnsRemaining: 0 },
      );
      await em
        .getConnection()
        .execute(
          "insert into subscription_lineages (id, current_owner_user_id, created_at, updated_at, provider, provider_lineage_key) values (?, ?, now(), now(), 'apple', ?)",
          [lineageId, userId, `synastry-fixture-${lineageId}`],
        );
      em.persist(
        em.create(SynastryEntitlementBalance, {
          lineageId,
          paidTurnsGranted: 2,
          paidTurnsConsumed: 0,
        }),
      );
      await em.flush();
      const turns = await Promise.all([reserve(), reserve()]);
      expect(turns[0].id).toBe(turns[1].id);
      const before = await orm.em
        .fork()
        .findOneOrFail(SynastryEntitlementBalance, { lineageId });
      expect(before.paidTurnsConsumed).toBe(1);
      const failed = job(
        async function* () {},
        {},
        {
          getOrHeal: async () => {
            throw new Error('primary failure');
          },
        },
      );
      await failed.handle({ turnId: turns[0].id });
      await failed.handle({ turnId: turns[0].id });
      expect(
        (
          await orm.em
            .fork()
            .findOneOrFail(SynastryEntitlementBalance, { lineageId })
        ).paidTurnsConsumed,
      ).toBe(0);
      expect(
        (await orm.em.fork().findOneOrFail(SynastryWallet, walletId))
          .freeTurnsRemaining,
      ).toBe(0);
    });

    it('rolls back the spend and reservation when durable command insertion fails', async () => {
      const em = orm.em.fork();
      const fail = new SynastryService(em, new SynastryWalletService(em), {
        enqueue() {
          throw new Error('outbox failed');
        },
      });
      await expect(
        fail.sendTurn(userId, { profileId, relationshipIntent: 'love' }),
      ).rejects.toThrow('outbox failed');
      expect(await orm.em.fork().count(SynastryTurn, {})).toBe(0);
      expect(
        (await orm.em.fork().findOneOrFail(SynastryWallet, { id: walletId }))
          .freeTurnsRemaining,
      ).toBe(4);
    });

    it.each(['vedic', 'western'])(
      'prepares %s once and reuses Core partner B for the best-effort timeline',
      async (mode) => {
        const dto = await service().sendTurn(
          userId,
          { profileId, relationshipIntent: 'love', astrologyMode: mode },
          'vi',
        );
        const rest = {
          createCompatibility: jest.fn(async () => ({
            compatibilityId: 'compat',
            partnerBChartId: 'already-created-b',
            result: { mode },
          })),
          getDashaTimeline: jest.fn(async () => ({ points: [] })),
          createChart: jest.fn(),
        };
        const stream = jest.fn(async function* () {
          yield { kind: 'text_delta', event: { content: 'Complete answer' } };
        });
        await job(stream, rest, {
          getOrHeal: async () => ({ customerId: 'c', chartId: 'a' }),
        }).handle({ turnId: dto.id, language: 'vi' });
        expect(rest.createCompatibility).toHaveBeenCalledTimes(1);
        expect(rest.getDashaTimeline).toHaveBeenCalledWith(
          expect.objectContaining({
            partnerBChartId: 'already-created-b',
            mode,
            language: 'vi',
          }),
        );
        expect(rest.createChart).not.toHaveBeenCalled();
        const current = await orm.em.fork().findOneOrFail(SynastryTurn, dto.id);
        expect(current.resultText).toBe('Complete answer');
        expect(current.generationOwnerId).toBeNull();
      },
    );

    it('runs two different turns with a pool of two and exposes frames before completion', async () => {
      const ids = [await ready('love'), await ready('friendship')];
      const entered = deferred();
      const finish = deferred();
      let count = 0;
      const stream = async function* () {
        yield { kind: 'text_delta', event: { content: 'x'.repeat(120) } };
        if (++count === 2) entered.resolve();
        await finish.promise;
        yield { kind: 'text_delta', event: { content: 'tail' } };
      };
      const work = ids.map((id) => job(stream).handle({ turnId: id }));
      try {
        await entered.promise;
        expect(await orm.em.fork().count(SynastryStreamEvent, {})).toBe(2);
        await expect(job(stream).handle({ turnId: ids[0] })).rejects.toThrow(
          /lease/i,
        );
      } finally {
        finish.resolve();
      }
      await Promise.all(work);
      expect(
        await orm.em.fork().count(SynastryTurn, { status: 'answered_sealed' }),
      ).toBe(2);
      expect(notifications.recordIntent).toHaveBeenCalledTimes(2);
    });

    it('recovers an expired lease and fences the former owner out of frames, seal and refund', async () => {
      const id = await ready('love');
      const entered = deferred();
      const late = deferred();
      const old = job(async function* () {
        entered.resolve();
        await late.promise;
        yield { kind: 'error', event: {} };
      }).handle({ turnId: id });
      await entered.promise;
      await orm.em
        .fork()
        .nativeUpdate(
          SynastryTurn,
          { id },
          { generationLeaseExpiresAt: new Date(0) },
        );
      await job(async function* () {
        yield { kind: 'text_delta', event: { content: 'replacement' } };
      }).handle({ turnId: id });
      late.resolve();
      await expect(old).rejects.toThrow(/ownership/i);
      const em = orm.em.fork();
      expect((await em.findOneOrFail(SynastryTurn, id)).resultText).toBe(
        'replacement',
      );
      expect(
        (await em.findOneOrFail(SynastryWallet, walletId)).freeTurnsRemaining,
      ).toBe(3);
      expect(
        await em.count(OutboxMessage, { type: 'synastry-reply-failed' }),
      ).toBe(0);
      expect(
        (
          await em.find(
            SynastryStreamEvent,
            {},
            { orderBy: { sequence: 'asc' } },
          )
        ).map((event) => event.kind),
      ).toEqual(['text_delta', 'done']);
    });

    it('an aborted execution releases its lease without refund and redelivery replaces partial replay once', async () => {
      const id = await ready('love');
      const controller = new AbortController();
      const stream = jest.fn(async function* () {
        yield { kind: 'text_delta', event: { content: 'partial'.repeat(20) } };
        controller.abort(new Error('deadline'));
        yield { kind: 'error', event: {} };
      });
      await expect(
        job(stream).handle({ turnId: id }, { signal: controller.signal }),
      ).rejects.toThrow('deadline');
      const afterAbort = await orm.em.fork().findOneOrFail(SynastryTurn, id);
      expect(afterAbort.status).toBe('pending');
      expect(afterAbort.generationOwnerId).toBeNull();
      expect(stream.mock.calls[0][1].signal).toBe(controller.signal);
      await job(async function* () {
        yield { kind: 'text_delta', event: { content: 'recovered answer' } };
      }).handle({ turnId: id });
      const em = orm.em.fork();
      expect(
        (await em.findOneOrFail(SynastryWallet, walletId)).freeTurnsRemaining,
      ).toBe(3);
      const frames = await em.find(
        SynastryStreamEvent,
        { turnId: id },
        { orderBy: { sequence: 'asc' } },
      );
      expect(
        frames
          .map((frame) => frame.content)
          .filter(Boolean)
          .join(''),
      ).toBe('recovered answer');
    });

    it('refunds a preparation failure once and permits a fresh reservation', async () => {
      const dto = await reserve();
      const failed = job(
        async function* () {},
        {},
        {
          getOrHeal: async () => {
            throw new Error('Core unavailable');
          },
        },
      );
      await failed.handle({ turnId: dto.id });
      await failed.handle({ turnId: dto.id });
      const em = orm.em.fork();
      expect(
        (await em.findOneOrFail(SynastryWallet, walletId)).freeTurnsRemaining,
      ).toBe(4);
      expect(
        await em.count(OutboxMessage, {
          type: 'synastry-reply-failed',
          subjectUserId: userId,
        }),
      ).toBe(1);
      expect((await reserve()).id).not.toBe(dto.id);
    });

    it('recovers a legacy SENDING outbox command after a relay crash and preserves the low lane', async () => {
      const em = orm.em.fork();
      const row = em.create(OutboxMessage, {
        type: 'synastry-reply',
        payload: { turnId: randomUUID() },
        status: 'SENDING',
        attempts: 0,
      });
      em.persist(row);
      await em.flush();
      const dispatch = jest.fn(async () => {});
      await new OutboxRelayTask({ ...logger, debug() {} }, orm.em.fork(), {
        dispatch,
      }).tick();
      expect(dispatch).toHaveBeenCalledWith('synastry-reply', row.payload, {
        lane: 'low',
      });
      expect(
        (await orm.em.fork().findOneOrFail(OutboxMessage, row.id)).status,
      ).toBe('SENT');
    });

    it('fences late relay failure after another tick reclaims and sends the command', async () => {
      const em = orm.em.fork();
      const row = em.create(OutboxMessage, {
        type: 'notification',
        payload: { notificationId: 'n' },
        status: 'PENDING',
        attempts: 0,
      });
      em.persist(row);
      await em.flush();
      const entered = deferred();
      const oldNetwork = deferred();
      const old = new OutboxRelayTask(
        { ...logger, debug() {} },
        orm.em.fork(),
        {
          dispatch: async () => {
            entered.resolve();
            await oldNetwork.promise;
            throw new Error('late transport failure');
          },
        },
      ).tick();
      await entered.promise;
      await orm.em
        .fork()
        .nativeUpdate(
          OutboxMessage,
          { id: row.id },
          { relayLeaseExpiresAt: new Date(0) },
        );
      const dispatch = jest.fn(async () => {});
      await new OutboxRelayTask({ ...logger, debug() {} }, orm.em.fork(), {
        dispatch,
      }).tick();
      oldNetwork.resolve();
      await old;
      const current = await orm.em.fork().findOneOrFail(OutboxMessage, row.id);
      expect(current.status).toBe('SENT');
      expect(current.attempts).toBe(0);
      expect(dispatch).toHaveBeenCalledWith('notification', row.payload);
    });

    it('does not reclaim an active relay lease', async () => {
      const em = orm.em.fork();
      em.persist(
        em.create(OutboxMessage, {
          type: 'synastry-reply',
          payload: {},
          status: 'SENDING',
          attempts: 0,
          relayOwnerId: randomUUID(),
          relayLeaseExpiresAt: new Date(Date.now() + 60_000),
        }),
      );
      await em.flush();
      const dispatch = jest.fn();
      await new OutboxRelayTask({ ...logger, debug() {} }, orm.em.fork(), {
        dispatch,
      }).tick();
      expect(dispatch).not.toHaveBeenCalled();
    });

    it('applies relay migration down/up without losing a pending command', async () => {
      await reserve();
      for (const direction of ['down', 'up']) {
        const migration = new Migration20261018090300(
          orm.em.getDriver(),
          orm.config,
        );
        await migration[direction]();
        for (const query of migration.getQueries())
          await orm.em.getConnection().execute(query);
      }
      expect(
        await orm.em
          .fork()
          .count(OutboxMessage, { type: 'synastry-reply', status: 'PENDING' }),
      ).toBe(1);
    });

    it('applies migration up/down/up without changing existing ready turns', async () => {
      const id = await ready('love');
      const migrate = async (direction) => {
        const migration = new Migration20261018090100(
          orm.em.getDriver(),
          orm.config,
        );
        await migration[direction]();
        for (const query of migration.getQueries())
          await orm.em.getConnection().execute(query);
      };
      await migrate('down');
      expect(
        (
          await orm.em
            .getConnection()
            .execute(
              'select compatibility_id from synastry_turns where id = ?',
              [id],
            )
        )[0].compatibility_id,
      ).toBe('saved-comp');
      await migrate('up');
      const current = await orm.em.fork().findOneOrFail(SynastryTurn, id);
      expect(current.compatibilityId).toBe('saved-comp');
      expect(current.generationOwnerId).toBeNull();
    });
  },
);
