import { Injectable } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import type { QuotaStore } from './quota-store';

/**
 * PostgreSQL-backed QuotaStore.
 *
 * Uses PostgreSQL UPSERT for atomic increment/decrement.
 */
@Injectable()
export class PgQuotaStore implements QuotaStore {
  constructor(private readonly em: EntityManager) {}

  async incr(key: string): Promise<number> {
    const [row] = await this.em.getConnection().execute<{ count: number }[]>(
      `
      INSERT INTO quota_counters (key, count)
      VALUES (?, 1)
      ON CONFLICT (key)
      DO UPDATE
        SET count = quota_counters.count + 1
      RETURNING count
      `,
      [key],
    );

    return Number(row.count);
  }

  async decr(key: string): Promise<number> {
    const [row] = await this.em.getConnection().execute<{ count: number }[]>(
      `
      INSERT INTO quota_counters (key, count)
      VALUES (?, -1)
      ON CONFLICT (key)
      DO UPDATE
        SET count = quota_counters.count - 1
      RETURNING count
      `,
      [key],
    );

    return Number(row.count);
  }

  async get(key: string): Promise<number> {
    const [row] = await this.em.getConnection().execute<{ count: number }[]>(
      `
      SELECT count
      FROM quota_counters
      WHERE key = ?
      `,
      [key],
    );

    return row ? Number(row.count) : 0;
  }

  async expire(_key: string, _seconds: number): Promise<void> {
    // No-op — there is no per-row expiry column to refresh. The key itself
    // (`quota:{userId}:{taskType}:{YYYYMMDD|YYYYMM}`, see
    // QuotaService.periodKey) already encodes the row's expiry as its bucket
    // segment, so no separate TTL marker is needed. Expired rows are deleted
    // by the periodic QuotaCleanupTask (@Cron), never inline on a request.
  }
}
