// @ts-nocheck
import { jest } from '@jest/globals';
import { PgQuotaStore } from '@/common/quota/pg-quota-store';

describe('PgQuotaStore', () => {
  function buildStore(
    executeImpl?: (sql: string, params?: unknown[]) => Promise<unknown[]>,
  ) {
    const execute = jest.fn((sql: string, params?: unknown[]) =>
      executeImpl ? executeImpl(sql, params) : Promise.resolve([]),
    );
    const em = { getConnection: () => ({ execute }) };
    const store = new PgQuotaStore(em as any);
    return { store, execute };
  }

  it('get() reads from the quota_counters table (plural)', async () => {
    const { store, execute } = buildStore(() =>
      Promise.resolve([{ count: 3 }]),
    );

    const result = await store.get('rate:user-1');

    expect(result).toBe(3);
    expect(execute).toHaveBeenCalledTimes(1);
    const [sql, params] = execute.mock.calls[0];
    expect(sql).toContain('quota_counters');
    expect(params).toEqual(['rate:user-1']);
  });

  it('get() returns 0 when no row exists', async () => {
    const { store } = buildStore(() => Promise.resolve([]));

    await expect(store.get('missing')).resolves.toBe(0);
  });

  it('incr() upserts into quota_counters and returns the new count', async () => {
    const { store, execute } = buildStore(() =>
      Promise.resolve([{ count: 1 }]),
    );

    const result = await store.incr('rate:user-1');

    expect(result).toBe(1);
    const [sql] = execute.mock.calls[0];
    expect(sql).toContain('INSERT INTO quota_counters');
  });

  it('decr() upserts into quota_counters and returns the new count', async () => {
    const { store, execute } = buildStore(() =>
      Promise.resolve([{ count: -1 }]),
    );

    const result = await store.decr('rate:user-1');

    expect(result).toBe(-1);
    const [sql] = execute.mock.calls[0];
    expect(sql).toContain('INSERT INTO quota_counters');
  });
});
