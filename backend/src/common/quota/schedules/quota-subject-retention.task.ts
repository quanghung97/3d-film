import { Injectable } from '@nestjs/common';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import { Cron } from '@nestjs/schedule';
import { EntityManager, QueryResult } from '@mikro-orm/postgresql';

/**
 * Daily sweep that retires `quota_subjects` past their carryover window and
 * expired `quota_subject_merges` ledger rows (database reference, "Quota
 * subject lifetime" / "Merge ledger lifecycle").
 *
 * A subject is swept only when BOTH hold: `purge_after IS NOT NULL AND
 * purge_after < now()` AND no ACTIVE account owns it. Either alone is wrong
 * — a NULL check alone would delete a just-re-attached subject whose reset
 * had not committed, and an ownership check alone would delete a
 * legitimately-retained subject the moment its old owner's row disappeared.
 * `SKIP LOCKED` so the sweep never blocks, or is blocked by, a concurrent
 * adoption/merge taking the same subject's lock (Task 3c, "Locking
 * protocol"). Alias rows cascade with the subject (FK `ON DELETE CASCADE`).
 *
 * The merge ledger is deleted here on `expires_at`; a purged subject's
 * ledger rows are deleted directly by the account purge worker (Task 5, out
 * of scope here) — whichever comes first.
 */
@Injectable()
export class QuotaSubjectRetentionTask {
  constructor(
    @InjectPinoLogger(QuotaSubjectRetentionTask.name)
    private readonly logger: PinoLogger,
    private readonly em: EntityManager,
  ) {}

  @Cron('20 4 * * *') // every day at 04:20 UTC — after QuotaCleanupTask (03:50)
  async handleSweep(): Promise<void> {
    // Fork a contextual EM for this tick.
    const em = this.em.fork();

    const subjectsDeleted = await this.sweepExpiredSubjects(em);
    const ledgerRowsDeleted = await this.sweepExpiredLedgerRows(em);

    if (subjectsDeleted > 0 || ledgerRowsDeleted > 0) {
      this.logger.info(
        `Quota subject retention: purged ${subjectsDeleted} subject(s), ${ledgerRowsDeleted} merge ledger row(s)`,
      );
    }
  }

  private async sweepExpiredSubjects(em: EntityManager): Promise<number> {
    const result = await em.getConnection().execute<QueryResult>(
      `
      delete from quota_subjects
      where id in (
        select qs.id
        from quota_subjects qs
        where qs.purge_after is not null
          and qs.purge_after < now()
          -- Lifetime consumption must keep its identity aliases: deleting the
          -- subject would let a returning account farm the free allowance.
          and not exists (
            select 1 from quota_counters qc
            where qc.key = 'quota:' || qs.id || ':synastry-free:lifetime'
              and qc.count > 0
          )
          and not exists (
            select 1 from users u
            where u.quota_subject_id = qs.id and u.deletion_state = 'active'
          )
        for update skip locked
      )
      `,
      [],
      'run',
    );
    return result.affectedRows ?? 0;
  }

  private async sweepExpiredLedgerRows(em: EntityManager): Promise<number> {
    const result = await em
      .getConnection()
      .execute<QueryResult>(
        `delete from quota_subject_merges where expires_at < now()`,
        [],
        'run',
      );
    return result.affectedRows ?? 0;
  }
}
