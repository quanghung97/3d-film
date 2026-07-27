import { EntitySchema } from '@mikro-orm/core';

/**
 * SUBSCRIPTION_OWNERSHIP_LOG — audit trail for ownership transfers.
 *
 * Minimal entity (no base/soft-delete). Records when a subscription changes owner.
 * INDEX (provider, provider_subscription_id, occurred_at) for lookup.
 * INDEX (to_user_id) for finding transfers to a user.
 */
export class SubscriptionOwnershipLog {
  id!: string;
  subscriptionId?: string;
  provider!: string;
  providerSubscriptionId!: string;
  fromUserId?: string;
  toUserId?: string;
  reason!: string;
  occurredAt: Date = new Date();
}

export const subscriptionOwnershipLogSchema =
  new EntitySchema<SubscriptionOwnershipLog>({
    class: SubscriptionOwnershipLog,
    tableName: 'subscription_ownership_logs',
    indexes: [
      { properties: ['provider', 'providerSubscriptionId', 'occurredAt'] },
      { properties: ['toUserId'] },
    ],
    properties: {
      id: { type: 'uuid', primary: true, defaultRaw: 'gen_random_uuid()' },
      subscriptionId: {
        type: 'string',
        fieldName: 'subscription_id',
        nullable: true,
      },
      provider: { type: 'string' },
      providerSubscriptionId: {
        type: 'string',
        fieldName: 'provider_subscription_id',
      },
      fromUserId: { type: 'string', fieldName: 'from_user_id', nullable: true },
      toUserId: { type: 'string', fieldName: 'to_user_id', nullable: true },
      reason: { type: 'string' },
      occurredAt: {
        type: 'Date',
        fieldName: 'occurred_at',
        defaultRaw: 'now()',
      },
    },
  });
