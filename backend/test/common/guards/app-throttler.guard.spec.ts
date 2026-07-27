// @ts-nocheck
import { AppThrottlerGuard } from '@/common/security/guards/app-throttler.guard';
import { AppException } from '@/common/exceptions';

/**
 * The throttler guard's over-limit hook must surface the catalog code QUOTA-001
 * (429) instead of the framework's default ThrottlerException, so the global
 * filter emits the { error, code } envelope auth.md specifies.
 */
describe('AppThrottlerGuard', () => {
  it('throwThrottlingException throws AppException QUOTA-001 (429)', async () => {
    const guard = Object.create(
      AppThrottlerGuard.prototype,
    ) as AppThrottlerGuard;

    await expect(
      (
        guard as unknown as {
          throwThrottlingException: () => Promise<void>;
        }
      ).throwThrottlingException(),
    ).rejects.toMatchObject({ code: 'QUOTA-001' });

    await expect(
      (
        guard as unknown as {
          throwThrottlingException: () => Promise<void>;
        }
      ).throwThrottlingException(),
    ).rejects.toBeInstanceOf(AppException);
  });

  it('getTracker keys by client IP', async () => {
    const guard = Object.create(
      AppThrottlerGuard.prototype,
    ) as AppThrottlerGuard;
    const tracker = await (
      guard as unknown as {
        getTracker: (req: Record<string, unknown>) => Promise<string>;
      }
    ).getTracker({ ip: '203.0.113.7' });
    expect(tracker).toBe('203.0.113.7');
  });
});
