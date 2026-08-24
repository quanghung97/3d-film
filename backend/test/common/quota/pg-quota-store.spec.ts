// @ts-nocheck
import { jest } from '@jest/globals';
import { PgQuotaStore } from '@/common/quota/pg-quota-store';

function makeExecute(rowsBySql) {
  return jest.fn((sql: string) => {
    if (sql.includes('INSERT INTO quota_counters'))
      return Promise.resolve(rowsBySql.insert ?? []);
    if (sql.includes('FROM quota_counters'))
      return Promise.resolve(rowsBySql.select ?? []);
    if (sql.includes('UPDATE quota_counters'))
      return Promise.resolve(rowsBySql.update ?? []);
    return Promise.resolve([]);
  });
}

function makeEm(rowsBySql) {
  const execute = makeExecute(rowsBySql);
  const em: any = {
    getConnection: () => ({ execute }),
  };
  return { em, execute };
}

describe('PgQuotaStore', () => {
  it('incr purges older-day rows for the same prefix, then upserts and returns the count', async () => {
    const { em, execute } = makeEm({ insert: [{ count: 1 }] });
    const store = new PgQuotaStore(em);

    const result = await store.incr('quota:u1:story:20260616');

    expect(result).toBe(1);
    // DELETE (purge expired) + INSERT (upsert current day) = two statements.
    expect(execute).toHaveBeenCalledTimes(2);
    expect(execute.mock.calls[0][0]).toContain('DELETE FROM quota_counters');
    // Only rows sharing `quota:u1:story:` with a day older than 20260616 are deleted.
    expect(execute.mock.calls[0][1]).toEqual([
      'quota:u1:story:%',
      'quota:u1:story:20260616',
    ]);
    expect(execute.mock.calls[1][0]).toContain('INSERT INTO quota_counters');
    expect(execute.mock.calls[1][0]).toContain('ON CONFLICT (key)');
  });

  it('decr returns the decremented count', async () => {
    const { em, execute } = makeEm({ insert: [{ count: -1 }] });
    const store = new PgQuotaStore(em);

    const result = await store.decr('k');

    expect(result).toBe(-1);
    expect(execute).toHaveBeenCalledTimes(1);
    expect(execute.mock.calls[0][0]).toContain('INSERT INTO quota_counters');
    expect(execute.mock.calls[0][0]).toContain('VALUES (?, -1)');
  });

  it('get returns the count when a row exists', async () => {
    const { em, execute } = makeEm({ select: [{ count: 5 }] });
    const store = new PgQuotaStore(em);

    const result = await store.get('k');

    expect(result).toBe(5);
    const sql = execute.mock.calls[0][0];
    expect(sql).toContain('SELECT count');
    expect(sql).toContain('FROM quota_counters');
    expect(sql).not.toContain('FROM quota_counter\n');
    expect(sql).not.toContain('FROM quota_counter WHERE');
  });

  it('get returns 0 when no row exists', async () => {
    const { em, execute } = makeEm({ select: [] });
    const store = new PgQuotaStore(em);

    const result = await store.get('k');

    expect(result).toBe(0);
    const sql = execute.mock.calls[0][0];
    expect(sql).toContain('FROM quota_counters');
  });
});
