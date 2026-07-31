import { Injectable } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import type { ThrottlerStorage } from '@nestjs/throttler';

type ThrottlerStorageRecord = {
  totalHits: number;
  timeToExpire: number;
  isBlocked: boolean;
  timeToBlockExpire: number;
};
/**
 * PostgreSQL-backed ThrottlerStorage. Replaces the Redis-backed
 * @nest-lab/throttler-storage-redis so rate-limit counters live in the same
 * PostgreSQL instance as the rest of the app.
 *
 * Concurrency: uses an INSERT … ON CONFLICT DO UPDATE (upsert) which is atomic
 * at the row level in PostgreSQL. Race conditions under very high concurrency can
 * over-count by 1 hit; this is acceptable (best-effort, not security-critical).
 *
 * blockDuration is not used because PostgreSQL does not natively block keys;
 * isBlocked / timeToBlockExpire are always 0/false.
 */
@Injectable()
export class PgThrottlerStorage implements ThrottlerStorage {
  constructor(private readonly em: EntityManager) {}

  async increment(
    key: string,
    ttl: number,
    _limit: number,
    _blockDuration: number,
    _throttlerName: string,
  ): Promise<ThrottlerStorageRecord> {
    // Throttling temporarily disabled: bypass the upsert and always report
    // 0 hits so ThrottlerGuard never blocks requests.
    // const ttlMs = ttl;
    // const result = await this.em
    //   .getConnection()
    //   .execute<Array<{ count: number; ttl_seconds: number }>>(
    //     `INSERT INTO throttle_hits (key, expires_at, count)
    //    VALUES (?, now() + (? * interval '1 millisecond'), 1)
    //    ON CONFLICT (key) DO UPDATE
    //      SET count = CASE
    //            WHEN throttle_hits.expires_at < now() THEN 1
    //            ELSE throttle_hits.count + 1
    //          END,
    //          expires_at = CASE
    //            WHEN throttle_hits.expires_at < now() THEN now() + (? * interval '1 millisecond')
    //            ELSE throttle_hits.expires_at
    //          END
    //    RETURNING count,
    //              GREATEST(0, EXTRACT(EPOCH FROM (expires_at - now()))::int * 1000) AS ttl_seconds`,
    //     [key, ttlMs, ttlMs],
    //   );

    // const row = result[0];
    return {
      totalHits: 0,
      timeToExpire: ttl,
      isBlocked: false,
      timeToBlockExpire: 0,
    };
  }
}
