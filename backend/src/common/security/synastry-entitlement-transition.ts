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
      /**
       * The lineage (entitlementId) this transition concerns. Required so the
       * once-per-lineage paid-turn grant (C2) can gate on the entitlement's
       * own balance row instead of the wallet, which is destroyed on account
       * deletion.
       */
      lineageId: string;
      /** Verified successful yearly renewal period; never supplied by a clock sweep. */
      yearlyRenewalPeriodStart?: Date;
    },
  ): Promise<void>;
}
