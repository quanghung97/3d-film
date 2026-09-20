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
  it('executes through a supplied transaction manager instead of the ambient manager', async () => {
    const ambient = makeEm({ insert: [{ count: 99 }] });
    const transactionExecute = jest.fn().mockResolvedValue([{ count: 1 }]);
    const transactionContext = { id: 'tx-context' };
    const tx = {
      getConnection: () => ({ execute: transactionExecute }),
      getTransactionContext: () => transactionContext,
    };
    const store = new PgQuotaStore(ambient.em);

    const result = await store.incr(
      'quota:u1:conversation-daily:20260616',
      tx as never,
    );

    expect(result).toBe(1);
    expect(ambient.execute).not.toHaveBeenCalled();
    expect(transactionExecute).toHaveBeenCalledWith(
      expect.stringContaining('INSERT INTO quota_counters'),
      ['quota:u1:conversation-daily:20260616'],
      'all',
      transactionContext,
    );
  });

  it('incr upserts the current-day row and returns the count, with no inline cleanup query', async () => {
    const { em, execute } = makeEm({ insert: [{ count: 1 }] });
    const store = new PgQuotaStore(em);

    const result = await store.incr('quota:u1:story:20260616');

    expect(result).toBe(1);
    // Only the INSERT ... ON CONFLICT upsert — no DELETE on the hot path.
    expect(execute).toHaveBeenCalledTimes(1);
    expect(execute.mock.calls[0][0]).toContain('INSERT INTO quota_counters');
    expect(execute.mock.calls[0][0]).toContain('ON CONFLICT (key)');
  });

  it('expire is a no-op — it issues no query', async () => {
    const { em, execute } = makeEm({});
    const store = new PgQuotaStore(em);

    await store.expire('quota:u1:story:20260616', 3600);

    expect(execute).not.toHaveBeenCalled();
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
