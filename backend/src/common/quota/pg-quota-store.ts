import { Injectable } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import type { QuotaStore, QuotaTransaction } from './quota-store';

/**
 * PostgreSQL-backed QuotaStore.
 *
 * Uses PostgreSQL UPSERT for atomic increment/decrement.
 */
@Injectable()
export class PgQuotaStore implements QuotaStore {
  constructor(private readonly em: EntityManager) {}

  async incr(key: string, transaction?: QuotaTransaction): Promise<number> {
    const [row] = await this.execute<{ count: number }>(
      `
      INSERT INTO quota_counters (key, count)
      VALUES (?, 1)
      ON CONFLICT (key)
      DO UPDATE
        SET count = quota_counters.count + 1
      RETURNING count
      `,
      [key],
      transaction,
    );

    return Number(row.count);
  }

  async decr(key: string, transaction?: QuotaTransaction): Promise<number> {
    const [row] = await this.execute<{ count: number }>(
      `
      INSERT INTO quota_counters (key, count)
      VALUES (?, -1)
      ON CONFLICT (key)
      DO UPDATE
        SET count = quota_counters.count - 1
      RETURNING count
      `,
      [key],
      transaction,
    );

    return Number(row.count);
  }

  async get(key: string, transaction?: QuotaTransaction): Promise<number> {
    const [row] = await this.execute<{ count: number }>(
      `
      SELECT count
      FROM quota_counters
      WHERE key = ?
      `,
      [key],
      transaction,
    );

    return row ? Number(row.count) : 0;
  }

  async expire(
    _key: string,
    _seconds: number,
    _transaction?: QuotaTransaction,
  ): Promise<void> {
    // No-op — there is no per-row expiry column to refresh. The key itself
    // (`quota:{userId}:{taskType}:{YYYYMMDD|YYYYMM}`, see
    // QuotaService.periodKey) already encodes the row's expiry as its bucket
    // segment, so no separate TTL marker is needed. Expired rows are deleted
    // by the periodic QuotaCleanupTask (@Cron), never inline on a request.
  }

  /**
   * Execute quota SQL through the caller's transaction when present. The
   * ambient manager remains the default for the existing non-transactional
   * API, while a transactional manager supplies both its connection and
   * transaction context to MikroORM.
   */
  private async execute<T>(
    sql: string,
    params: any[],
    transaction?: QuotaTransaction,
  ): Promise<T[]> {
    if (transaction) {
      const result = await transaction
        .getConnection()
        .execute<T[]>(sql, params, 'all', transaction.getTransactionContext());
      return result as T[];
    }

    const result = await this.em.getConnection().execute<T[]>(sql, params);
    return result;
  }
}
