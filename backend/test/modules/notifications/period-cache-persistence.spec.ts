// @ts-nocheck
import { randomUUID } from 'node:crypto';
import { execFile } from 'node:child_process';
import { rm } from 'node:fs/promises';
import { join } from 'node:path';
import { promisify } from 'node:util';
import { jest } from '@jest/globals';
import { LockMode } from '@mikro-orm/core';
import { Language } from '@common/enums';
import { MikroORM } from '@mikro-orm/postgresql';
import { User, userSchema } from '@/modules/users/entities/user.entity';
import {
  BirthData,
  birthDataSchema,
} from '@/modules/identity/entities/birth-data.entity';
import {
  NotificationPeriodCache,
  notificationPeriodCacheSchema,
} from '@/modules/notifications/entities/notification-period-cache.entity';
import { VedicPeriodCacheService } from '@/modules/vedic/services/vedic-period-cache.service';
import { NotificationPlanningSubscriber } from '@/modules/notifications/subscribers/notification-planning.subscriber';

const enabled = process.env.PERIOD_CACHE_DATABASE_TEST === 'true';
if (
  enabled &&
  !process.env.DATABASE_NAME?.startsWith('lifelight_period_cache_')
) {
  throw new Error(
    'Period cache tests require a disposable lifelight_period_cache_ database.',
  );
}
const describeDatabase = enabled ? describe : describe.skip;
const execFileAsync = promisify(execFile);
const migration = 'Migration20261016130000_PeriodCachePersistence';
const languageMigration = 'Migration20261016140000_PeriodCacheLanguage';
const result = {
  pratyantardasas: [
    { planet: 'Sun', startDate: '2026-01-01', endDate: '2026-02-01' },
  ],
};
const bilingualResult = {
  pratyantardasas: [
    {
      ...result.pratyantardasas[0],
      meaning: { en: 'Natal period', vi: 'Vận trong lá số' },
    },
  ],
};

