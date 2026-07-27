import { Injectable } from '@nestjs/common';
import { ThrottlerGuard } from '@nestjs/throttler';

import { AppException } from '../../exceptions';

/**
 * Global throttler guard. Two repo-specific overrides:
 *
 * - `throwThrottlingException` raises the catalog code QUOTA-001 (429) instead
 *   of the framework's ThrottlerException, so the global filter emits the
 *   { error, code } envelope the API contract requires (08-error-catalog.md).
 * - `getTracker` keys by user id when authenticated, else by client IP — so
 *   anonymous auth routes (social sign-in) are limited per IP.
 */
@Injectable()
export class AppThrottlerGuard extends ThrottlerGuard {
  protected getTracker(req: Record<string, any>): Promise<string> {
    const userId = req.user?.userId as string | undefined;
    const ip = (req.ips?.length ? req.ips[0] : req.ip) as string;
    return Promise.resolve(userId ?? ip);
  }

  protected throwThrottlingException(): Promise<void> {
    return Promise.reject(new AppException('QUOTA-001', 429));
  }
}
