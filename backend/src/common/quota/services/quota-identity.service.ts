import { Inject, Injectable } from '@nestjs/common';
import type { EntityManager } from '@mikro-orm/postgresql';
import { LockMode } from '@mikro-orm/postgresql';
import { UniqueConstraintViolationException } from '@mikro-orm/core';
import { createHmac } from 'crypto';

import { AppException } from '@common/exceptions';
import type { AppConfig } from '@/config/app.config';

import {
  QuotaSubject,
  QuotaIdentityAlias,
  QuotaSubjectMerge,
} from '../entities';

/** A quota-owning account: `linkAccount` reads/writes `quotaSubjectId`. */
export interface QuotaAccount {
  id: string;
  quotaSubjectId?: string | null;
}

const MS_PER_DAY = 24 * 60 * 60 * 1000;

/**
 * QuotaIdentityService — the carryover mechanism behind "delete → re-register
 * through any previously linked provider → same quota, zero content"
 * (permanent-deletion Task 3 / Task 3c, decision 10).
 *
 * `resolve()` is pure alias→subject lookup-or-create — no ownership
 * semantics. `linkAccount()` is the four-case conflict policy (A reject / B
 * adopt / C merge / D reject) wired into sign-in and link: an alias must
 * never implicitly decide ownership by unique-constraint collision.
 */
@Injectable()
export class QuotaIdentityService {
  constructor(
    @Inject('APP_CONFIG')
    private readonly config: AppConfig,
  ) {}

  /**
   * `HMAC-SHA256(QUOTA_ALIAS_HMAC_SECRET, provider + ':' + providerSubject)`.
   * Deterministic and stable across the deletion boundary — that stability
   * IS the carryover mechanism. The input is provider-agnostic so a future
   * verified-email identity plugs in as `HMAC('email:' + normalizedEmail)`
   * with no schema change (NOT implemented here — no auto-linking by email).
   */
  private aliasHash(provider: string, providerSubject: string): Buffer {
    return createHmac('sha256', this.config.quota.aliasHmacSecret)
      .update(`${provider}:${providerSubject}`)
      .digest();
  }

  private mergeLedgerExpiry(now: Date): Date {
    return new Date(
      now.getTime() + this.config.quota.mergeLedgerDays * MS_PER_DAY,
    );
  }

  /**
   * Pure alias resolution: look up the (provider, providerSubject) alias and
   * return its subject id, creating a brand-new subject + alias when none
   * exists. Carries no ownership semantics — `linkAccount` below applies the
   * four-case conflict policy sign-in/link actually need.
   */
  async resolve(
    tx: EntityManager,
    provider: string,
    providerSubject: string,
  ): Promise<string> {
    const aliasHash = this.aliasHash(provider, providerSubject);
    const existing = await tx.findOne(QuotaIdentityAlias, { aliasHash });
    if (existing) return existing.quotaSubjectId as string;

    const subject = tx.create(QuotaSubject, {}, { partial: true });
    tx.persist(subject);
    await tx.flush();

    tx.create(
      QuotaIdentityAlias,
      { aliasHash, quotaSubjectId: subject.id },
      { partial: true },
    );
    await tx.flush();
    return subject.id;
  }

  /**
   * Four-case conflict policy (Task 3c). Resolves the quota subject
   * `account` should own for (provider, providerSubject) and returns its id
   * — the caller assigns it to `account.quotaSubjectId` and flushes. MUST
   * run inside the caller's transaction (`tx`): locking is alias row, then
   * subject row (`FOR UPDATE`), re-reading ownership inside the lock —
   * matching the database reference's locking protocol.
   */
  async linkAccount(
    tx: EntityManager,
    account: QuotaAccount,
    provider: string,
    providerSubject: string,
    now: Date = new Date(),
  ): Promise<string> {
    const aliasHash = this.aliasHash(provider, providerSubject);

    const alias = await tx.findOne(
      QuotaIdentityAlias,
      { aliasHash },
      { lockMode: LockMode.PESSIMISTIC_WRITE },
    );

    if (!alias) {
      return this.createIdentity(tx, account, aliasHash);
    }

    const subjectId = alias.quotaSubjectId as string;
    const subject = await tx.findOne(
      QuotaSubject,
      { id: subjectId },
      { lockMode: LockMode.PESSIMISTIC_WRITE },
    );
    if (!subject) {
      // Raced with the retention sweep between the alias read and the
      // subject lock — the alias is now dangling. Treat as brand-new.
      return this.createIdentity(tx, account, aliasHash);
    }

    const ownerId = await this.activeOwnerId(tx, subjectId);

    // Same account re-linking its own alias → no-op.
    if (ownerId === account.id) return subjectId;

    if (ownerId) {
      // Case A / D: another ACTIVE account already owns this subject —
      // including when `account` itself already owns a different subject
      // (case D). Linking never silently moves quota between live accounts.
      throw new AppException('AUTH-012', 409);
    }

    if (!account.quotaSubjectId) {
      // Case B: adopt the unowned subject. The normal carryover path.
      alias.reassignedAt = now;
      subject.purgeAfter = null;
      await tx.flush();
      return subjectId;
    }

    // Case C: the account already owns a different subject — merge the
    // unowned one into it.
    return this.mergeSubjects(tx, account.quotaSubjectId, subjectId, now);
  }

