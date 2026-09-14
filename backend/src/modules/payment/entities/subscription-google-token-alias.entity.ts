import { EntitySchema } from '@mikro-orm/core';
import { EncryptedType } from '@common/database/encrypted.type';
import { SubscriptionLineage } from './subscription-lineage.entity';

/** Verified Google purchase-token aliases that resolve to one Store lineage. */
export class SubscriptionGoogleTokenAlias {
  id!: string;
  lineageId!: SubscriptionLineage | string;
  purchaseTokenHash!: string;
  purchaseToken!: string;
  firstSeenAt!: Date;
  lastSeenAt!: Date;
  lastSeenAsCurrentAt?: Date;
}

export const subscriptionGoogleTokenAliasSchema =
  new EntitySchema<SubscriptionGoogleTokenAlias>({
    class: SubscriptionGoogleTokenAlias,
    tableName: 'subscription_google_token_aliases',
    checks: [
      {
        name: 'subscription_google_token_aliases_seen_at_check',
        expression: `"last_seen_at" >= "first_seen_at"`,
      },
    ],
    indexes: [
      {
        properties: ['lineageId', 'lastSeenAsCurrentAt'],
        name: 'subscription_google_token_aliases_lineage_last_current_index',
      },
    ],
    uniques: [
      {
        properties: ['purchaseTokenHash'],
        name: 'subscription_google_token_aliases_purchase_token_hash_unique',
      },
    ],
    properties: {
      id: { type: 'uuid', primary: true, defaultRaw: 'gen_random_uuid()' },
      lineageId: {
        kind: 'm:1',
        entity: () => SubscriptionLineage,
        mapToPk: true,
        joinColumn: 'lineage_id',
        deleteRule: 'cascade',
        foreignKeyName: 'subscription_google_token_aliases_lineage_id_foreign',
      },
      purchaseTokenHash: {
        type: 'string',
        fieldName: 'purchase_token_hash',
        columnType: 'varchar(64)',
      },
      purchaseToken: {
        type: EncryptedType,
        fieldName: 'purchase_token',
        columnType: 'text',
      },
      firstSeenAt: { type: 'Date', fieldName: 'first_seen_at' },
      lastSeenAt: { type: 'Date', fieldName: 'last_seen_at' },
      lastSeenAsCurrentAt: {
        type: 'Date',
        fieldName: 'last_seen_as_current_at',
        nullable: true,
      },
    },
  });
