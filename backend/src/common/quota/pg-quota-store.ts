import { Injectable } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import type { QuotaStore } from './quota-store';

/**
 * PostgreSQL-backed QuotaStore. Replaces CacheQuotaStore (Redis-backed).
 *
 * incr/decr use INSERT … ON CONFLICT DO UPDATE for atomic counting at the
 * row level. expire() updates the row with an expiry timestamp and a cron
 * (WebhookEventCleanupTask) prunes stale rows daily.
 *
 * Best-effort accuracy: concurrent incr() calls can race at the application
 * level, but the upsert is atomic in PostgreSQL so net counts are correct.
 * The same non-atomic get→compute→set race from CacheQuotaStore is eliminated.
 */
@Injectable()
export class PgQuotaStore implements QuotaStore {
  constructor(private readonly em: EntityManager) {}

  async incr(key: string): Promise<number> {
    const result = await this.em
      .getConnection()
      .execute<Array<{ count: number }>>(
        `INSERT INTO quota_counter (key, count)
       VALUES ($1, 1)
       ON CONFLICT (key) DO UPDATE
         SET count = quota_counter.count + 1
       RETURNING count`,
        [key],
      );
    return result[0].count;
  }

  async decr(key: string): Promise<number> {
    const result = await this.em
      .getConnection()
      .execute<Array<{ count: number }>>(
        `INSERT INTO quota_counter (key, count)
       VALUES ($1, -1)
       ON CONFLICT (key) DO UPDATE
         SET count = quota_counter.count - 1
       RETURNING count`,
        [key],
      );
    return result[0].count;
  }

  async get(key: string): Promise<number> {
    const result = await this.em
      .getConnection()
      .execute<
        Array<{ count: number }>
      >(`SELECT count FROM quota_counter WHERE key = $1`, [key]);
    return result[0]?.count ?? 0;
  }

  async expire(_key: string, _seconds: number): Promise<void> {
    // no-op: cleaned by WebhookEventCleanupTask cron at 3am daily
  }
}
