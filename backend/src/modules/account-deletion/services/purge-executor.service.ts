import {
  Inject,
  Injectable,
  ServiceUnavailableException,
} from '@nestjs/common';
import { LockMode } from '@mikro-orm/core';
import { EntityManager } from '@mikro-orm/postgresql';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';

import type { AppConfig } from '@/config/app.config';
import { User } from '@/modules/users/entities/user.entity';
import { AccountDeletionRequest } from '../entities/account-deletion-request.entity';
import { DeletionRequestState } from '../enums';
import { RevocationEnqueueService } from './revocation-enqueue.service';
import {
  QUOTA_IDENTITY,
  LINEAGE_DETACHER,
  type QuotaIdentityResolver,
  type LineageDetacher,
} from '../interfaces';
import {
  DATA_DISPOSITION_REGISTRY,
  DataDisposition,
  LocatedByKind,
  PURGE_PHASE_ORDER,
  PurgePhase,
  type DataDispositionEntry,
} from '../registry/data-disposition.registry';
import { ResidueCheckerService } from './residue-checker.service';

/** How long a tombstone survives before the retention sweep removes it. */
const TOMBSTONE_RETENTION_DAYS = 30;

/**
 * Physically removes an account's data in one transaction, proves
 * the removal is complete, and only then deletes the `users` row.
 *
 * Driven entirely by the data-disposition registry, so this class contains no
 * per-table knowledge of its own — the registry and the residue checker read
 * the same structure, which is what makes "we deleted it" and "we verified it
 * is gone" impossible to drift apart.
 *
 * Three properties matter more than anything else here:
 *
 * 1. ATTRIBUTION IS STAMPED FIRST. Two infrastructure payload shapes carry
 *    identity only indirectly (turnId, assistantMessageId). Deleting domain
 *    rows before stamping would destroy the only path to ownership — the purge
 *    would erase its own evidence and strand rows nobody can ever attribute.
 *
 * 2. THE USERS ROW IS DELETED LAST, AND ONLY AFTER CERTIFICATION. This schema
 *    has one FK to `users` (ON DELETE SET NULL), so `DELETE FROM users`
 *    succeeds and silently orphans 33 tables. Ordering plus the residue gate
 *    is the entire safety mechanism.
 *
 * 3. FAILURE ROLLS BACK. The worker retains the committed deactivation and
 *    retries erasure without exposing partial domain deletion.
 */
@Injectable()
export class PurgeExecutorService {
  constructor(
    private readonly em: EntityManager,
    private readonly residue: ResidueCheckerService,
    @Inject('APP_CONFIG') private readonly config: AppConfig,
    @InjectPinoLogger(PurgeExecutorService.name)
    private readonly logger: PinoLogger,
    private readonly revocation: RevocationEnqueueService,
    @Inject(QUOTA_IDENTITY) private readonly quota: QuotaIdentityResolver,
    @Inject(LINEAGE_DETACHER) private readonly lineage: LineageDetacher,
  ) {}

  async purge(deletionRequestId: string): Promise<void> {
    // The Task 3a gate, enforced in code rather than by convention: nothing
    // destructive runs until the production targetability discovery has been
    // reviewed and this flag deliberately turned on.
    if (!this.config.accountDeletion?.purgeEnabled) {
      this.logger.warn(
        `account purge is disabled; skipping request ${deletionRequestId}`,
      );
      return;
    }

    await this.em.transactional((tx) =>
      this.purgeInTransaction(deletionRequestId, tx),
    );
  }

  /**
   * All SQL and certification use the caller's transaction; errors roll it back.
   * `skipPurgeGate` is only for dev API hosts; the residue check still runs.
   */
  async purgeInTransaction(
    deletionRequestId: string,
    em: EntityManager,
    skipPurgeGate = false,
  ): Promise<void> {
    if (!skipPurgeGate && !this.config.accountDeletion?.purgeEnabled) {
      throw new ServiceUnavailableException();
    }
    const request = await em.findOne(
      AccountDeletionRequest,
      {
        id: deletionRequestId,
      },
      { lockMode: LockMode.PESSIMISTIC_WRITE, refresh: true },
    );
    if (!request) {
      // A missing request cannot certify successful erasure.
      this.logger.error(
        `deletion request ${deletionRequestId} not found; nothing to purge`,
      );
      throw new Error('Deletion request not found');
    }

    // SQS is at-least-once. A redelivery after completion must do nothing.
    if (
      request.state === DeletionRequestState.PURGED ||
      request.state === DeletionRequestState.CANCELLED
    ) {
      this.logger.info(
        `deletion request ${deletionRequestId} is ${request.state}; no-op`,
      );
      return;
    }

    if (request.restoreUntil && request.restoreUntil.getTime() > Date.now())
      return;

    const userId = request.userId;
    if (!userId) throw new Error('Unfinished deletion request has no user');
    if (request.restoreUntil) {
      await em.findOne(
        User,
        { id: userId },
        {
          filters: { softDelete: false },
          lockMode: LockMode.PESSIMISTIC_WRITE,
        },
      );
      await this.quota.resolveForUser(em, userId);
      await this.quota.scheduleExpiry(em, userId, new Date());
      await this.lineage.detachOwner(em, userId);
      await this.revocation.enqueueForUser(em, userId, request.id);
    }
    request.state = DeletionRequestState.PURGING;
    request.attempts += 1;
    await em.flush();

    try {
      for (const phase of PURGE_PHASE_ORDER) {
        await this.runPhase(phase, userId, em);
      }
    } catch (err) {
      request.state = DeletionRequestState.FAILED;
      request.lastError =
        err instanceof Error ? err.message : String(err).slice(0, 500);
      this.logger.error(
        `purge of request ${deletionRequestId} failed: ${request.lastError}`,
      );
      throw err;
    }

    // THE GATE. Everything above may have succeeded and still left data behind
    // — the database will not tell us. This is the only check that can.
    const report = await this.residue.verify(userId, em);
    request.residueCheckedAt = new Date();
    if (!report.clean) {
      request.state = DeletionRequestState.RESIDUE_FAILED;
      request.lastError = `residue check found ${report.residues.length} finding(s)`;
      await em.flush();
      this.logger.error(
        `residue check FAILED for request ${deletionRequestId}; users row retained for triage`,
      );
      throw new Error('Account deletion residue check failed');
    }

    // Certified clean — now, and only now, the account record itself.
    await this.deleteUsersRow(userId, em);
    await this.tombstone(request, em);
  }

