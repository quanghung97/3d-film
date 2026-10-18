// @ts-nocheck
import { randomUUID } from 'node:crypto';
import { jest } from '@jest/globals';
import { MikroORM } from '@mikro-orm/postgresql';
import { Migration20261018090200 } from '@/migrations/Migration20261018090200';
import { lifeMapGenerationLeaseSchema } from '@/modules/life-map/entities/life-map-generation-lease.entity';
import { LifeMapGenerationLeaseService } from '@/modules/life-map/services/life-map-generation-lease.service';

const requested = process.env.LIFE_MAP_LEASE_TEST_DATABASE === 'true';
if (
  requested &&
  process.env.DATABASE_NAME !== 'lifelight_generation_perf_20261018'
) {
  throw new Error(
    'LifeMap lease tests require the disposable lifelight_generation_perf_20261018 database.',
  );
}
const describeDatabase = requested ? describe : describe.skip;

describeDatabase('LifeMap generation lease PostgreSQL integration', () => {
  let orm;
  let migration;
  let connection;

  beforeAll(async () => {
    orm = await MikroORM.init({
      host: process.env.DATABASE_HOST ?? 'localhost',
      port: Number(process.env.DATABASE_PORT ?? 5432),
      user: process.env.DATABASE_USER ?? 'postgres',
      password: process.env.DATABASE_PASSWORD ?? 'postgres',
      dbName: process.env.DATABASE_NAME,
      entities: [lifeMapGenerationLeaseSchema],
      pool: { min: 0, max: 4 },
    });
    connection = orm.em.getConnection();
    await connection.execute(
      'create table lease_test_results (key text primary key, content text not null)',
    );
    await connection.execute(
      "insert into lease_test_results values ('existing', 'preserved')",
    );
    migration = new Migration20261018090200(orm.em.getDriver(), orm.config);
    migration.up();
    for (const sql of migration.getQueries()) await connection.execute(sql);
  });

  afterAll(async () => {
    if (!orm) return;
    try {
      if (migration) {
        migration.reset();
        migration.down();
        for (const sql of migration.getQueries()) await connection.execute(sql);
        const rows = await connection.execute(
          "select content from lease_test_results where key = 'existing'",
        );
        expect(rows).toEqual([{ content: 'preserved' }]);
      }
    } finally {
      await connection.execute('drop table if exists lease_test_results');
      await orm.close(true);
    }
  });

  const cached = (key) => async (em) => {
    const rows = await em
      .getConnection()
      .execute(
        'select key as id, content from lease_test_results where key = ?',
        [key],
      );
    return rows[0] ?? null;
  };
  const persist = (key) => async (tx, content) => {
    await tx
      .getConnection()
      .execute(
        'insert into lease_test_results (key, content) values (?, ?)',
        [key, content],
        'all',
        tx.getTransactionContext(),
      );
    return { id: key, content };
  };

  it('elects one provider across four independent replicas and exposes no long transaction during generation', async () => {
    const key = 'a'.repeat(64);
    let release;
    let started;
    const held = new Promise<string>((resolve) => {
      release = resolve;
    });
    const start = new Promise<void>((resolve) => {
      started = resolve;
    });
    const generate = jest.fn(async () => {
      started();
      return held;
    });
    const replicas = Array.from(
      { length: 4 },
      () => new LifeMapGenerationLeaseService(orm.em),
    );
    const running = replicas.map((service) =>
      service.run(key, cached(key), generate, persist(key)),
    );
    await start;
    const sessions = await connection.execute(
      "select count(*)::integer as count from pg_stat_activity where datname = current_database() and state = 'idle in transaction'",
    );
    expect(sessions[0].count).toBe(0);
    release('One durable result');
    const results = await Promise.all(running);
    expect(generate).toHaveBeenCalledTimes(1);
    expect(results.every((row) => row.content === 'One durable result')).toBe(
      true,
    );
    expect(
      await connection.execute('select key from life_map_generation_leases'),
    ).toEqual([]);
  });

  it('reclaims an expired process lease and refuses publication after another owner takes over', async () => {
    const key = 'b'.repeat(64);
    await connection.execute(
      "insert into life_map_generation_leases values (?, ?, now() - interval '1 second')",
      [key, randomUUID()],
    );
    const service = new LifeMapGenerationLeaseService(orm.em);
    expect(
      await service.run(
        key,
        cached(key),
        async () => 'Recovered after crash',
        persist(key),
      ),
    ).toMatchObject({ content: 'Recovered after crash' });
    const staleKey = 'c'.repeat(64);
    const successor = randomUUID();
    const write = jest.fn(persist(staleKey));
    await expect(
      service.run(
        staleKey,
        cached(staleKey),
        async () => {
          await connection.execute(
            'update life_map_generation_leases set owner = ? where key = ?',
            [successor, staleKey],
          );
          return 'Stale result';
        },
        write,
      ),
    ).rejects.toMatchObject({ code: 'AI-001' });
    expect(write).not.toHaveBeenCalled();
    expect(
      await connection.execute(
        'select owner from life_map_generation_leases where key = ?',
        [staleKey],
      ),
    ).toEqual([{ owner: successor }]);
  });

  it('rolls back a failed publication and immediately frees the lease for retry', async () => {
    const key = 'd'.repeat(64);
    const service = new LifeMapGenerationLeaseService(orm.em);
    await expect(
      service.run(
        key,
        cached(key),
        async () => 'Failed write',
        async (tx, content) => {
          await persist(key)(tx, content);
          throw new Error('publication failed');
        },
      ),
    ).rejects.toThrow('publication failed');
    expect(await cached(key)(orm.em)).toBeNull();
    expect(
      await connection.execute(
        'select key from life_map_generation_leases where key = ?',
        [key],
      ),
    ).toEqual([]);
    expect(
      await service.run(
        key,
        cached(key),
        async () => 'Retry succeeds',
        persist(key),
      ),
    ).toMatchObject({ content: 'Retry succeeds' });
  });
});
