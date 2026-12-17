// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';

import { PurgeExecutorService } from '@/modules/account-deletion/services/purge-executor.service';
import { ResidueCheckerService } from '@/modules/account-deletion/services/residue-checker.service';
import { RevocationEnqueueService } from '@/modules/account-deletion/services/revocation-enqueue.service';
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
    const executed: { sql: string; params: unknown[] }[] = [];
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
        execute: jest.fn((sql: string, params: unknown[] = []) => {
          executed.push({ sql, params });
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
      executed,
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
          provide: RevocationEnqueueService,
          useValue: { enqueueForUser: jest.fn(async () => 0) },
        },
        {
          provide: 'QUOTA_IDENTITY',
          useValue: {
            resolveForUser: jest.fn(async () => ''),
            scheduleExpiry: jest.fn(async () => {}),
          },
        },
        {
          provide: 'LINEAGE_DETACHER',
          useValue: { detachOwner: jest.fn(async () => {}) },
        },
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

  it('does not erase a recoverable request before its deadline', async () => {
    const { em, deletedTables, row } = buildEm({
      id: REQUEST_ID,
      userId: USER_ID,
      state: DeletionRequestState.PENDING,
      restoreUntil: new Date(Date.now() + 86400000),
      attempts: 0,
    });
    const service = await buildService(em);
    await service.purge(REQUEST_ID);
    expect(deletedTables).toEqual([]);
    expect(row.state).toBe(DeletionRequestState.PENDING);
  });

  it('ignores a stale queued purge after the user cancels deletion', async () => {
    const { em, deletedTables } = buildEm({
      id: REQUEST_ID,
      userId: null,
      state: DeletionRequestState.CANCELLED,
    });
    const service = await buildService(em);
    await service.purge(REQUEST_ID);
    expect(deletedTables).toEqual([]);
    expect(residue.verify).not.toHaveBeenCalled();
  });

  it('rejects synchronous deletion when purge is disabled', async () => {
    const { em, deletedTables } = buildEm();
    const service = await buildService(em, false);
    await expect(service.purgeInTransaction(REQUEST_ID, em)).rejects.toThrow();
    expect(deletedTables).toEqual([]);
  });

  it('skips the purge gate for a dev host but still certifies residue', async () => {
    const { em, usersDeleted } = buildEm();
    const service = await buildService(em, false);
    await service.purgeInTransaction(REQUEST_ID, em, true);
    expect(residue.verify).toHaveBeenCalledWith(USER_ID, em);
    expect(usersDeleted()).toBe(true);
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

  it('retains legacy free consumption before deleting the wallet', async () => {
    const { em, executed } = buildEm();
    const service = await buildService(em);
    await service.purge(REQUEST_ID);
    const retain = executed.findIndex(({ sql }) => sql.includes('insert into quota_counters'));
    const remove = executed.findIndex(({ sql }) => sql.includes('DELETE FROM "synastry_wallets"'));
    expect(retain).toBeGreaterThanOrEqual(0);
    expect(remove).toBeGreaterThan(retain);
    expect(executed[retain].sql).toContain('w.free_turns_remaining = 0');
    expect(executed[retain].params).toEqual([USER_ID]);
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

  it("deletes quota_subject_merges rows for the deleted user's quota subject", async () => {
    // The registry states this table's location in prose (subject-set
    // membership), not a `col -> table.col` join path, so it must get its own
    // resolvable predicate rather than falling through the join-path parser.
    const { em, executed } = buildEm();
    const service = await buildService(em);

    await service.purge(REQUEST_ID);

    const mergeDelete = executed.find((e) =>
      /delete\s+from\s+"?quota_subject_merges"?/i.test(e.sql),
    );
    expect(mergeDelete).toBeDefined();
    expect(mergeDelete!.sql).toMatch(/losing_subject_id/);
    expect(mergeDelete!.sql).toMatch(/surviving_subject_id/);
    expect(mergeDelete!.sql).toMatch(/quota_subject_id/);
    expect(mergeDelete!.params).toEqual([USER_ID, USER_ID]);
  });

  it('deletes owned period results by account before removing the account', async () => {
    const { em, executed, deletedTables } = buildEm();
    const service = await buildService(em);

    await service.purge(REQUEST_ID);

    const periodDelete = executed.find((entry) =>
      /delete\s+from\s+"notification_period_caches"/i.test(entry.sql),
    );
    expect(periodDelete?.sql).toMatch(/WHERE "user_id" = \?/);
    expect(periodDelete?.params).toEqual([USER_ID]);
    expect(deletedTables.indexOf('notification_period_caches')).toBeLessThan(
      deletedTables.indexOf('users'),
    );
  });

  it('deletes owned calendar snapshots before removing the account', async () => {
    const { em, executed, deletedTables } = buildEm();
    const service = await buildService(em);
    await service.purge(REQUEST_ID);
    const calendarDelete = executed.find((entry) =>
      /delete\s+from\s+"calendar_month_caches"/i.test(entry.sql),
    );
    expect(calendarDelete?.sql).toMatch(/WHERE "user_id" = \?/);
    expect(calendarDelete?.params).toEqual([USER_ID]);
    expect(deletedTables.indexOf('calendar_month_caches')).toBeLessThan(
      deletedTables.indexOf('users'),
    );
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

/**
 * End-to-end: a user who went through a quota-subject merge must still purge
 * cleanly. Wires the REAL ResidueCheckerService (not mocked) behind the
 * executor, backed by an EM double that models actual quota_subject_merges
 * rows keyed by subject id — so this proves the delete and the residue check
 * agree, not just that some SQL string was produced.
 */
describe('PurgeExecutorService.purge — quota subject merge', () => {
  const USER_ID = 'user-uuid-1';
  const OTHER_USER_ID = 'user-uuid-2';
  const REQUEST_ID = 'request-uuid-1';
  const USER_QUOTA_SUBJECT_ID = 'subject-uuid-1';
  const OTHER_USER_QUOTA_SUBJECT_ID = 'subject-uuid-2';

  it('purges the merge ledger and passes certification without touching another live account', async () => {
    const quotaSubjectByUser: Record<string, string> = {
      [USER_ID]: USER_QUOTA_SUBJECT_ID,
      [OTHER_USER_ID]: OTHER_USER_QUOTA_SUBJECT_ID,
    };
    // One merge row belongs to this user's quota subject; the other belongs
    // to an unrelated, still-live account's subject.
    let mergeRows = [
      {
        losing_subject_id: 'retired-subject-a',
        surviving_subject_id: USER_QUOTA_SUBJECT_ID,
      },
      {
        losing_subject_id: 'retired-subject-b',
        surviving_subject_id: OTHER_USER_QUOTA_SUBJECT_ID,
      },
    ];

    const row = {
      id: REQUEST_ID,
      userId: USER_ID,
      state: DeletionRequestState.PENDING,
      attempts: 0,
    };

    const matchesSubject = (subjectId: string, userId: string) =>
      quotaSubjectByUser[userId] === subjectId;

    const execute = jest.fn((sql: string, params: unknown[] = []) => {
      const isMergeLedgerSql = /quota_subject_merges/i.test(sql);
      if (isMergeLedgerSql && /count\(/i.test(sql)) {
        const [uid] = params;
        const remaining = mergeRows.filter(
          (r) =>
            matchesSubject(r.losing_subject_id, uid as string) ||
            matchesSubject(r.surviving_subject_id, uid as string),
        );
        return Promise.resolve([{ count: String(remaining.length) }]);
      }
      if (isMergeLedgerSql && /delete\s+from/i.test(sql)) {
        const [uid] = params;
        mergeRows = mergeRows.filter(
          (r) =>
            !matchesSubject(r.losing_subject_id, uid as string) &&
            !matchesSubject(r.surviving_subject_id, uid as string),
        );
        return Promise.resolve([]);
      }
      if (/subject_unresolved/i.test(sql)) {
        return Promise.resolve([{ count: '0' }]);
      }
      // Every other checked table: nothing left behind.
      if (/count\(/i.test(sql)) {
        return Promise.resolve([{ count: '0' }]);
      }
      return Promise.resolve([]);
    });

    const txEm = {
      findOne: jest.fn(() => Promise.resolve(row)),
      flush: jest.fn(() => Promise.resolve()),
      getConnection: () => ({ execute }),
      execute,
    };
    const em = {
      transactional: jest.fn((cb: (tx: unknown) => unknown) => cb(txEm)),
      findOne: txEm.findOne,
      flush: txEm.flush,
      getConnection: txEm.getConnection,
      execute,
    };

    const moduleRef = await Test.createTestingModule({
      providers: [
        PurgeExecutorService,
        ResidueCheckerService,
        {
          provide: RevocationEnqueueService,
          useValue: { enqueueForUser: jest.fn(async () => 0) },
        },
        {
          provide: 'QUOTA_IDENTITY',
          useValue: {
            resolveForUser: jest.fn(async () => ''),
            scheduleExpiry: jest.fn(async () => {}),
          },
        },
        {
          provide: 'LINEAGE_DETACHER',
          useValue: { detachOwner: jest.fn(async () => {}) },
        },
        { provide: EntityManager, useValue: em },
        {
          provide: 'APP_CONFIG',
          useValue: { accountDeletion: { purgeEnabled: true } },
        },
        ...mockPinoLoggers('PurgeExecutorService', 'ResidueCheckerService'),
      ],
    }).compile();
    const service = moduleRef.get(PurgeExecutorService);

    await expect(service.purge(REQUEST_ID)).resolves.toBeUndefined();

    expect(row.state).toBe(DeletionRequestState.PURGED);
    // Only the deleted user's own merge row is gone — the other live
    // account's ledger entry survives untouched.
    expect(mergeRows).toEqual([
      {
        losing_subject_id: 'retired-subject-b',
        surviving_subject_id: OTHER_USER_QUOTA_SUBJECT_ID,
      },
    ]);
  });
});