  /**
   * Run one phase of the registry's ordered plan within the caller's transaction.
   */
  private async runPhase(
    phase: PurgePhase,
    userId: string,
    em: EntityManager,
  ): Promise<void> {
    // Handled inside the deletion request transaction (Task 4), not here.
    if (phase === PurgePhase.SYNCHRONOUS_PRE_PURGE) return;
    // Not table work: the account is already non-active and sessions revoked.
    if (phase === PurgePhase.QUIESCE) return;
    // The residue gate and the users row are handled explicitly by purge().
    if (phase === PurgePhase.RESIDUE_CHECK || phase === PurgePhase.USERS) {
      return;
    }
    if (phase === PurgePhase.STAMP_INFRASTRUCTURE_ATTRIBUTION) {
      await this.stampInfrastructureAttribution(userId, em);
      return;
    }
    if (phase === PurgePhase.TOMBSTONE_AND_SELF_CLEANUP) return;

    const entries = DATA_DISPOSITION_REGISTRY.filter(
      (entry) =>
        entry.phase === phase &&
        (entry.disposition === DataDisposition.DELETE ||
          entry.disposition === DataDisposition.RE_KEY),
    ).sort((a, b) => (a.phaseOrder ?? 0) - (b.phaseOrder ?? 0));

    for (const entry of entries) {
      await this.applyEntry(entry, userId, em);
    }
  }

  /**
   * Resolve `subject_user_id` on this user's infrastructure rows while the
   * domain rows those payloads join through still exist. Runs before every
   * domain deletion — see property (1) in the class docblock.
   *
   * Idempotent: rows already stamped are skipped, so a resumed purge re-runs
   * this harmlessly.
   */
  private async stampInfrastructureAttribution(
    userId: string,
    em: EntityManager,
  ): Promise<void> {
    const conn = em;

    for (const table of ['outbox_messages', 'worker_failed_jobs']) {
      // Direct: the payload carries the userId itself.
      await conn.execute(
        `UPDATE "${table}" SET "subject_user_id" = ?
         WHERE "subject_user_id" IS NULL AND payload->>'userId' = ?`,
        [userId, userId],
      );

      // Indirect: turnId -> synastry_turns.user_id.
      await conn.execute(
        `UPDATE "${table}" t SET "subject_user_id" = ?
         WHERE t."subject_user_id" IS NULL
           AND t.payload->>'turnId' IS NOT NULL
           AND EXISTS (SELECT 1 FROM "synastry_turns" s
                       WHERE s."id"::text = t.payload->>'turnId'
                         AND s."user_id" = ?)`,
        [userId, userId],
      );

      // Indirect: assistantMessageId -> messages -> conversations.user_id.
      await conn.execute(
        `UPDATE "${table}" t SET "subject_user_id" = ?
         WHERE t."subject_user_id" IS NULL
           AND t.payload->>'assistantMessageId' IS NOT NULL
           AND EXISTS (SELECT 1 FROM "messages" m
                       JOIN "conversations" c ON c."id" = m."conversation_id"
                       WHERE m."id"::text = t.payload->>'assistantMessageId'
                         AND c."user_id" = ?)`,
        [userId, userId],
      );
    }
  }

