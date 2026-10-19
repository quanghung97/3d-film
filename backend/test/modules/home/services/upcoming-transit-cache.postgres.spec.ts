// @ts-nocheck
import { randomUUID } from 'node:crypto';
import { jest } from '@jest/globals';
import { MikroORM } from '@mikro-orm/postgresql';

import { Migration20261019015149_HomeUpcomingCache } from '@/migrations/Migration20261019015149_HomeUpcomingCache';
import { AccountDeletionState } from '@/modules/account-deletion/enums';
import { User, userSchema } from '@/modules/users/entities/user.entity';
import {
  HomeUpcomingTransitCache,
  homeUpcomingTransitCacheSchema,
} from '@/modules/home/entities/home-upcoming-transit-cache.entity';
import { UpcomingTransitCacheService } from '@/modules/home/services/upcoming-transit-cache.service';

const enabled = process.env.HOME_UPCOMING_CACHE_DATABASE_TEST === 'true';
if (
  enabled &&
  !process.env.DATABASE_NAME?.startsWith('lifelight_upcoming_cache_')
) {
  throw new Error(
    'Home upcoming cache tests require a disposable lifelight_upcoming_cache_ database.',
  );
}
const describeDatabase = enabled ? describe : describe.skip;

function deferred() {
  let resolve;
  const promise = new Promise<void>((done) => {
    resolve = done;
  });
  return { promise, resolve };
}

function response() {
  return { cards: [], asOf: new Date().toISOString(), empty: true };
}

const request = {
  customerId: 'customer-1',
  chartId: 'chart-1',
  mode: 'vedic',
  currentTimezone: 'UTC',
  language: 'en',
  horizonDays: 30,
};

