import {
  Injectable,
  CanActivate,
  ExecutionContext,
  Inject,
  Optional,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import {
  REQUIRES_TIER_KEY,
  type RequiredTier,
} from '../../decorators/requires-tier.decorator';
import { AppException } from '../../exceptions';
import {
  ENTITLEMENT_READER,
  type EntitlementReader,
} from '../entitlement-reader';

/**
 * TierGuard — API-level Premium gate.
 *
 * Usage: `@UseGuards(JwtAuthGuard, TierGuard)` + `@RequiresTier('premium')` on
 * the route. Permissive when a route carries no `@RequiresTier` metadata.
 *
 * Premium is decided via the EntitlementReader port (reads from subscription
 * table, cached). TierGuard no longer reads the JWT payload for premium state.
 */
@Injectable()
export class TierGuard implements CanActivate {
  constructor(
    private readonly reflector: Reflector,
    @Optional()
    @Inject(ENTITLEMENT_READER)
    private readonly entitlement: EntitlementReader | null,
  ) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const requiredTier = this.reflector.getAllAndOverride<
      RequiredTier | undefined
    >(REQUIRES_TIER_KEY, [context.getHandler(), context.getClass()]);

    // No tier requirement on this route → permissive.
    if (!requiredTier) {
      return true;
    }

    const request = context
      .switchToHttp()
      .getRequest<{ user?: { userId: string } }>();
    const user = request.user;

    if (!user?.userId || !this.entitlement) {
      throw new AppException('PREMIUM_REQUIRED', 403);
    }

    const isPremium = await this.entitlement.isPremium(user.userId);
    if (!isPremium) {
      throw new AppException('PREMIUM_REQUIRED', 403);
    }
    return true;
  }
}