describeDatabase('Period cache persistence on PostgreSQL', () => {
  let orm, legacyBefore;
  const legacyUserId = randomUUID();
  const legacyBirthId = randomUUID();
  const legacyCacheId = randomUUID();
  const sql = (query, params = []) => orm.em.fork().execute(query, params);
  const migrate = (script, target = migration) =>
    execFileAsync('npm', ['run', script, '--', '--only', target], {
      cwd: process.cwd(),
      env: process.env,
      maxBuffer: 1024 * 1024,
    });
  const legacyRows = () =>
    Promise.all([
      sql(
        'select id, language, timezone, created_at, updated_at from users where id = ?',
        [legacyUserId],
      ),
      sql(
        'select id, owner_user_id, chart_id, chart_result, created_at, updated_at from birth_data where id = ?',
        [legacyBirthId],
      ),
      sql(
        'select id, cache_key, result, expires_at, created_at, updated_at from notification_period_caches where id = ?',
        [legacyCacheId],
      ),
    ]);
  const seedUser = async () => {
    const em = orm.em.fork();
    const user = em.create(
      User,
      { id: randomUUID(), language: 'en', timezone: 'UTC' },
      { partial: true },
    );
    await em.persist(user).flush();
    return user;
  };

  beforeAll(async () => {
    orm = await MikroORM.init({
      host: process.env.DATABASE_HOST,
      port: Number(process.env.DATABASE_PORT),
      dbName: process.env.DATABASE_NAME,
      user: process.env.DATABASE_USER,
      password: process.env.DATABASE_PASSWORD,
      entities: [userSchema, birthDataSchema, notificationPeriodCacheSchema],
      subscribers: [NotificationPlanningSubscriber],
    });
    await sql('drop schema public cascade');
    await sql('create schema public');
    await orm.schema.create();
    await sql('alter table birth_data drop column chart_result_expires_at');
    await sql('alter table birth_data drop column chart_result_language');
    await sql('alter table notification_period_caches drop column user_id');
    await sql('alter table notification_period_caches drop column language');
    await sql(
      'insert into users (id, language, timezone, created_at, updated_at) values (?, ?, ?, now(), now())',
      [legacyUserId, 'en', 'UTC'],
    );
    await sql(
      'insert into birth_data (id, owner_user_id, chart_id, chart_result, created_at, updated_at) values (?, ?, ?, ?, now(), now())',
      [
        legacyBirthId,
        legacyUserId,
        'legacy-chart',
        JSON.stringify({
          mode: 'vedic',
          signatures: [],
          dasha: {
            vimshottariDasha: {
              mahadashas: [{ meaning: { en: 'Legacy period', vi: 'Vận cũ' } }],
            },
          },
        }),
      ],
    );
    await sql(
      'insert into notification_period_caches (id, cache_key, result, expires_at, created_at, updated_at) values (?, ?, ?, ?, now(), now())',
      [
        legacyCacheId,
        'legacy-shared',
        JSON.stringify(bilingualResult),
        new Date('2099-01-01T00:00:00Z'),
      ],
    );
    legacyBefore = await legacyRows();
    await migrate('db:migration:up');
    await migrate('db:migration:up', languageMigration);
  }, 60_000);

  afterAll(async () => {
    await orm?.close(true);
    await rm(
      join(
        process.cwd(),
        'src/migrations',
        `.snapshot-${process.env.DATABASE_NAME}.json`,
      ),
      { force: true },
    );
  });

  it('preserves legacy chart/shared-cache rows and leaves freshness and owner unset', async () => {
    expect(await legacyRows()).toEqual(legacyBefore);
    expect(
      await sql('select chart_result_expires_at from birth_data where id = ?', [
        legacyBirthId,
      ]),
    ).toEqual([{ chart_result_expires_at: null }]);
    expect(
      await sql('select user_id from notification_period_caches where id = ?', [
        legacyCacheId,
      ]),
    ).toEqual([{ user_id: null }]);
  });

  it('adds and rolls back nullable language labels without changing legacy JSONB', async () => {
    expect(
      await sql('select chart_result_language from birth_data where id = ?', [
        legacyBirthId,
      ]),
    ).toEqual([{ chart_result_language: null }]);
    expect(
      await sql(
        'select language from notification_period_caches where id = ?',
        [legacyCacheId],
      ),
    ).toEqual([{ language: null }]);
    await migrate('db:migration:down', languageMigration);
    expect(await legacyRows()).toEqual(legacyBefore);
    expect(
      await sql(
        "select column_name from information_schema.columns where table_schema = 'public' and ((table_name = 'birth_data' and column_name = 'chart_result_language') or (table_name = 'notification_period_caches' and column_name = 'language'))",
      ),
    ).toEqual([]);
    await migrate('db:migration:up', languageMigration);
    expect(await legacyRows()).toEqual(legacyBefore);
  }, 120_000);

  it('persists chart freshness and owned expiry, and rejects nonexistent owners', async () => {
    const owner = await seedUser();
    const expiresAt = new Date('2099-02-03T04:05:06Z');
    const em = orm.em.fork();
    await em.nativeUpdate(
      BirthData,
      { id: legacyBirthId },
      { chartResultExpiresAt: expiresAt, chartResultLanguage: Language.EN },
    );
    await em.upsert(NotificationPeriodCache, {
      cacheKey: 'owned-expiry',
      userId: owner.id,
      language: Language.EN,
      result,
      expiresAt,
    });
    const saved = await orm.em
      .fork()
      .findOneOrFail(NotificationPeriodCache, { cacheKey: 'owned-expiry' });
    expect(saved.userId).toBe(owner.id);
    expect(saved.language).toBe(Language.EN);
    expect(saved.result).toEqual(result);
    expect(saved.expiresAt).toEqual(expiresAt);
    expect(
      (await orm.em.fork().findOneOrFail(BirthData, { id: legacyBirthId }))
        .chartResultExpiresAt,
    ).toEqual(expiresAt);
    expect(
      (await orm.em.fork().findOneOrFail(BirthData, { id: legacyBirthId }))
        .chartResultLanguage,
    ).toBe(Language.EN);
    await expect(
      orm.em.fork().upsert(NotificationPeriodCache, {
        cacheKey: 'missing-owner',
        userId: randomUUID(),
        result,
        expiresAt,
      }),
    ).rejects.toThrow(/foreign key/i);
  });

  it('cascades owned results on account deletion and keeps shared results', async () => {
    const owner = await seedUser();
    const em = orm.em.fork();
    await em.upsert(NotificationPeriodCache, {
      cacheKey: 'owned-cascade',
      userId: owner.id,
      result,
      expiresAt: new Date('2099-01-01T00:00:00Z'),
    });
    await em.nativeDelete(User, { id: owner.id });
    expect(
      await orm.em
        .fork()
        .count(NotificationPeriodCache, { cacheKey: 'owned-cascade' }),
    ).toBe(0);
    expect(
      await orm.em
        .fork()
        .count(NotificationPeriodCache, { cacheKey: 'legacy-shared' }),
    ).toBe(1);
  });

  it('shares personalized DB hits across instances, refreshes expiry and changes keys after chart sync', async () => {
    const owner = await seedUser();
    const chartResultExpiresAt = new Date('2099-02-01T00:00:00Z');
    const em = orm.em.fork();
    const birth = em.create(
      BirthData,
      { ownerUserId: owner.id, chartId: 'owned-chart', chartResultExpiresAt },
      { partial: true },
    );
    await em.persist(birth).flush();
    const corePersonalized = {
      pratyantardasas: [
        {
          ...result.pratyantardasas[0],
          meaning: { en: 'Natal house in English', vi: 'Nhà trong lá số' },
        },
      ],
    };
    const personalized = {
      pratyantardasas: [
        {
          ...result.pratyantardasas[0],
          meaning: { en: 'Natal house in English' },
        },
      ],
    };
    const vedic = {
      computePratyantardasha: jest.fn().mockResolvedValue(corePersonalized),
    };
    const first = new VedicPeriodCacheService(orm.em, vedic);
    const second = new VedicPeriodCacheService(orm.em, vedic);
    const input = {
      chartId: birth.chartId,
      antarPlanet: 'Sun',
      antarStartDate: '2026-01-01',
      antarEndDate: '2026-02-01',
    };
    const context = {
      userId: owner.id,
      chartResultExpiresAt,
      language: Language.EN,
      accountLanguage: Language.EN,
    };
    expect(await first.computePratyantardasha(input, context)).toEqual(
      personalized,
    );
    expect(await second.computePratyantardasha(input, context)).toEqual(
      personalized,
    );
    expect(vedic.computePratyantardasha).toHaveBeenCalledTimes(1);
    await em.nativeUpdate(
      NotificationPeriodCache,
      { userId: owner.id },
      { expiresAt: new Date(0) },
    );
    vedic.computePratyantardasha.mockRejectedValueOnce(
      new Error('Core unavailable'),
    );
    await expect(second.computePratyantardasha(input, context)).rejects.toThrow(
      'Core unavailable',
    );
    const stale = await orm.em
      .fork()
      .findOneOrFail(NotificationPeriodCache, { userId: owner.id });
    expect(stale.expiresAt).toEqual(new Date(0));
    expect(stale.result).toEqual(personalized);
    expect(await first.computePratyantardasha(input, context)).toEqual(
      personalized,
    );
    expect(await second.computePratyantardasha(input, context)).toEqual(
      personalized,
    );
    expect(vedic.computePratyantardasha).toHaveBeenCalledTimes(3);
    expect(
      await orm.em.fork().count(NotificationPeriodCache, { userId: owner.id }),
    ).toBe(1);
    const newStamp = new Date('2099-02-02T00:00:00Z');
    await em.nativeUpdate(
      BirthData,
      { id: birth.id },
      { chartResultExpiresAt: newStamp },
    );
    expect(
      await second.computePratyantardasha(input, {
        userId: owner.id,
        chartResultExpiresAt: newStamp,
        language: Language.EN,
        accountLanguage: Language.EN,
      }),
    ).toEqual(personalized);
    expect(vedic.computePratyantardasha).toHaveBeenCalledTimes(4);
    expect(
      await orm.em.fork().count(NotificationPeriodCache, { userId: owner.id }),
    ).toBe(2);
  });

  it('rejects a late Core response after its account is deleted', async () => {
    const owner = await seedUser();
    const em = orm.em.fork();
    await em
      .persist(
        em.create(
          BirthData,
          { ownerUserId: owner.id, chartId: 'deleted-chart' },
          { partial: true },
        ),
      )
      .flush();
    let finish, requested;
    const started = new Promise((resolve) => {
      requested = resolve;
    });
    const vedic = {
      computePratyantardasha: jest.fn(
        () =>
          new Promise((resolve) => {
            finish = resolve;
            requested();
          }),
      ),
    };
    const service = new VedicPeriodCacheService(orm.em, vedic);
    const pending = service.computePratyantardasha(
      {
        chartId: 'deleted-chart',
        antarPlanet: 'Sun',
        antarStartDate: '2026-01-01',
        antarEndDate: '2026-02-01',
      },
      { userId: owner.id, language: Language.EN, accountLanguage: Language.EN },
    );
    await started;
    await em.nativeDelete(User, { id: owner.id });
    finish(result);
    await expect(pending).rejects.toMatchObject({ status: 401 });
    expect(
      await orm.em.fork().count(NotificationPeriodCache, { userId: owner.id }),
    ).toBe(0);
  });

  it('replaces the owned language projection on header switches and preserves it on Core failure', async () => {
    const owner = await seedUser();
    const chartResultExpiresAt = new Date('2099-04-01T00:00:00Z');
    const em = orm.em.fork();
    const birth = em.create(
      BirthData,
      { ownerUserId: owner.id, chartId: 'locale-chart', chartResultExpiresAt },
      { partial: true },
    );
    await em.persist(birth).flush();
    await em.upsert(NotificationPeriodCache, {
      userId: owner.id,
      cacheKey: 'legacy-owned-language',
      result: bilingualResult,
      expiresAt: chartResultExpiresAt,
    });
    const vedic = {
      computePratyantardasha: jest.fn().mockResolvedValue(bilingualResult),
    };
    const first = new VedicPeriodCacheService(orm.em, vedic);
    const second = new VedicPeriodCacheService(orm.em, vedic);
    const input = {
      chartId: birth.chartId,
      antarPlanet: 'Sun',
      antarStartDate: '2026-01-01',
      antarEndDate: '2026-02-01',
    };
    const context = {
      userId: owner.id,
      chartResultExpiresAt,
      accountLanguage: Language.EN,
    };
    const vi = {
      pratyantardasas: [
        { ...result.pratyantardasas[0], meaning: { vi: 'Vận trong lá số' } },
      ],
    };
    const en = {
      pratyantardasas: [
        { ...result.pratyantardasas[0], meaning: { en: 'Natal period' } },
      ],
    };
    expect(
      await first.computePratyantardasha(input, {
        ...context,
        language: Language.VI,
      }),
    ).toEqual(vi);
    expect(
      await second.computePratyantardasha(input, {
        ...context,
        language: Language.VI,
      }),
    ).toEqual(vi);
    expect(vedic.computePratyantardasha).toHaveBeenCalledTimes(1);
    const original = await orm.em
      .fork()
      .findOneOrFail(NotificationPeriodCache, { userId: owner.id });
    expect(original.language).toBe(Language.VI);
    expect(original.result).toEqual(vi);
    expect(
      await orm.em.fork().count(NotificationPeriodCache, { userId: owner.id }),
    ).toBe(1);
    vedic.computePratyantardasha.mockRejectedValueOnce(
      new Error('Core unavailable'),
    );
    await expect(
      second.computePratyantardasha(input, {
        ...context,
        language: Language.EN,
      }),
    ).rejects.toThrow('Core unavailable');
    expect(
      (
        await orm.em
          .fork()
          .findOneOrFail(NotificationPeriodCache, { userId: owner.id })
      ).result,
    ).toEqual(vi);
    expect(
      await first.computePratyantardasha(input, {
        ...context,
        language: Language.EN,
      }),
    ).toEqual(en);
    expect(
      await second.computePratyantardasha(input, {
        ...context,
        language: Language.EN,
      }),
    ).toEqual(en);
    const switched = await orm.em
      .fork()
      .findOneOrFail(NotificationPeriodCache, { userId: owner.id });
    expect(switched.id).toBe(original.id);
    expect(switched.language).toBe(Language.EN);
    expect(switched.result).toEqual(en);
    expect(vedic.computePratyantardasha).toHaveBeenCalledTimes(3);
    expect(
      await first.computePratyantardasha(input, {
        ...context,
        language: Language.VI,
      }),
    ).toEqual(vi);
    expect(vedic.computePratyantardasha).toHaveBeenCalledTimes(4);
    expect(
      await orm.em.fork().count(NotificationPeriodCache, { userId: owner.id }),
    ).toBe(1);
    expect(
      (await orm.em.fork().findOneOrFail(User, { id: owner.id })).language,
    ).toBe(Language.EN);
  });

  it('rejects an old language response after the persisted account language changes', async () => {
    const owner = await seedUser();
    const em = orm.em.fork();
    await em
      .persist(
        em.create(
          BirthData,
          { ownerUserId: owner.id, chartId: 'language-race-chart' },
          { partial: true },
        ),
      )
      .flush();
    let finish, requested;
    const started = new Promise((resolve) => {
      requested = resolve;
    });
    const vedic = {
      computePratyantardasha: jest.fn(
        () =>
          new Promise((resolve) => {
            finish = resolve;
            requested();
          }),
      ),
    };
    const service = new VedicPeriodCacheService(orm.em, vedic);
    const pending = service.computePratyantardasha(
      {
        chartId: 'language-race-chart',
        antarPlanet: 'Sun',
        antarStartDate: '2026-01-01',
        antarEndDate: '2026-02-01',
      },
      { userId: owner.id, language: Language.EN, accountLanguage: Language.EN },
    );
    await started;
    await em.nativeUpdate(User, { id: owner.id }, { language: Language.VI });
    finish(bilingualResult);
    await expect(pending).rejects.toMatchObject({ status: 409 });
    expect(
      await orm.em.fork().count(NotificationPeriodCache, { userId: owner.id }),
    ).toBe(0);
  });

  it('completes a cache miss while chart refresh invalidates its notification plan', async () => {
    const owner = await seedUser();
    const oldStamp = new Date('2099-03-01T00:00:00Z');
    const newStamp = new Date('2099-03-02T00:00:00Z');
    const em = orm.em.fork();
    const birth = em.create(
      BirthData,
      {
        ownerUserId: owner.id,
        chartId: 'concurrent-chart',
        chartResult: { mode: 'vedic' },
        chartResultExpiresAt: oldStamp,
      },
      { partial: true },
    );
    await em.persist(birth).flush();
    const deferred = () => {
      let resolve;
      const promise = new Promise((done) => {
        resolve = done;
      });
      return { promise, resolve };
    };
    const birthLocked = deferred();
    const userLocked = deferred();
    const allowChartRead = deferred();
    let homePid, cachePid;
    const scoped = orm.em.fork();
    const transact = scoped.transactional.bind(scoped);
    scoped.transactional = (callback) =>
      transact(async (tx) => {
        [{ pid: cachePid }] = await tx.execute(
          'select pg_backend_pid() as pid',
        );
        const findOne = tx.findOne.bind(tx);
        tx.findOne = async (entity, where, options) => {
          const row = await findOne(entity, where, options);
          if (entity === User) {
            userLocked.resolve();
            await allowChartRead.promise;
          }
          return row;
        };
        return callback(tx);
      });
    const vedic = {
      computePratyantardasha: jest.fn().mockResolvedValue(result),
    };
    const service = new VedicPeriodCacheService({ fork: () => scoped }, vedic);
    const homeRefresh = orm.em.fork().transactional(async (tx) => {
      [{ pid: homePid }] = await tx.execute('select pg_backend_pid() as pid');
      const current = await tx.findOneOrFail(
        BirthData,
        { id: birth.id },
        { lockMode: LockMode.PESSIMISTIC_WRITE },
      );
      birthLocked.resolve();
      await userLocked.promise;
      current.chartResult = { mode: 'vedic', signatures: [] };
      current.chartResultExpiresAt = newStamp;
      await tx.flush();
    });
    await birthLocked.promise;
    const input = {
      chartId: birth.chartId,
      antarPlanet: 'Sun',
      antarStartDate: '2026-01-01',
      antarEndDate: '2026-02-01',
    };
    const cacheMiss = service.computePratyantardasha(input, {
      userId: owner.id,
      chartResultExpiresAt: oldStamp,
      language: Language.EN,
      accountLanguage: Language.EN,
    });
    await userLocked.promise;
    let blocked = false;
    const deadline = Date.now() + 3000;
    try {
      do {
        [{ blocked }] = await sql(
          'select ?::integer = any(pg_blocking_pids(?::integer)) as blocked',
          [cachePid, homePid],
        );
        if (!blocked) await new Promise((resolve) => setTimeout(resolve, 5));
      } while (!blocked && Date.now() < deadline);
    } finally {
      allowChartRead.resolve();
    }
    const completed = await Promise.allSettled([homeRefresh, cacheMiss]);
    expect(blocked).toBe(true);
    expect(completed.filter((entry) => entry.status === 'rejected')).toEqual(
      [],
    );
    expect(
      (await orm.em.fork().findOneOrFail(BirthData, { id: birth.id }))
        .chartResultExpiresAt,
    ).toEqual(newStamp);
    const next = new VedicPeriodCacheService(orm.em, vedic);
    expect(
      await next.computePratyantardasha(input, {
        userId: owner.id,
        chartResultExpiresAt: newStamp,
        language: Language.EN,
        accountLanguage: Language.EN,
      }),
    ).toEqual(result);
    expect(vedic.computePratyantardasha).toHaveBeenCalledTimes(2);
    expect(
      await orm.em.fork().count(NotificationPeriodCache, { userId: owner.id }),
    ).toBe(2);
  }, 15_000);

  it('rolls back without orphaning owned results and can reapply safely', async () => {
    const beforeRollback = await legacyRows();
    expect(
      await orm.em
        .fork()
        .count(NotificationPeriodCache, { cacheKey: 'owned-expiry' }),
    ).toBe(1);
    await migrate('db:migration:down');
    expect(await legacyRows()).toEqual(beforeRollback);
    expect(
      await sql(
        'select cache_key from notification_period_caches order by cache_key',
      ),
    ).toEqual([{ cache_key: 'legacy-shared' }]);
    expect(
      await sql(
        "select column_name from information_schema.columns where table_schema = 'public' and ((table_name = 'birth_data' and column_name = 'chart_result_expires_at') or (table_name = 'notification_period_caches' and column_name = 'user_id'))",
      ),
    ).toEqual([]);
    await migrate('db:migration:up');
    expect(await legacyRows()).toEqual(beforeRollback);
  }, 120_000);
});
