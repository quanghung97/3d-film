import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';

/**
 * SYNASTRY_WALLET — per-user allowance pool for the FREE synastry turn and
 * saved partner profiles. Owns its OWN counters (does NOT reuse
 * common/quota). Paid-turn grants, consumption and top-up history live on
 * the entitlement instead (`SynastryEntitlementBalance`, keyed by
 * `subscription_lineages.id`) — see that entity's docblock — because this
 * table is hard-deleted on account purge and a Free allowance is the only
 * state that should reset with the account.
 *
 * `free_turns_remaining` starts at `SYNASTRY_FREE_TURN_CAP` and is
 * decremented by `spend` (free turn first) and refunded (+1) on AI failure.
 * `content_locked` gates `openTurn`/future `spend` when the subscription
 * lapses (applyDropLock / applyRepurchaseUnlock toggle it, never the grant).
 */
export class SynastryWallet extends BaseEntity {
  /** Owning user (1:1). No DB FK — uuid column + unique index only. */
  userId!: string;
  freeTurnsRemaining: number = 0;
  profilesUsed: number = 0;
  contentLocked: boolean = false;
}

export const synastryWalletSchema = new EntitySchema<
  SynastryWallet,
  BaseEntity
>({
  class: SynastryWallet,
  extends: baseEntitySchema,
  tableName: 'synastry_wallets',
  uniques: [
    { properties: ['userId'], name: 'synastry_wallets_user_id_unique' },
  ],
  properties: {
    userId: { type: 'uuid', fieldName: 'user_id' },
    freeTurnsRemaining: {
      type: 'integer',
      default: 0,
      fieldName: 'free_turns_remaining',
    },
    profilesUsed: {
      type: 'integer',
      default: 0,
      fieldName: 'profiles_used',
    },
    contentLocked: {
      type: 'boolean',
      default: false,
      fieldName: 'content_locked',
    },
  },
});
