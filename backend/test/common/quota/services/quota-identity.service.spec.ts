// @ts-nocheck
import { jest } from '@jest/globals';
import { createHmac } from 'crypto';
import { UniqueConstraintViolationException } from '@mikro-orm/core';

import { QuotaIdentityService } from '@/common/quota/services/quota-identity.service';
import { AppException } from '@common/exceptions';
import {
  QuotaSubject,
  QuotaIdentityAlias,
  QuotaSubjectMerge,
} from '@/common/quota/entities';

const SECRET = 'a'.repeat(64);
const config = { quota: { aliasHmacSecret: SECRET, mergeLedgerDays: 35 } };

function aliasHashFor(provider: string, providerSubject: string): Buffer {
  return createHmac('sha256', SECRET)
    .update(`${provider}:${providerSubject}`)
    .digest();
}

/**
 * A minimal, stateful in-memory fake for the EntityManager surface
 * QuotaIdentityService drives: subjects/aliases/merges keyed by id, plus a
 * `quota_counters` table and a `users` table for the raw-SQL bits (`common/
 * quota` must not import the `users` entity — see the service). `create()`
 * writes immediately (no separate commit step, matching the harness already
 * used in `auth.service.spec.ts`); `flush()` resolves unless a duplicate
 * `quota_subject_merges.losing_subject_id` was just staged, in which case it
 * rejects with `UniqueConstraintViolationException` exactly once.
 */
function makeTx() {
  const subjects = new Map<string, { id: string; purgeAfter: Date | null }>();
  const aliases = new Map<
    string,
    {
      id: string;
      aliasHash: Buffer;
      quotaSubjectId: string;
      reassignedAt: Date | null;
    }
  >();
  const merges = new Map<
    string,
    {
      id: string;
      losingSubjectId: string;
      survivingSubjectId: string;
      mergedAt: Date;
      expiresAt: Date;
    }
  >();
  const counters = new Map<string, number>();
  let users: { id: string; quotaSubjectId: string | null; active: boolean }[] =
    [];
  let pendingFlushError: unknown = null;
  let nextId = 1;
  const executedQueries: { sql: string; params: unknown[] }[] = [];

  const executeCounterMerge = (survivorId: string, loserId: string) => {
    const prefix = `quota:${loserId}:`;
    for (const [key, value] of [...counters.entries()]) {
      if (!key.startsWith(prefix)) continue;
      const newKey = `quota:${survivorId}:${key.slice(prefix.length)}`;
      const existing = counters.get(newKey);
      counters.set(
        newKey,
        existing === undefined ? value : Math.max(existing, value),
      );
    }
  };
  const executeCounterDelete = (loserId: string) => {
    const prefix = `quota:${loserId}:`;
    for (const key of [...counters.keys()]) {
      if (key.startsWith(prefix)) counters.delete(key);
    }
  };
  const executeAliasRepoint = (survivorId: string, loserId: string) => {
    for (const alias of aliases.values()) {
      if (alias.quotaSubjectId === loserId) {
        alias.quotaSubjectId = survivorId;
        alias.reassignedAt = new Date();
      }
    }
  };

  const tx = {
    findOne: jest.fn(
      async (Entity: unknown, where: Record<string, unknown>) => {
        if (Entity === QuotaIdentityAlias) {
          if (where.aliasHash) {
            const hash = where.aliasHash as Buffer;
            return (
              [...aliases.values()].find((a) => a.aliasHash.equals(hash)) ??
              null
            );
          }
          if (where.id) return aliases.get(where.id as string) ?? null;
        }
        if (Entity === QuotaSubject) {
          return subjects.get(where.id as string) ?? null;
        }
        if (Entity === QuotaSubjectMerge) {
          if (where.losingSubjectId) {
            return merges.get(where.losingSubjectId as string) ?? null;
          }
        }
        return null;
      },
    ),
    create: jest.fn((Entity: unknown, data: Record<string, unknown>) => {
      if (Entity === QuotaSubject) {
        const row = { id: `subj-${nextId++}`, purgeAfter: null, ...data };
        subjects.set(row.id, row);
        return row;
      }
      if (Entity === QuotaIdentityAlias) {
        const row = {
          id: `alias-${nextId++}`,
          reassignedAt: null,
          ...data,
        };
        aliases.set(row.id, row);
        return row;
      }
      if (Entity === QuotaSubjectMerge) {
        const losingSubjectId = data.losingSubjectId as string;
        if (merges.has(losingSubjectId)) {
          pendingFlushError = new UniqueConstraintViolationException(
            'duplicate',
          );
          return { id: 'merge-dup', ...data };
        }
        const row = { id: `merge-${nextId++}`, ...data };
        merges.set(losingSubjectId, row);
        return row;
      }
      throw new Error('unexpected entity in test fake');
    }),
    persist: jest.fn(() => tx),
    flush: jest.fn(() => {
      if (pendingFlushError) {
        const err = pendingFlushError;
        pendingFlushError = null;
        return Promise.reject(err);
      }
      return Promise.resolve();
    }),
    nativeDelete: jest.fn(
      async (Entity: unknown, where: Record<string, unknown>) => {
        if (Entity === QuotaSubject) subjects.delete(where.id as string);
        return 1;
      },
    ),
    getTransactionContext: jest.fn(() => ({})),
    getConnection: jest.fn(() => ({
      execute: jest.fn(async (sql: string, params: unknown[]) => {
        executedQueries.push({ sql, params });
        if (sql.includes('select id from users where quota_subject_id')) {
          const [subjectId] = params as [string];
          const owner = users.find(
            (u) => u.quotaSubjectId === subjectId && u.active,
          );
          return owner ? [{ id: owner.id }] : [];
        }
        if (sql.includes('insert into quota_counters')) {
          const [survivorId, loserId] = params as [string, string];
          executeCounterMerge(survivorId, loserId);
          return [];
        }
        if (sql.includes('delete from quota_counters')) {
          const [loserId] = params as [string];
          executeCounterDelete(loserId);
          return [];
        }
        if (sql.includes('update quota_identity_aliases')) {
          const [survivorId, loserId] = params as [string, string];
          executeAliasRepoint(survivorId, loserId);
          return [];
        }
        return [];
      }),
    })),
  };

  return {
    tx,
    subjects,
    aliases,
    merges,
    counters,
    executedQueries,
    setUsers: (rows: typeof users) => {
      users = rows;
    },
  };
}

