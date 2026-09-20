import { Injectable } from '@nestjs/common';

import type {
  EntitlementReader,
  EntitlementTier,
} from '@common/security/entitlement-reader';

import { CanonicalEntitlementService } from './canonical-entitlement.service';

const PREMIUM_CACHE_TTL_MS = 15 * 1000;
const PREMIUM_CACHE_MAX = 5000;

interface CacheEntry {
  tier: EntitlementTier;
  expiresAt: number;
}

/**
 * Resolves access exclusively from the aggregate of canonical Store
 * projections. Legacy subscription and catalog rows never grant entitlement.
 */
@Injectable()
export class EntitlementService implements EntitlementReader {
  private readonly cache = new Map<string, CacheEntry>();

  constructor(
    private readonly canonicalEntitlement: CanonicalEntitlementService,
  ) {}

  async isPremium(userId: string): Promise<boolean> {
    return (await this.getTier(userId)) === 'pro';
  }

  async getTier(userId: string): Promise<EntitlementTier> {
    const cached = this.cache.get(userId);
    if (cached && cached.expiresAt > Date.now()) {
      return cached.tier;
    }

    const tier = await this.canonicalEntitlement.getTier(userId);

    this.cache.set(userId, {
      tier,
      expiresAt: Date.now() + PREMIUM_CACHE_TTL_MS,
    });

    if (this.cache.size > PREMIUM_CACHE_MAX) {
      const oldest = this.cache.keys().next().value;
      if (oldest !== undefined) {
        this.cache.delete(oldest);
      }
    }

    return tier;
  }

  async invalidate(userId?: string): Promise<void> {
    if (userId) {
      this.cache.delete(userId);
    } else {
      this.cache.clear();
    }
  }
}
