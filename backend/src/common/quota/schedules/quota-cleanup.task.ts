import { Injectable } from '@nestjs/common';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import { Cron } from '@nestjs/schedule';
import { EntityManager, QueryResult } from '@mikro-orm/postgresql';

// Grace padding added on top of "today"/"this month" before a bucket is
// considered safe to delete. QuotaService.periodKey() buckets by the DAY/MONTH
// in the user's own IANA timezone, but this cron has no per-user timezone
// context — a 2-unit grace comfortably absorbs the max ~1 calendar-day skew
// between any IANA offset (UTC-12..UTC+14) and this process's UTC clock, so a
// still-active counter is never deleted.
const DAILY_GRACE_DAYS = 2;
const MONTHLY_GRACE_MONTHS = 2;

// `dev{epoch/300}` buckets (QuotaService's shortened non-production period)
// are minutes long, so anything older than an hour is certainly dead. They
// never appear in production, but without this branch they would accumulate
// forever in a dev database: their bucket is 10 chars wide and so matches
// neither the daily (8) nor the monthly (6) rule below.
const DEV_BUCKET_PREFIX = 'dev';
const DEV_GRACE_SECONDS = 60 * 60;
const DEV_PERIOD_SECONDS = 5 * 60;

/**
 * Daily sweep that deletes expired `quota_counters` rows.
 *
 * Keys are `quota:{userId}:{taskType}:{bucket}` (QuotaService.periodKey) — the
 * bucket segment IS the row's expiry marker: `YYYYMMDD` (8 chars) for a
 * `daily` task type, `YYYYMM` (6 chars) for a `monthly` one. There is no
 * separate `expires_at` column (and none is needed — the key already encodes
 * it), so a row is safely deletable once its bucket falls behind the
 * grace-padded cutoff for its width.
 *
 * This is the ONLY place `quota_counters` rows are deleted — `PgQuotaStore`
 * no longer purges inline on the `incr()` hot path.
 */
@Injectable()
export class QuotaCleanupTask {
  constructor(
    @InjectPinoLogger(QuotaCleanupTask.name)
    private readonly logger: PinoLogger,
    private readonly em: EntityManager,
  ) {}

  @Cron('50 3 * * *') // every day at 03:50 UTC
  async handleCleanup(): Promise<void> {
    // Fork a contextual EM for this tick.
    const em = this.em.fork();

    const dailyCutoff = this.dailyCutoffYYYYMMDD();
    const monthlyCutoff = this.monthlyCutoffYYYYMM();

    const result = await em.getConnection().execute<QueryResult>(
      `
      DELETE FROM quota_counters
      WHERE split_part(key, ':', 4) <> 'lifetime'
        AND (
        (length(split_part(key, ':', 4)) = 8 AND split_part(key, ':', 4) < ?)
        OR
        (length(split_part(key, ':', 4)) = 6 AND split_part(key, ':', 4) < ?)
        OR
        (split_part(key, ':', 4) LIKE '${DEV_BUCKET_PREFIX}%'
          AND substr(split_part(key, ':', 4), ${DEV_BUCKET_PREFIX.length + 1})
              ~ '^[0-9]+$'
          AND substr(split_part(key, ':', 4), ${DEV_BUCKET_PREFIX.length + 1})::bigint < ?)
        )
      `,
      [dailyCutoff, monthlyCutoff, this.devCutoffBucket()],
      'run',
    );

    const deleted = result.affectedRows ?? 0;
    if (deleted > 0) {
      this.logger.info(`Cleaned up ${deleted} expired quota counter(s)`);
    }
  }

  private dailyCutoffYYYYMMDD(): string {
    const d = new Date();
    d.setUTCDate(d.getUTCDate() - DAILY_GRACE_DAYS);
    return d.toISOString().slice(0, 10).replace(/-/g, '');
  }

  /** Oldest dev bucket still worth keeping: one hour back, in bucket units. */
  private devCutoffBucket(): number {
    return Math.floor(
      (Date.now() / 1000 - DEV_GRACE_SECONDS) / DEV_PERIOD_SECONDS,
    );
  }

  private monthlyCutoffYYYYMM(): string {
    const d = new Date();
    d.setUTCMonth(d.getUTCMonth() - MONTHLY_GRACE_MONTHS);
    return d.toISOString().slice(0, 7).replace('-', '');
  }
}