describe('QuotaIdentityService', () => {
  let service: QuotaIdentityService;

  beforeEach(() => {
    service = new QuotaIdentityService(config as never);
  });

  describe('resolve() — pure alias lookup-or-create', () => {
    it('creates a subject on first resolution and returns the same subject on a second call', async () => {
      const { tx } = makeTx();

      const first = await service.resolve(tx, 'google', 'g-1');
      const second = await service.resolve(tx, 'google', 'g-1');

      expect(first).toBe(second);
    });

    it('two different (provider, providerSubject) pairs resolve to two different subjects', async () => {
      const { tx } = makeTx();

      const a = await service.resolve(tx, 'google', 'g-1');
      const b = await service.resolve(tx, 'apple', 'a-1');

      expect(a).not.toBe(b);
    });
  });

  describe('linkAccount() — four-case conflict policy (Task 3c)', () => {
    it('two providers linked to one account resolve to ONE subject', async () => {
      const { tx } = makeTx();
      const account = { id: 'user-1', quotaSubjectId: null };

      const first = await service.linkAccount(tx, account, 'google', 'g-1');
      account.quotaSubjectId = first;
      const second = await service.linkAccount(tx, account, 'apple', 'a-1');

      expect(second).toBe(first);
    });

    it('case B — adopts an unowned subject and resets purgeAfter to NULL', async () => {
      const { tx, subjects, aliases, setUsers } = makeTx();
      const hash = aliasHashFor('google', 'g-1');
      aliases.set('alias-orphan', {
        id: 'alias-orphan',
        aliasHash: hash,
        quotaSubjectId: 'subj-orphan',
        reassignedAt: null,
      });
      subjects.set('subj-orphan', {
        id: 'subj-orphan',
        purgeAfter: new Date('2026-01-01T00:00:00Z'),
      });
      setUsers([]); // no active owner

      const account = { id: 'new-user', quotaSubjectId: null };
      const now = new Date('2026-06-01T00:00:00Z');
      const result = await service.linkAccount(
        tx,
        account,
        'google',
        'g-1',
        now,
      );

      expect(result).toBe('subj-orphan');
      expect(subjects.get('subj-orphan').purgeAfter).toBeNull();
      expect(aliases.get('alias-orphan').reassignedAt).toEqual(now);
    });

    it('case A — rejects (AUTH-012/409) when the alias subject has another ACTIVE owner', async () => {
      const { tx, subjects, aliases, setUsers } = makeTx();
      const hash = aliasHashFor('google', 'g-1');
      aliases.set('alias-owned', {
        id: 'alias-owned',
        aliasHash: hash,
        quotaSubjectId: 'subj-owned',
        reassignedAt: null,
      });
      subjects.set('subj-owned', { id: 'subj-owned', purgeAfter: null });
      setUsers([{ id: 'owner-1', quotaSubjectId: 'subj-owned', active: true }]);

      const account = { id: 'new-user', quotaSubjectId: null };

      await expect(
        service.linkAccount(tx, account, 'google', 'g-1'),
      ).rejects.toMatchObject(
        expect.objectContaining({ code: 'AUTH-012', status: 409 }),
      );
    });

    it('case D — rejects when the new account ALSO already owns a different active subject', async () => {
      const { tx, subjects, aliases, setUsers } = makeTx();
      const hash = aliasHashFor('google', 'g-1');
      aliases.set('alias-owned', {
        id: 'alias-owned',
        aliasHash: hash,
        quotaSubjectId: 'subj-owned',
        reassignedAt: null,
      });
      subjects.set('subj-owned', { id: 'subj-owned', purgeAfter: null });
      subjects.set('subj-mine', { id: 'subj-mine', purgeAfter: null });
      setUsers([
        { id: 'owner-1', quotaSubjectId: 'subj-owned', active: true },
        { id: 'me', quotaSubjectId: 'subj-mine', active: true },
      ]);

      const account = { id: 'me', quotaSubjectId: 'subj-mine' };

      await expect(
        service.linkAccount(tx, account, 'google', 'g-1'),
      ).rejects.toBeInstanceOf(AppException);
    });

    it('same account re-linking its own alias is a no-op', async () => {
      const { tx, subjects, aliases, setUsers } = makeTx();
      const hash = aliasHashFor('google', 'g-1');
      aliases.set('alias-mine', {
        id: 'alias-mine',
        aliasHash: hash,
        quotaSubjectId: 'subj-mine',
        reassignedAt: null,
      });
      subjects.set('subj-mine', { id: 'subj-mine', purgeAfter: null });
      setUsers([{ id: 'me', quotaSubjectId: 'subj-mine', active: true }]);

      const account = { id: 'me', quotaSubjectId: 'subj-mine' };
      const result = await service.linkAccount(tx, account, 'google', 'g-1');

      expect(result).toBe('subj-mine');
      // Untouched — no adopt/merge side effects for a no-op.
      expect(aliases.get('alias-mine').reassignedAt).toBeNull();
    });

    it("case C — merges the unowned subject into the account's existing subject", async () => {
      const {
        tx,
        subjects,
        aliases,
        merges,
        counters,
        executedQueries,
        setUsers,
      } = makeTx();
      const hash = aliasHashFor('google', 'g-1');
      aliases.set('alias-orphan', {
        id: 'alias-orphan',
        aliasHash: hash,
        quotaSubjectId: 'subj-orphan',
        reassignedAt: null,
      });
      subjects.set('subj-orphan', { id: 'subj-orphan', purgeAfter: null });
      subjects.set('subj-mine', { id: 'subj-mine', purgeAfter: null });
      counters.set('quota:subj-orphan:story:20260601', 3);
      counters.set('quota:subj-mine:story:20260601', 1);
      setUsers([{ id: 'me', quotaSubjectId: 'subj-mine', active: true }]);

      const account = { id: 'me', quotaSubjectId: 'subj-mine' };
      const now = new Date('2026-06-01T00:00:00Z');
      const survivor = await service.linkAccount(
        tx,
        account,
        'google',
        'g-1',
        now,
      );

      expect(survivor).toBe('subj-mine');
      // Loser retired.
      expect(subjects.has('subj-orphan')).toBe(false);
      // Ledger records the merge, keyed by the loser (idempotency key).
      expect(merges.get('subj-orphan')).toMatchObject({
        losingSubjectId: 'subj-orphan',
        survivingSubjectId: 'subj-mine',
      });
      // Counter MAX — the higher of the two consumption values wins.
      expect(counters.get('quota:subj-mine:story:20260601')).toBe(3);
      expect(counters.has('quota:subj-orphan:story:20260601')).toBe(false);

      // Structural: the merge SQL must use GREATEST (max), never SUM or
      // LEAST — MAX is the only rule that cannot hand back quota on a merge.
      const mergeSql = executedQueries.find((q) =>
        q.sql.includes('insert into quota_counters'),
      )?.sql;
      expect(mergeSql).toContain('greatest(');
      expect(mergeSql).not.toContain('sum(');
      expect(mergeSql).not.toContain('least(');
    });

    it('multi-alias orphan merge — every alias is repointed, none stranded', async () => {
      const { tx, subjects, aliases, setUsers } = makeTx();
      const hash = aliasHashFor('google', 'g-1');
      aliases.set('alias-google', {
        id: 'alias-google',
        aliasHash: hash,
        quotaSubjectId: 'subj-orphan',
        reassignedAt: null,
      });
      // A second, unrelated alias the orphan also carries (e.g. a
      // previously linked Apple identity).
      aliases.set('alias-apple', {
        id: 'alias-apple',
        aliasHash: aliasHashFor('apple', 'a-9'),
        quotaSubjectId: 'subj-orphan',
        reassignedAt: null,
      });
      subjects.set('subj-orphan', { id: 'subj-orphan', purgeAfter: null });
      subjects.set('subj-mine', { id: 'subj-mine', purgeAfter: null });
      setUsers([{ id: 'me', quotaSubjectId: 'subj-mine', active: true }]);

      const account = { id: 'me', quotaSubjectId: 'subj-mine' };
      await service.linkAccount(tx, account, 'google', 'g-1');

      expect(aliases.get('alias-google').quotaSubjectId).toBe('subj-mine');
      expect(aliases.get('alias-apple').quotaSubjectId).toBe('subj-mine');
    });

    it('a duplicate ledger write (redelivered merge) is a no-op — returns the recorded survivor instead of re-retiring the loser', async () => {
      const { tx, subjects, aliases, merges, counters, setUsers } = makeTx();
      const hash = aliasHashFor('google', 'g-1');
      aliases.set('alias-orphan', {
        id: 'alias-orphan',
        aliasHash: hash,
        quotaSubjectId: 'subj-orphan',
        reassignedAt: null,
      });
      subjects.set('subj-orphan', { id: 'subj-orphan', purgeAfter: null });
      subjects.set('subj-mine', { id: 'subj-mine', purgeAfter: null });
      counters.set('quota:subj-orphan:story:20260601', 3);
      setUsers([{ id: 'me', quotaSubjectId: 'subj-mine', active: true }]);
      // A concurrent transaction already recorded this exact merge in the
      // ledger (unique on losingSubjectId) — the idempotency key.
      merges.set('subj-orphan', {
        id: 'merge-existing',
        losingSubjectId: 'subj-orphan',
        survivingSubjectId: 'subj-mine',
        mergedAt: new Date('2026-05-01T00:00:00Z'),
        expiresAt: new Date('2026-06-05T00:00:00Z'),
      });

      const account = { id: 'me', quotaSubjectId: 'subj-mine' };
      const result = await service.linkAccount(tx, account, 'google', 'g-1');

      // Returns the RECORDED survivor from the ledger, not a re-applied merge.
      expect(result).toBe('subj-mine');
      // The loser is NOT deleted a second time by this replay — the flush
      // conflict short-circuits before nativeDelete runs.
      expect(subjects.has('subj-orphan')).toBe(true);
    });

    it('overlapping daily AND monthly counters merge independently, each taking its own max', async () => {
      const { tx, subjects, aliases, counters, setUsers } = makeTx();
      const hash = aliasHashFor('google', 'g-1');
      aliases.set('alias-orphan', {
        id: 'alias-orphan',
        aliasHash: hash,
        quotaSubjectId: 'subj-orphan',
        reassignedAt: null,
      });
      subjects.set('subj-orphan', { id: 'subj-orphan', purgeAfter: null });
      subjects.set('subj-mine', { id: 'subj-mine', purgeAfter: null });
      // Daily: orphan higher. Monthly: survivor higher. Each bucket must
      // independently take its own max — the monthly bucket is not derived
      // from the dailies.
      counters.set('quota:subj-orphan:conversation-daily:20260601', 5);
      counters.set('quota:subj-mine:conversation-daily:20260601', 2);
      counters.set('quota:subj-orphan:rectification-monthly:202606', 0);
      counters.set('quota:subj-mine:rectification-monthly:202606', 1);
      setUsers([{ id: 'me', quotaSubjectId: 'subj-mine', active: true }]);

      const account = { id: 'me', quotaSubjectId: 'subj-mine' };
      await service.linkAccount(tx, account, 'google', 'g-1');

      expect(counters.get('quota:subj-mine:conversation-daily:20260601')).toBe(
        5,
      );
      expect(counters.get('quota:subj-mine:rectification-monthly:202606')).toBe(
        1,
      );
    });

    it('merge cannot increase remaining quota for any task type or window', async () => {
      const { tx, subjects, aliases, counters, setUsers } = makeTx();
      const hash = aliasHashFor('google', 'g-1');
      aliases.set('alias-orphan', {
        id: 'alias-orphan',
        aliasHash: hash,
        quotaSubjectId: 'subj-orphan',
        reassignedAt: null,
      });
      subjects.set('subj-orphan', { id: 'subj-orphan', purgeAfter: null });
      subjects.set('subj-mine', { id: 'subj-mine', purgeAfter: null });

      const limit = 5;
      const orphanUsed = 4;
      const mineUsed = 1;
      counters.set('quota:subj-orphan:story:20260601', orphanUsed);
      counters.set('quota:subj-mine:story:20260601', mineUsed);
      setUsers([{ id: 'me', quotaSubjectId: 'subj-mine', active: true }]);

      const remainingBefore = Math.min(limit - orphanUsed, limit - mineUsed);

      const account = { id: 'me', quotaSubjectId: 'subj-mine' };
      await service.linkAccount(tx, account, 'google', 'g-1');

      const usedAfter = counters.get('quota:subj-mine:story:20260601');
      const remainingAfter = limit - usedAfter;

      expect(remainingAfter).toBeLessThanOrEqual(remainingBefore);
    });

    it('purgeAfter after merge is MAX(survivor, loser) treating NULL as infinite', async () => {
      const { tx, subjects, aliases, setUsers } = makeTx();
      const hash = aliasHashFor('google', 'g-1');
      aliases.set('alias-orphan', {
        id: 'alias-orphan',
        aliasHash: hash,
        quotaSubjectId: 'subj-orphan',
        reassignedAt: null,
      });
      // Orphan has a finite window; survivor (actively owned) is NULL — NULL
      // must win (infinite), matching the single-active-owner invariant.
      subjects.set('subj-orphan', {
        id: 'subj-orphan',
        purgeAfter: new Date('2026-07-01T00:00:00Z'),
      });
      subjects.set('subj-mine', { id: 'subj-mine', purgeAfter: null });
      setUsers([{ id: 'me', quotaSubjectId: 'subj-mine', active: true }]);

      const account = { id: 'me', quotaSubjectId: 'subj-mine' };
      await service.linkAccount(tx, account, 'google', 'g-1');

      expect(subjects.get('subj-mine').purgeAfter).toBeNull();
    });
  });
});
