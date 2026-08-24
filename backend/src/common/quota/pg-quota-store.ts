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
    // Drop rows for the same (user, taskType) whose day is older than today so
    // the table doesn't grow without bound. The current-day row (== key) is
    // never deleted; only the per-key UPSERT below mutates it, so the counter
    // stays correct and concurrent reservations don't lose updates.
    await this.purgeExpired(key);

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

  // Keys are `quota:{userId}:{taskType}:{YYYYMMDD}`; the date segment is
  // zero-padded so keys sort lexicographically by day. Delete every row sharing
  // the same `quota:{userId}:{taskType}:` prefix whose full key is older than
  // `key` (today). The current-day row equals `key` (not <) so it is spared.
  private async purgeExpired(key: string): Promise<void> {
    const lastColon = key.lastIndexOf(':');
    if (lastColon === -1) return;
    const prefix = key.slice(0, lastColon + 1); // includes trailing ':'

    await this.em
      .getConnection()
      .execute(`DELETE FROM quota_counters WHERE key LIKE ? AND key < ?`, [
        prefix + '%',
        key,
      ]);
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
    // No-op.
    // Expired rows are cleaned up by WebhookEventCleanupTask.
  }
}
