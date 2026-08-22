import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';

/**
 * SYNASTRY_WALLET — per-user allowance pool for synastry turns and saved
 * partner profiles. Owns its OWN counters (does NOT reuse common/quota).
 *
 * `turns_remaining` starts at the tier cap (free 1 / paid 4) and is decremented
 * by `spend` and refunded (+1) on AI failure. `applyYearlyTopup` adds a fixed
 * block with no cap. `content_locked` gates `openTurn`/future `spend` when the
 * subscription lapses (applyDropLock / applyRepurchaseUnlock toggle it).
 */
export class SynastryWallet extends BaseEntity {
  /** Owning user (1:1). No DB FK — uuid column + unique index only. */
  userId!: string;
  turnsRemaining: number = 0;
  profilesUsed: number = 0;
  /** Set by `applyYearlyTopup` when a yearly anniversary is credited. */
  lastTopupAt?: Date;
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
    turnsRemaining: {
      type: 'integer',
      default: 0,
      fieldName: 'turns_remaining',
    },
    profilesUsed: {
      type: 'integer',
      default: 0,
      fieldName: 'profiles_used',
    },
    lastTopupAt: {
      type: 'Date',
      nullable: true,
      fieldName: 'last_topup_at',
    },
    contentLocked: {
      type: 'boolean',
      default: false,
      fieldName: 'content_locked',
    },
  },
});