  /** Delete (or re-key) one registry entry's rows for this user. */
  private async applyEntry(
    entry: DataDispositionEntry,
    userId: string,
    em: EntityManager,
  ): Promise<void> {
    const conn = em;

    if (entry.disposition === DataDisposition.RE_KEY) {
      // Only the user linkage is removed; the row survives for accounting.
      if (entry.locatedBy.kind === LocatedByKind.DIRECT_COLUMN) {
        await conn.execute(
          `UPDATE "${entry.table}" SET "${entry.locatedBy.detail}" = NULL
           WHERE "${entry.locatedBy.detail}" = ?`,
          [userId],
        );
      }
      return;
    }

    if (entry.table === 'synastry_wallets') {
      // Preserve historical consumption before deleting the only legacy proof.
      // Set-based upsert is idempotent on resumed purge and shares its phase tx.
      await conn.execute(
        `insert into quota_counters (key, count)
         select 'quota:' || u.quota_subject_id || ':synastry-free:lifetime', 1
         from users u join synastry_wallets w on w.user_id = u.id
         where u.id = ? and u.quota_subject_id is not null
           and w.free_turns_remaining = 0
         on conflict (key) do update set count = greatest(quota_counters.count, 1)`,
        [userId],
      );
    }
    const predicate = this.predicateFor(entry);
    if (!predicate) return;
    await conn.execute(
      `DELETE FROM "${entry.table}" WHERE ${predicate}`,
      this.paramsFor(entry, userId),
    );
  }

  /**
   * Mirrors ResidueCheckerService.predicateFor — deliberately the same shapes,
   * derived from the same registry declarations, so a table cannot be deleted
   * one way and verified another.
   */
  private predicateFor(entry: DataDispositionEntry): string | null {
    // Located by subject-set membership rather than a FK walk — the registry
    // states this one in prose, so it gets the same dedicated predicate as
    // ResidueCheckerService.countFor rather than the JOIN_PATH parser below.
    if (entry.table === 'quota_subject_merges') {
      return (
        '"losing_subject_id" IN (SELECT "quota_subject_id" FROM "users" WHERE "id" = ?)' +
        ' OR "surviving_subject_id" IN (SELECT "quota_subject_id" FROM "users" WHERE "id" = ?)'
      );
    }
    switch (entry.locatedBy.kind) {
      case LocatedByKind.DIRECT_COLUMN:
        return `"${entry.locatedBy.detail}" = ?`;
      case LocatedByKind.SUBJECT_COLUMN:
        return `"subject_user_id" = ?`;
      case LocatedByKind.JOIN_PATH:
        return this.joinPredicate(entry.locatedBy.detail);
      case LocatedByKind.SELF:
      case LocatedByKind.KEY_PREFIX:
      case LocatedByKind.NOT_APPLICABLE:
      default:
        // SELF is the users row (handled last, explicitly). KEY_PREFIX is
        // quota, owned by the retention sweep because the subject deliberately
        // outlives the account.
        return null;
    }
  }

  private paramsFor(entry: DataDispositionEntry, userId: string): unknown[] {
    if (entry.table === 'quota_subject_merges') return [userId, userId];
    return [userId];
  }

  /** See ResidueCheckerService.joinPredicate — same construction. */
  private joinPredicate(path: string): string | null {
    const hops = path.split('->').map((hop) => hop.trim());
    const parseable = hops
      .slice(1)
      .every((hop) => /^[a-z_]+\.[a-z_]+$/.test(hop));
    if (hops.length < 2 || !parseable) return null;

    const [localColumn, ...rest] = hops;
    const segments: string[] = [];
    let parentRef = `"${localColumn}"`;
    let alias = 0;

    for (let i = 0; i < rest.length; i++) {
      const [table, column] = rest[i].split('.');
      const isLast = i === rest.length - 1;
      const next = rest[i + 1]?.split('.');

      if (!isLast && next?.[0] === table) {
        segments.push(
          `EXISTS (SELECT 1 FROM "${table}" t${alias} WHERE t${alias}."${column}" = ${parentRef}`,
        );
        parentRef = `t${alias}."${next[1]}"`;
        alias++;
        i++;
        continue;
      }

      segments.push(
        `EXISTS (SELECT 1 FROM "${table}" t${alias} WHERE t${alias}."id" = ${parentRef} AND t${alias}."${column}" = ?`,
      );
      alias++;
    }

    return segments.join(' AND ') + ')'.repeat(segments.length);
  }

  /** The last physical act. Nulls the single FK that references users. */
  private async deleteUsersRow(
    userId: string,
    em: EntityManager,
  ): Promise<void> {
    await em.execute(`DELETE FROM "users" WHERE "id" = ?`, [userId]);
  }

  /**
   * Reduce the request to a user-less tombstone: enough to keep the
   * idempotency guarantee and prove completion, nothing that identifies anyone.
   */
  private async tombstone(
    request: AccountDeletionRequest,
    em: EntityManager,
  ): Promise<void> {
    const completedAt = new Date();
    request.state = DeletionRequestState.PURGED;
    request.userId = null;
    request.responseBody = null;
    request.completedAt = completedAt;
    request.expiresAt = new Date(
      completedAt.getTime() + TOMBSTONE_RETENTION_DAYS * 24 * 60 * 60 * 1000,
    );
    await em.flush();
  }
}
