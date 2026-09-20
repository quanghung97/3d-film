import { Injectable } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';

import type { EntitlementTier } from '@common/security/entitlement-reader';

import { Subscription } from '../entities/subscription.entity';

/**
 * Reads the canonical Store projection only.
 *
 * This is deliberately lower-level than PaymentStateService:
 * it must not depend on quota or composed payment snapshots.
 */
@Injectable()
export class CanonicalEntitlementService {
  constructor(private readonly em: EntityManager) {}

  async getTier(userId: string): Promise<EntitlementTier> {
    const subscriptions = await this.em.find(
      Subscription,
      {
        lineageId: { currentOwnerUserId: userId },
      } as any,
    );

    const isPremium = subscriptions.some(
      (subscription) =>
        Boolean(subscription.lineageId) &&
        subscription.isEntitling === true,
    );

    return isPremium ? 'pro' : 'free';
  }
}