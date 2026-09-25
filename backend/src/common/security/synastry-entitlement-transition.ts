import type { EntityManager } from '@mikro-orm/postgresql';

/** DI token for the synchronous Synastry entitlement transition port. */
export const SYNASTRY_ENTITLEMENT_TRANSITION =
  'SYNASTRY_ENTITLEMENT_TRANSITION';

export interface SynastryEntitlementTransition {
  apply(
    tx: EntityManager,
    transition: {
      previousOwnerId?: string | null;
      previousEntitling: boolean;
      nextOwnerId?: string | null;
      nextEntitling: boolean;
    },
  ): Promise<void>;
}
