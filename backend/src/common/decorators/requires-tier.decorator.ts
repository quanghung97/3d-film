import { SetMetadata } from '@nestjs/common';

// Route-level subscription gate. Read by TierGuard (security/guards/tier.guard.ts).
export const REQUIRES_TIER_KEY = 'requiresTier';
export type RequiredTier = 'premium';
export const RequiresTier = (tier: RequiredTier) =>
  SetMetadata(REQUIRES_TIER_KEY, tier);