describeDatabase('Home upcoming cache PostgreSQL integration', () => {
  let orm, replica, userId;
  const sql = (query, params = []) =>
    orm.em.fork().getConnection().execute(query, params);
  const service = () => new UpcomingTransitCacheService(orm.em.fork());
  const secondService = () =>
    new UpcomingTransitCacheService(replica.em.fork());
  const rows = () => orm.em.fork().find(HomeUpcomingTransitCache, { userId });

  beforeAll(async () => {
    const config = {
      host: process.env.DATABASE_HOST ?? 'localhost',
      port: Number(process.env.DATABASE_PORT ?? 5432),
      user: process.env.DATABASE_USER ?? 'postgres',
      password: process.env.DATABASE_PASSWORD ?? 'postgres',
      dbName: process.env.DATABASE_NAME,
      entities: [userSchema, homeUpcomingTransitCacheSchema],
      pool: { min: 0, max: 4 },
    };
    orm = await MikroORM.init(config);
    await sql('drop schema public cascade');
    await sql('create schema public');
    await orm.schema.create();
    replica = await MikroORM.init(config);
  }, 30_000);

  beforeEach(async () => {
    await sql('truncate table home_upcoming_transit_caches, users cascade');
    userId = randomUUID();
    const em = orm.em.fork();
    em.persist(
      em.create(
        User,
        { id: userId, language: 'en', timezone: 'UTC' },
        { partial: true },
      ),
    );
    await em.flush();
  });

  afterAll(async () => {
    await replica?.close(true);
    await orm?.close(true);
  });

  it('coalesces a cold miss across independent instances and persists empty results for a new instance', async () => {
    const started = deferred();
    const release = deferred();
    const result = response();
    const fetch = jest.fn(async () => {
      started.resolve();
      await release.promise;
      return result;
    });
    const first = service().getOrFetch(userId, 0, request, fetch);
    await started.promise;
    const second = secondService().getOrFetch(userId, 0, request, fetch);
    let waiting = 0;
    try {
      const deadline = Date.now() + 5_000;
      do {
        const locks = await sql(
          `select count(*)::integer as count from pg_locks l
           join pg_stat_activity a on a.pid = l.pid
           where a.datname = current_database()
             and l.locktype = 'advisory' and not l.granted`,
        );
        waiting = locks[0].count;
        if (waiting) break;
        await new Promise((resolve) => setTimeout(resolve, 10));
      } while (Date.now() < deadline);
    } finally {
      release.resolve();
    }
    expect(await Promise.all([first, second])).toEqual([result, result]);
    expect(waiting).toBeGreaterThan(0);
    expect(fetch).toHaveBeenCalledTimes(1);

    const neverFetch = jest.fn();
    expect(
      await secondService().getOrFetch(userId, 0, request, neverFetch),
    ).toEqual(result);
    expect(neverFetch).not.toHaveBeenCalled();
    expect(await rows()).toHaveLength(1);
  });

  it('isolates source revisions and every Core request context in durable keys', async () => {
    const fetch = jest.fn(async () => response());
    const cache = service();
    await cache.getOrFetch(userId, 0, request, fetch);
    for (const changed of [
      { language: 'vi' },
      { chartId: 'chart-2' },
      { customerId: 'customer-2' },
      { mode: 'western' },
      { currentTimezone: 'Asia/Ho_Chi_Minh' },
      { horizonDays: 60 },
    ]) {
      await cache.getOrFetch(userId, 0, { ...request, ...changed }, fetch);
    }
    await orm.em
      .fork()
      .nativeUpdate(User, { id: userId }, { notificationPlanVersion: 1 });
    await secondService().getOrFetch(userId, 1, request, fetch);
    expect(fetch).toHaveBeenCalledTimes(8);
    expect(await rows()).toHaveLength(8);
  });

  it('refreshes an expired row and retains the unique cache key', async () => {
    const firstResult = response();
    const nextResult = { ...response(), asOf: '2026-10-20T00:00:00.000Z' };
    const fetch = jest
      .fn()
      .mockResolvedValueOnce(firstResult)
      .mockResolvedValueOnce(nextResult);
    await service().getOrFetch(userId, 0, request, fetch);
    const [before] = await rows();
    await orm.em
      .fork()
      .nativeUpdate(
        HomeUpcomingTransitCache,
        { id: before.id },
        { expiresAt: new Date(Date.now() - 1_000) },
      );
    expect(await secondService().getOrFetch(userId, 0, request, fetch)).toEqual(
      nextResult,
    );
    const [after] = await rows();
    expect(after.id).toBe(before.id);
    expect(after.cacheKey).toBe(before.cacheKey);
    expect(after.expiresAt.getTime()).toBeGreaterThan(Date.now());
    expect(fetch).toHaveBeenCalledTimes(2);
  });

  it('keeps an identical Core request isolated by account owner', async () => {
    const otherUserId = randomUUID();
    const em = replica.em.fork();
    em.persist(
      em.create(
        User,
        { id: otherUserId, language: 'en', timezone: 'UTC' },
        { partial: true },
      ),
    );
    await em.flush();
    const fetch = jest.fn(async () => response());
    await service().getOrFetch(userId, 0, request, fetch);
    await secondService().getOrFetch(otherUserId, 0, request, fetch);
    expect(fetch).toHaveBeenCalledTimes(2);
    expect(await rows()).toHaveLength(1);
    expect(
      await orm.em.fork().count(HomeUpcomingTransitCache, {
        userId: otherUserId,
      }),
    ).toBe(1);
  });

  it('rolls back a failed fetch and releases its advisory lock for another instance', async () => {
    const failure = new Error('Core unavailable');
    await expect(
      service().getOrFetch(userId, 0, request, async () => {
        throw failure;
      }),
    ).rejects.toBe(failure);
    expect(await rows()).toEqual([]);
    const result = response();
    const fetch = jest.fn(async () => result);
    expect(await secondService().getOrFetch(userId, 0, request, fetch)).toEqual(
      result,
    );
    expect(fetch).toHaveBeenCalledTimes(1);
    const locks = await sql(
      `select count(*)::integer as count from pg_locks l
       join pg_stat_activity a on a.pid = l.pid
       where a.datname = current_database() and l.locktype = 'advisory'`,
    );
    expect(locks[0].count).toBe(0);
  });

  it('enforces the owner foreign key and cascades persisted results on user deletion', async () => {
    await service().getOrFetch(userId, 0, request, async () => response());
    const [cached] = await rows();
    await expect(
      orm.em
        .fork()
        .nativeUpdate(
          HomeUpcomingTransitCache,
          { id: cached.id },
          { userId: randomUUID() },
        ),
    ).rejects.toMatchObject({ code: '23503' });
    await orm.em.fork().nativeDelete(User, { id: userId });
    expect(await rows()).toEqual([]);
  });

  it.each([
    [
      'account deletion',
      { deletionState: AccountDeletionState.DELETION_PENDING },
      'AUTH-009',
    ],
    ['source revision change', { notificationPlanVersion: 1 }, 'RES-002'],
  ])(
    'does not publish a response captured before %s',
    async (_name, change, code) => {
      const fetch = jest.fn(async () => {
        await replica.em.fork().nativeUpdate(User, { id: userId }, change);
        return response();
      });
      await expect(
        service().getOrFetch(userId, 0, request, fetch),
      ).rejects.toMatchObject({ code });
      expect(fetch).toHaveBeenCalledTimes(1);
      expect(await rows()).toEqual([]);
    },
  );

  it('does not recreate a cache when the account is removed during the Core call', async () => {
    await expect(
      service().getOrFetch(userId, 0, request, async () => {
        await replica.em.fork().nativeDelete(User, { id: userId });
        return response();
      }),
    ).rejects.toMatchObject({ code: 'AUTH-009' });
    expect(await rows()).toEqual([]);
  });

  it('applies and rolls back the additive migration without changing an existing user', async () => {
    const legacyUser = await sql('select * from users where id = ?', [userId]);
    const migration = new Migration20261019015149_HomeUpcomingCache(
      orm.em.getDriver(),
      orm.config,
    );
    const apply = async (direction) => {
      migration.reset();
      await migration[direction]();
      for (const statement of migration.getQueries()) await sql(statement);
    };
    await sql('drop table home_upcoming_transit_caches');
    await apply('up');
    await service().getOrFetch(userId, 0, request, async () => response());
    const [cached] = await rows();
    await sql(
      `insert into home_upcoming_transit_caches
         (id, created_at, updated_at, user_id, cache_key, response, fetched_at, expires_at)
       select gen_random_uuid(), now(), now(), ?, md5(series::text), ?::jsonb,
              now(), now() + interval '24 hours'
       from generate_series(1, 2000) series`,
      [userId, JSON.stringify(response())],
    );
    await sql('analyze home_upcoming_transit_caches');
    const plan = await sql(
      `explain (format json) select response from home_upcoming_transit_caches
       where user_id = ? and cache_key = ? and fetched_at <= now() and expires_at > now()`,
      [userId, cached.cacheKey],
    );
    expect(JSON.stringify(plan)).toContain(
      'home_upcoming_transit_caches_cache_key_unique',
    );
    await apply('down');
    expect(await sql('select * from users where id = ?', [userId])).toEqual(
      legacyUser,
    );
    expect(
      await sql(
        "select to_regclass('public.home_upcoming_transit_caches') as name",
      ),
    ).toEqual([{ name: null }]);
    await apply('up');
  });
});