  private async createIdentity(
    tx: EntityManager,
    account: QuotaAccount,
    aliasHash: Buffer,
  ): Promise<string> {
    if (account.quotaSubjectId) {
      // Every linked provider maps to the SAME subject the account already owns.
      tx.create(
        QuotaIdentityAlias,
        { aliasHash, quotaSubjectId: account.quotaSubjectId },
        { partial: true },
      );
      await tx.flush();
      return account.quotaSubjectId;
    }

    const subject = tx.create(QuotaSubject, {}, { partial: true });
    tx.persist(subject);
    await tx.flush();

    tx.create(
      QuotaIdentityAlias,
      { aliasHash, quotaSubjectId: subject.id },
      { partial: true },
    );
    await tx.flush();
    return subject.id;
  }

  /**
   * Id of the ACTIVE user owning `subjectId`, or null. Raw SQL, not the ORM:
   * `common/quota` must not import the `users` module's entity (would
   * invert the common → module dependency direction). One row, parameterized.
   */
  private async activeOwnerId(
    tx: EntityManager,
    subjectId: string,
  ): Promise<string | null> {
    const [row] = await tx
      .getConnection()
      .execute<
        { id: string }[]
      >(`select id from users where quota_subject_id = ? and deletion_state = 'active'`, [subjectId], 'all', tx.getTransactionContext());
    return row?.id ?? null;
  }

  /**
   * Merge (approved case C). Moves everything from `unownedSubjectId` (the
   * loser) onto `ownedSubjectId` (the survivor, kept because it is what the
   * active account already owns): counters `MAX` per (taskType, bucket), all
   * aliases repointed, `MAX(purgeAfter)` with NULL treated as infinite, the
   * loser retired via `quota_subject_merges` (unique on `losingSubjectId` —
   * a replay is a no-op). Subjects are locked in ASCENDING id order, never
   * by role, so two merges that disagree about which side is the loser
   * still agree on lock order (database reference, "Locking protocol").
   */
  private async mergeSubjects(
    tx: EntityManager,
    ownedSubjectId: string,
    unownedSubjectId: string,
    now: Date,
  ): Promise<string> {
    const [firstId, secondId] = [ownedSubjectId, unownedSubjectId].sort();
    const first = await tx.findOne(
      QuotaSubject,
      { id: firstId },
      { lockMode: LockMode.PESSIMISTIC_WRITE },
    );
    const second =
      secondId === firstId
        ? first
        : await tx.findOne(
            QuotaSubject,
            { id: secondId },
            { lockMode: LockMode.PESSIMISTIC_WRITE },
          );

    const survivor = firstId === ownedSubjectId ? first : second;
    const loser = firstId === unownedSubjectId ? first : second;

    if (!loser) {
      // Already retired by a concurrent merge — return its recorded survivor
      // instead of re-applying (idempotency backstop).
      const recorded = await tx.findOne(QuotaSubjectMerge, {
        losingSubjectId: unownedSubjectId,
      });
      return recorded?.survivingSubjectId ?? ownedSubjectId;
    }
    if (!survivor) {
      // The account's own subject vanished mid-transaction — shouldn't
      // happen (it is actively owned), but never silently invent ownership.
      throw new AppException('AUTH-012', 409);
    }

    // 1. Counters — MAX per (taskType, bucket). Raw SQL: rewrites the id
    // segment of the key across every counter row in one statement; the ORM
    // has no key-rewriting UPDATE. GREATEST is the safety property — the
    // counter records *consumption*, so taking the max can only reduce
    // remaining quota, never increase it (database reference, "Quota
    // subject merge").
    await tx.getConnection().execute(
      `
      insert into quota_counters (key, count)
      select regexp_replace(key, '^quota:[^:]+:', 'quota:' || ? || ':'), count
      from quota_counters
      where key like 'quota:' || ? || ':%'
      on conflict (key) do update
        set count = greatest(quota_counters.count, excluded.count)
      `,
      [survivor.id, loser.id],
      'run',
      tx.getTransactionContext(),
    );
    await tx
      .getConnection()
      .execute(
        `delete from quota_counters where key like 'quota:' || ? || ':%'`,
        [loser.id],
        'run',
        tx.getTransactionContext(),
      );

    // 2. Aliases — repoint ALL of the loser's aliases to the survivor. An
    // orphan commonly has several (one per previously linked provider).
    await tx
      .getConnection()
      .execute(
        `update quota_identity_aliases set quota_subject_id = ?, reassigned_at = now() where quota_subject_id = ?`,
        [survivor.id, loser.id],
        'run',
        tx.getTransactionContext(),
      );

    // 3. Ownership — `survivor` already IS the account's existing subject;
    // the caller assigns `account.quotaSubjectId = survivor.id` (a no-op
    // reassignment since it is unchanged).

    // 4. Retention — MAX(purgeAfter), NULL treated as infinite.
    survivor.purgeAfter =
      survivor.purgeAfter == null || loser.purgeAfter == null
        ? null
        : survivor.purgeAfter > loser.purgeAfter
          ? survivor.purgeAfter
          : loser.purgeAfter;

    // 5. Retire — the unique index on `losingSubjectId` makes a replay a
    // no-op.
    try {
      tx.create(
        QuotaSubjectMerge,
        {
          losingSubjectId: loser.id,
          survivingSubjectId: survivor.id,
          mergedAt: now,
          expiresAt: this.mergeLedgerExpiry(now),
        },
        { partial: true },
      );
      await tx.flush();
    } catch (error) {
      if (error instanceof UniqueConstraintViolationException) {
        const recorded = await tx.findOne(QuotaSubjectMerge, {
          losingSubjectId: loser.id,
        });
        if (recorded) return recorded.survivingSubjectId;
      }
      throw error;
    }

    await tx.nativeDelete(QuotaSubject, { id: loser.id });
    return survivor.id;
  }
}
