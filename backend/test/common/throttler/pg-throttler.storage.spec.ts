// @ts-nocheck
import { jest } from '@jest/globals';
import { PgThrottlerStorage } from '@/common/throttler/pg-throttler.storage';

describe('PgThrottlerStorage', () => {
  it('atomically increments the shared PostgreSQL counter', async () => {
    const execute = jest.fn().mockResolvedValue([{ count: 2, ttl_ms: 42_000 }]);
    const storage = new PgThrottlerStorage({
      getConnection: () => ({ execute }),
    } as never);

    await expect(
      storage.increment('ip:203.0.113.7', 60_000, 100, 0, 'default'),
    ).resolves.toEqual({
      totalHits: 2,
      timeToExpire: 42_000,
      isBlocked: false,
      timeToBlockExpire: 0,
    });

    expect(execute).toHaveBeenCalledWith(
      expect.stringContaining('INSERT INTO throttle_hits'),
      ['ip:203.0.113.7', 60_000, 60_000],
    );
  });
});
