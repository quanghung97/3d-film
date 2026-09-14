import { EntitySchema } from '@mikro-orm/core';
import { User } from '@/modules/users/entities/user.entity';

export type StoreSubscriptionProvider = 'apple' | 'google';

/** Durable Store-defined identity and current account ownership for a subscription. */
export class SubscriptionLineage {
  id!: string;
  createdAt: Date = new Date();
  updatedAt: Date = new Date();
  provider!: StoreSubscriptionProvider;
  providerLineageKey!: string;
  currentOwnerUserId?: User | string;
}

export const subscriptionLineageSchema = new EntitySchema<SubscriptionLineage>({
  class: SubscriptionLineage,
  tableName: 'subscription_lineages',
  checks: [
    {
      name: 'subscription_lineages_provider_check',
      expression: `"provider" in ('apple', 'google')`,
    },
  ],
  indexes: [
    {
      properties: ['currentOwnerUserId'],
      name: 'subscription_lineages_current_owner_user_id_index',
    },
  ],
  uniques: [
    {
      properties: ['provider', 'providerLineageKey'],
      name: 'subscription_lineages_provider_lineage_key_unique',
    },
    {
      properties: ['id', 'provider'],
      name: 'subscription_lineages_id_provider_unique',
    },
  ],
  properties: {
    id: { type: 'uuid', primary: true, defaultRaw: 'gen_random_uuid()' },
    createdAt: { type: 'Date', onCreate: () => new Date() },
    updatedAt: {
      type: 'Date',
      onCreate: () => new Date(),
      onUpdate: () => new Date(),
    },
    provider: { type: 'text' },
    providerLineageKey: { type: 'text', fieldName: 'provider_lineage_key' },
    currentOwnerUserId: {
      kind: 'm:1',
      entity: () => User,
      mapToPk: true,
      joinColumn: 'current_owner_user_id',
      nullable: true,
      deleteRule: 'set null',
      foreignKeyName: 'subscription_lineages_current_owner_user_id_foreign',
    },
  },
});
