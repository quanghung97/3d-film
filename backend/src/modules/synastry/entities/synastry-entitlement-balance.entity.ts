import { EntitySchema } from '@mikro-orm/core';
import { SubscriptionLineage } from '@/modules/payment/entities/subscription-lineage.entity';

/**
 * SYNASTRY_ENTITLEMENT_BALANCE — paid-turn grants, consumption, and top-up
 * history keyed to the entitlement (`subscription_lineages.id`), not the
 * user. RETAIN on account purge (data-disposition registry): a restored
 * purchase must never regain turns it already consumed, and a new account
 * must never re-farm the paid grant by deleting and re-claiming the same
 * lineage (C2).
 *
 * Standalone — does NOT extend `BaseEntity`. Its primary key IS the owning
 * lineage's id (an identifying FK, `ON DELETE RESTRICT`), not a freshly
 * generated uuid, and it needs no soft-delete/audit columns. Mirrors
 * `QuotaSubject`'s reasoning for the same "PK is not a generated id" shape.
 *
 * `paidTurnsGranted` is cumulative (the once-per-lineage initial grant plus
 * every uncapped yearly top-up). `paidTurnsConsumed` is the only durable
 * record of paid spend — `synastry_turns` rows are hard-deleted on purge, so
 * consumption can never be recovered by counting rows after a deletion.
 */
export class SynastryEntitlementBalance {
  lineageId!: SubscriptionLineage | string;
  paidTurnsGranted: number = 0;
  paidTurnsConsumed: number = 0;
  /** Set once — the first time this lineage is granted the paid cap. */
  initialGrantAt?: Date;
  /** Yearly anniversary top-up history, per-lineage (moved off the wallet). */
  lastTopupAt?: Date;
  /** Verified renewal period watermark, separate from legacy clock grants. */
  lastRenewalPeriodStart?: Date;
  createdAt!: Date;
  updatedAt!: Date;
}

export const synastryEntitlementBalanceSchema =
  new EntitySchema<SynastryEntitlementBalance>({
    class: SynastryEntitlementBalance,
    tableName: 'synastry_entitlement_balances',
    checks: [
      {
        name: 'synastry_entitlement_balances_consumed_check',
        expression:
          '"paid_turns_consumed" >= 0 and "paid_turns_granted" >= 0 ' +
          'and "paid_turns_consumed" <= "paid_turns_granted"',
      },
    ],
    properties: {
      lineageId: {
        kind: 'm:1',
        entity: () => SubscriptionLineage,
        primary: true,
        mapToPk: true,
        joinColumn: 'lineage_id',
        deleteRule: 'restrict',
        updateRule: 'no action',
        foreignKeyName: 'synastry_entitlement_balances_lineage_id_foreign',
      },
      paidTurnsGranted: {
        type: 'integer',
        default: 0,
        fieldName: 'paid_turns_granted',
      },
      paidTurnsConsumed: {
        type: 'integer',
        default: 0,
        fieldName: 'paid_turns_consumed',
      },
      initialGrantAt: {
        type: 'Date',
        nullable: true,
        fieldName: 'initial_grant_at',
      },
      lastRenewalPeriodStart: {
        type: 'Date', nullable: true, fieldName: 'last_renewal_period_start',
      },
      lastTopupAt: {
        type: 'Date',
        nullable: true,
        fieldName: 'last_topup_at',
      },
      createdAt: {
        type: 'Date',
        fieldName: 'created_at',
        onCreate: () => new Date(),
      },
      updatedAt: {
        type: 'Date',
        fieldName: 'updated_at',
        onCreate: () => new Date(),
        onUpdate: () => new Date(),
      },
    },
  });
