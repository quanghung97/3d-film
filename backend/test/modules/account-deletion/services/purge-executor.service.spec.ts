// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';

import { PurgeExecutorService } from '@/modules/account-deletion/services/purge-executor.service';
import { ResidueCheckerService } from '@/modules/account-deletion/services/residue-checker.service';
import { PurgePhase } from '@/modules/account-deletion/registry/data-disposition.registry';
import { DeletionRequestState } from '@/modules/account-deletion/enums';
import { AccountDeletionRequest } from '@/modules/account-deletion/entities/account-deletion-request.entity';
import { mockPinoLoggers } from '../../../config/logger-stub';

/**
 * The async purge.
 *
 * Two invariants dominate every test here:
 *
 * 1. The `users` row is deleted LAST, and only after the residue checker
 *    certifies. `DELETE FROM users` succeeds against this schema and orphans
 *    33 tables, so nothing but this ordering prevents silent data retention.
 *
 * 2. Attribution is STAMPED BEFORE domain rows are deleted. Two infrastructure
 *    payload shapes carry identity only indirectly (via turnId /
 *    assistantMessageId), so deleting conversations or synastry turns first
 *    would destroy the only path to ownership — the purge would erase its own
 *    evidence and leave rows that can never be attributed to anyone.
 */
describe('PurgeExecutorService.purge', () => {
  const USER_ID = 'user-uuid-1';
  const REQUEST_ID = 'request-uuid-1';

  let residue: { verify: jest.Mock };

  function buildEm(request: unknown = undefined) {
    const phaseLog: string[] = [];
    const deletedTables: string[] = [];
    let usersDeleted = false;

    const row = request ?? {
      id: REQUEST_ID,
      userId: USER_ID,
      state: DeletionRequestState.PENDING,
      attempts: 0,
    };

    const txEm = {
      findOne: jest.fn(() => Promise.resolve(row)),
      flush: jest.fn(() => Promise.resolve()),
      getConnection: () => ({
        execute: jest.fn((sql: string) => {
          const match = /delete\s+from\s+"?([a-z_]+)"?/i.exec(sql);
          if (match) {
            deletedTables.push(match[1]);
            if (match[1] === 'users') usersDeleted = true;
          }
          const upd = /update\s+"?([a-z_]+)"?/i.exec(sql);
          if (upd) deletedTables.push(`update:${upd[1]}`);
          return Promise.resolve([]);
        }),
      }),
    };

    txEm.execute = txEm.getConnection().execute;
    const em = {
      transactional: jest.fn((cb: (tx: unknown) => unknown) => cb(txEm)),
      findOne: jest.fn(() => Promise.resolve(row)),
      flush: jest.fn(() => Promise.resolve()),
      // The executor issues its phase SQL on the ambient EM (each phase is its
      // own short transaction), so the connection must be reachable here too.
      getConnection: txEm.getConnection,
      execute: txEm.execute,
    };
    return {
      em,
      row,
      phaseLog,
      deletedTables,
      usersDeleted: () => usersDeleted,
    };
  }

  const buildService = async (em: unknown, enabled = true) => {
    const moduleRef = await Test.createTestingModule({
      providers: [
        PurgeExecutorService,
        { provide: EntityManager, useValue: em },
        { provide: ResidueCheckerService, useValue: residue },
        {
          provide: 'APP_CONFIG',
          useValue: { accountDeletion: { purgeEnabled: enabled } },
        },
        ...mockPinoLoggers('PurgeExecutorService'),
      ],
    }).compile();
    return moduleRef.get(PurgeExecutorService);
  };

  beforeEach(() => {
    residue = {
      verify: jest.fn(() => Promise.resolve({ clean: true, residues: [] })),
    };
  });

  it('rejects synchronous deletion when purge is disabled', async () => {
    const { em, deletedTables } = buildEm();
    const service = await buildService(em, false);
    await expect(service.purgeInTransaction(REQUEST_ID, em)).rejects.toThrow();
    expect(deletedTables).toEqual([]);
  });

  it('uses the supplied transaction for erasure and residue certification', async () => {
    const ambient = buildEm();
    const tx = buildEm();
    const service = await buildService(ambient.em);
    await service.purgeInTransaction(REQUEST_ID, tx.em);
    expect(ambient.deletedTables).toEqual([]);
    expect(tx.usersDeleted()).toBe(true);
    expect(residue.verify).toHaveBeenCalledWith(USER_ID, tx.em);
  });

  it('stamps infrastructure attribution BEFORE deleting any domain rows', async () => {
    const { em, deletedTables } = buildEm();
    const service = await buildService(em);

    await service.purge(REQUEST_ID);

    const stampIndex = deletedTables.findIndex((t) =>
      t.startsWith('update:outbox_messages'),
    );
    const conversationIndex = deletedTables.indexOf('conversations');
    expect(stampIndex).toBeGreaterThanOrEqual(0);
    expect(conversationIndex).toBeGreaterThanOrEqual(0);
    expect(stampIndex).toBeLessThan(conversationIndex);
  });

  it('deletes the users row LAST of all tables', async () => {
    const { em, deletedTables } = buildEm();
    const service = await buildService(em);

    await service.purge(REQUEST_ID);

    expect(deletedTables[deletedTables.length - 1]).toBe('users');
  });

  it('deletes children before parents within the conversation subtree', async () => {
    // stream_events replicates the whole AI reply; purging messages first
    // would orphan it and leave a reconstructable transcript.
    const { em, deletedTables } = buildEm();
    const service = await buildService(em);

    await service.purge(REQUEST_ID);

    expect(deletedTables.indexOf('stream_events')).toBeLessThan(
      deletedTables.indexOf('messages'),
    );
    expect(deletedTables.indexOf('messages')).toBeLessThan(
      deletedTables.indexOf('conversations'),
    );
  });

  it('does NOT delete the users row when the residue check fails', async () => {
    residue.verify.mockResolvedValue({
      clean: false,
      residues: [{ table: 'journal_entries', rows: 1 }],
    });
    const { em, usersDeleted, row } = buildEm();
    const service = await buildService(em);

    await expect(service.purge(REQUEST_ID)).rejects.toThrow(
      'residue check failed',
    );

    expect(row.lastError ?? '').not.toMatch(/is not a function|undefined/);
    expect(usersDeleted()).toBe(false);
    expect(row.state).toBe(DeletionRequestState.RESIDUE_FAILED);
  });

  it('never reverts a failed purge to an active account', async () => {
    residue.verify.mockResolvedValue({
      clean: false,
      residues: [{ table: 'messages', rows: 4 }],
    });
    const { em, row } = buildEm();
    const service = await buildService(em);

    await expect(service.purge(REQUEST_ID)).rejects.toThrow(
      'residue check failed',
    );

    expect(row.state).not.toBe(DeletionRequestState.PURGED);
    expect(row.state).toBe(DeletionRequestState.RESIDUE_FAILED);
  });

  it('degrades the request to a tombstone after a successful purge', async () => {
    const { em, row } = buildEm();
    const service = await buildService(em);

    await service.purge(REQUEST_ID);

    expect(row.state).toBe(DeletionRequestState.PURGED);
    expect(row.userId).toBeNull();
    expect(row.responseBody).toBeNull();
    expect(row.expiresAt).toBeInstanceOf(Date);
  });

  it('is idempotent — re-purging an already PURGED request is a no-op', async () => {
    // SQS is at-least-once, so a redelivery must not re-run anything.
    const { em, deletedTables } = buildEm({
      id: REQUEST_ID,
      userId: null,
      state: DeletionRequestState.PURGED,
    });
    const service = await buildService(em);

    await service.purge(REQUEST_ID);

    expect(deletedTables).toEqual([]);
    expect(residue.verify).not.toHaveBeenCalled();
  });

  it('refuses to run at all while the purge flag is disabled', async () => {
    // The Task 3a gate, enforced in code: nothing destructive runs until the
    // production discovery has been reviewed and the flag deliberately set.
    const { em, deletedTables } = buildEm();
    const service = await buildService(em, false);

    await service.purge(REQUEST_ID);

    expect(deletedTables).toEqual([]);
    expect(residue.verify).not.toHaveBeenCalled();
  });

  it('never touches a RETAIN table', async () => {
    const { em, deletedTables } = buildEm();
    const service = await buildService(em);

    await service.purge(REQUEST_ID);

    for (const retained of [
      'consents',
      'subscription_lineages',
      'subscription_transaction_events',
      'plans',
      'webhook_events',
    ]) {
      expect(deletedTables).not.toContain(retained);
    }
  });
});
