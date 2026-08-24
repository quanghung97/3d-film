// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';

import { AccountAnonymizeTask } from '@/modules/users/schedules/account-anonymize.task';
import { getLoggerToken } from 'nestjs-pino';
import { pinoLoggerStub } from '../../../config/logger-stub';
import { SOFT_DELETE_WINDOW_MS } from '@/modules/auth/constants';

describe('AccountAnonymizeTask', () => {
  let task: AccountAnonymizeTask;
  let execute: jest.Mock;
  let nativeUpdate: jest.Mock;
  let logger: ReturnType<typeof pinoLoggerStub>;

  beforeEach(async () => {
    execute = jest.fn().mockResolvedValue({ affectedRows: 0 });
    nativeUpdate = jest.fn().mockResolvedValue(1);
    logger = pinoLoggerStub();

    const conn = { execute };
    // Production wraps the writes in em.transactional(cb => cb(tx)); the tx
    // exposes getConnection().execute() and nativeUpdate (subscription flip).
    // fork() returns this em.
    const forkedEm = {
      getConnection: () => conn,
      transactional: jest.fn(async (cb: (tx: unknown) => Promise<unknown>) =>
        cb({ getConnection: () => conn, nativeUpdate }),
      ),
    };
    const em = { fork: () => forkedEm };

    const moduleRef = await Test.createTestingModule({
      providers: [
        AccountAnonymizeTask,
        { provide: EntityManager, useValue: em },
        { provide: getLoggerToken('AccountAnonymizeTask'), useValue: logger },
      ],
    }).compile();

    task = moduleRef.get(AccountAnonymizeTask);
  });

  it('anonymizes expired accounts and flips their live subscriptions to EXPIRED', async () => {
    // Order: device_tokens DELETE, SELECT ids, users UPDATE.
    execute
      .mockResolvedValueOnce({ affectedRows: 0 }) // device_tokens
      .mockResolvedValueOnce([
        { id: 'u1' },
        { id: 'u2' },
        { id: 'u3' },
        { id: 'u4' },
        { id: 'u5' },
      ]) // SELECT ids
      .mockResolvedValueOnce({ affectedRows: 5 }); // users UPDATE

    await task.handleAnonymize();

    // device_tokens DELETE + SELECT ids + users UPDATE.
    expect(execute).toHaveBeenCalledTimes(3);
    // BEH-8: the anonymized users' still-live subscriptions are flipped to EXPIRED.
    expect(nativeUpdate).toHaveBeenCalledTimes(1);
    expect(nativeUpdate.mock.calls[0][2]).toEqual({
      status: 'expired',
    });

    const calls = execute.mock.calls.map(([sql, params]) => ({ sql, params }));

    const usersUpdate = calls.find((c) => c.sql.includes('UPDATE "users"'));
    expect(usersUpdate).toBeDefined();
    expect(usersUpdate.sql).toContain(
      'SET "provider_user_id" = \'del_\' || "id"::text',
    );
    expect(usersUpdate.sql).toContain('"email" = NULL');
    // Idempotency: already-anonymized rows (provider_user_id starts with del_)
    // are excluded so the task is safe to run repeatedly.
    expect(usersUpdate.sql).toContain(
      'AND "provider_user_id" NOT LIKE \'del_%\'',
    );
    expect(usersUpdate.sql).toContain('"deleted_at" < ?');

    const cutoff = usersUpdate.params[0];
    expect(cutoff).toBeInstanceOf(Date);
    const drift = Math.abs(
      Date.now() - cutoff.getTime() - SOFT_DELETE_WINDOW_MS,
    );
    expect(drift).toBeLessThan(2000); // tolerant of test execution time

    const tokenDelete = calls.find((c) =>
      c.sql.includes('DELETE FROM "device_tokens"'),
    );
    expect(tokenDelete).toBeDefined();
    expect(tokenDelete.sql).toContain('"user_id" IN');
    expect(tokenDelete.sql).toContain('SELECT "id" FROM "users"');

    expect(logger.info).toHaveBeenCalledWith('Anonymized 5 deleted accounts');
  });

  it('is idempotent: re-running only re-issues the same guarded statements', async () => {
    execute
      .mockResolvedValueOnce({ affectedRows: 0 }) // run1: device_tokens
      .mockResolvedValueOnce([{ id: 'u1' }, { id: 'u2' }]) // run1: SELECT ids
      .mockResolvedValueOnce({ affectedRows: 2 }) // run1: users UPDATE
      .mockResolvedValueOnce({ affectedRows: 0 }) // run2: device_tokens
      .mockResolvedValueOnce([]) // run2: SELECT ids (already anonymized → none)
      .mockResolvedValueOnce({ affectedRows: 0 }); // run2: users UPDATE

    await task.handleAnonymize();
    await task.handleAnonymize();

    // 3 writes per run × 2 runs.
    expect(execute).toHaveBeenCalledTimes(6);
    for (const [sql] of execute.mock.calls) {
      expect(sql).toContain('AND "provider_user_id" NOT LIKE \'del_%\'');
    }
    // Second run matches 0 rows (already anonymized) — no double logging.
    expect(logger.info).toHaveBeenCalledTimes(1);
  });

  it('swallows errors and logs without throwing', async () => {
    execute.mockRejectedValueOnce(new Error('connection lost'));

    await expect(task.handleAnonymize()).resolves.toBeUndefined();

    expect(logger.error).toHaveBeenCalledWith(
      'Account anonymize failed',
      expect.anything(),
    );
  });
});
