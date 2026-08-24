// @ts-nocheck
import { jest } from '@jest/globals';
import { AccountAnonymizeTask } from '@/modules/users/schedules/account-anonymize.task';
import { SOFT_DELETE_WINDOW_MS } from '@/modules/auth/constants';

describe('AccountAnonymizeTask', () => {
  function buildTask(
    executeImpl?: (
      sql: string,
      params: unknown[],
      method: string,
    ) => Promise<unknown>,
  ) {
    const execute = jest.fn((sql: string, params: unknown[], method: string) =>
      executeImpl
        ? executeImpl(sql, params, method)
        : Promise.resolve({ affectedRows: 3 }),
    );
    const forked = { getConnection: () => ({ execute }) };
    const em = { fork: jest.fn().mockReturnValue(forked) };
    const logger = { info: jest.fn(), error: jest.fn(), warn: jest.fn() };
    const task = new AccountAnonymizeTask(logger as any, em as any);
    return { task, execute, logger, em };
  }

  it('runs the anonymize UPDATE with the past-window cutoff and logs affected rows', async () => {
    const { task, execute, logger } = buildTask();

    await task.handleAnonymize();

    expect(execute).toHaveBeenCalledTimes(1);
    const [sql, params, method] = execute.mock.calls[0];
    expect(method).toBe('run');
    expect(sql).toContain('UPDATE "users"');
    expect(sql).toContain(`SET "provider_user_id" = 'del_' || "id"::text`);
    expect(sql).toContain('"email" = NULL');
    expect(sql).toContain('WHERE "deleted_at" IS NOT NULL');
    expect(sql).toContain('AND "deleted_at" < ?');
    expect(sql).toContain('AND "provider_user_id" NOT LIKE \'del_%\'');
    expect(params[0]).toBeInstanceOf(Date);
    const expected = new Date(Date.now() - SOFT_DELETE_WINDOW_MS);
    expect(
      Math.abs((params[0] as Date).getTime() - expected.getTime()),
    ).toBeLessThan(5000);
    expect(logger.info).toHaveBeenCalledWith('Anonymized 3 deleted accounts');
  });

  it('skips logging when no rows are affected', async () => {
    const { task, logger } = buildTask(() =>
      Promise.resolve({ affectedRows: 0 }),
    );

    await expect(task.handleAnonymize()).resolves.toBeUndefined();

    expect(logger.info).not.toHaveBeenCalled();
  });

  it('swallows and logs errors instead of throwing', async () => {
    const { task, logger } = buildTask(() => Promise.reject(new Error('boom')));

    await expect(task.handleAnonymize()).resolves.toBeUndefined();

    expect(logger.error).toHaveBeenCalledWith(
      'Account anonymize sweep failed',
      expect.any(Error),
    );
  });
});
