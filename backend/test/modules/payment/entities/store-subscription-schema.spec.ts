// @ts-nocheck
import { subscriptionLineageSchema } from '@/modules/payment/entities/subscription-lineage.entity';
import { subscriptionGoogleTokenAliasSchema } from '@/modules/payment/entities/subscription-google-token-alias.entity';
import { subscriptionOwnershipEventSchema } from '@/modules/payment/entities/subscription-ownership-event.entity';
import { subscriptionTransactionEventSchema } from '@/modules/payment/entities/subscription-transaction-event.entity';
import { subscriptionSchema } from '@/modules/payment/entities/subscription.entity';
import { SubscriptionStatus } from '@/modules/payment/enums';
import { webhookEventSchema } from '@/modules/payment/entities/webhook-event.entity';

const hasUnique = (schema: any, name: string, properties: string[]) => {
  expect(schema.meta.uniques).toEqual(
    expect.arrayContaining([
      expect.objectContaining({
        name,
        properties: expect.arrayContaining(properties),
      }),
    ]),
  );
};

const hasIndex = (schema: any, name: string, properties: string[]) => {
  expect(schema.meta.indexes).toEqual(
    expect.arrayContaining([
      expect.objectContaining({
        name,
        properties: expect.arrayContaining(properties),
      }),
    ]),
  );
};

const hasCheck = (schema: any, name: string) => {
  expect(schema.meta.checks).toEqual(
    expect.arrayContaining([expect.objectContaining({ name })]),
  );
};

const getCheckExpression = (schema: any, name: string) =>
  schema.meta.checks.find((check: any) => check.name === name)?.expression;

describe('Store subscription EntitySchema metadata', () => {
  it('represents all canonical Store statuses through SubscriptionStatus', () => {
    const canonicalStatuses: SubscriptionStatus[] = [
      SubscriptionStatus.ACTIVE,
      SubscriptionStatus.GRACE_PERIOD,
      SubscriptionStatus.BILLING_RETRY,
      SubscriptionStatus.EXPIRED,
      SubscriptionStatus.REVOKED,
      SubscriptionStatus.SUPERSEDED,
    ];

    expect(canonicalStatuses).toEqual([
      'active',
      'grace_period',
      'billing_retry',
      'expired',
      'revoked',
      'superseded',
    ]);
  });

  it('defines Apple and Google lineages as the unique durable ownership anchor', () => {
    expect(subscriptionLineageSchema.meta.tableName).toBe(
      'subscription_lineages',
    );
    expect(
      Object.keys(subscriptionLineageSchema.meta.properties).sort(),
    ).toEqual([
      'createdAt',
      'currentOwnerUserId',
      'id',
      'provider',
      'providerLineageKey',
      'updatedAt',
    ]);
    expect(subscriptionLineageSchema.meta.properties.provider.type).toBe(
      'text',
    );
    expect(
      subscriptionLineageSchema.meta.properties.currentOwnerUserId.nullable,
    ).toBe(true);
    expect(
      subscriptionLineageSchema.meta.properties.currentOwnerUserId
        .foreignKeyName,
    ).toBe('subscription_lineages_current_owner_user_id_foreign');
    hasCheck(subscriptionLineageSchema, 'subscription_lineages_provider_check');
    hasUnique(
      subscriptionLineageSchema,
      'subscription_lineages_provider_lineage_key_unique',
      ['provider', 'providerLineageKey'],
    );
    hasUnique(
      subscriptionLineageSchema,
      'subscription_lineages_id_provider_unique',
      ['id', 'provider'],
    );
    hasIndex(
      subscriptionLineageSchema,
      'subscription_lineages_current_owner_user_id_index',
      ['currentOwnerUserId'],
    );
  });

  it('keeps canonical projection columns nullable during the Phase-A expand', () => {
    const properties = subscriptionSchema.meta.properties;

    for (const property of [
      'lineageId',
      'currentProductId',
      'billingPeriod',
      'pendingProductId',
      'pendingEffectiveAt',
      'latestTransactionId',
      'storeSnapshotAt',
      'storeSnapshotId',
      'storeSnapshotHash',
      'lastStoreReconciledAt',
      'revokedAt',
      'revocationReason',
      'isEntitling',
    ]) {
      expect(properties[property].nullable).toBe(true);
    }

    expect(properties.lineageId.kind).toBe('m:1');
    expect(properties.lineageId.joinColumns).toEqual([
      'lineage_id',
      'provider',
    ]);
    expect(properties.storeSnapshotHash.columnType).toBe('varchar(64)');
    expect(
      getCheckExpression(
        subscriptionSchema,
        'subscriptions_store_snapshot_check',
      ),
    ).toContain(`"provider" = 'apple' and "store_snapshot_at" is not null`);
    expect(
      getCheckExpression(
        subscriptionSchema,
        'subscriptions_store_snapshot_check',
      ),
    ).toContain(`"provider" = 'google' and "store_snapshot_at" is null`);
    expect(properties.lastStoreReconciledAt.fieldName).toBe(
      'last_store_reconciled_at',
    );
    expect(properties.lineageId.foreignKeyName).toBe(
      'subscriptions_lineage_id_provider_foreign',
    );
    expect(subscriptionSchema.meta.uniques).toEqual(
      expect.arrayContaining([
        expect.objectContaining({
          name: 'subscriptions_lineage_id_unique',
          expression:
            'alter table "subscriptions" add constraint "subscriptions_lineage_id_unique" unique ("lineage_id")',
        }),
      ]),
    );
    hasIndex(
      subscriptionSchema,
      'subscriptions_status_store_snapshot_at_index',
      ['status', 'storeSnapshotAt'],
    );
    hasIndex(subscriptionSchema, 'subscriptions_pending_effective_at_index', [
      'pendingEffectiveAt',
    ]);
    hasIndex(subscriptionSchema, 'subscriptions_reconciliation_due_index', [
      'lastStoreReconciledAt',
      'id',
    ]);
    hasCheck(subscriptionSchema, 'subscriptions_store_product_period_check');
    hasCheck(
      subscriptionSchema,
      'subscriptions_pending_product_effective_at_check',
    );
    hasCheck(subscriptionSchema, 'subscriptions_canonical_period_end_check');
    hasCheck(subscriptionSchema, 'subscriptions_store_snapshot_check');
    hasCheck(subscriptionSchema, 'subscriptions_canonical_status_check');
    hasCheck(subscriptionSchema, 'subscriptions_canonical_entitling_check');
    expect(
      getCheckExpression(
        subscriptionSchema,
        'subscriptions_canonical_status_check',
      ),
    ).toBe(
      '"lineage_id" is null or "status"::text = \'active\'::text or "status"::text = \'grace_period\'::text or "status"::text = \'billing_retry\'::text or "status"::text = \'expired\'::text or "status"::text = \'revoked\'::text or "status"::text = \'superseded\'::text',
    );
  });

  it('maps Google token aliases to one lineage without exposing token material in the ledger', () => {
    expect(subscriptionGoogleTokenAliasSchema.meta.tableName).toBe(
      'subscription_google_token_aliases',
    );
    expect(
      subscriptionGoogleTokenAliasSchema.meta.properties.purchaseToken
        .columnType,
    ).toBe('text');
    expect(
      subscriptionGoogleTokenAliasSchema.meta.properties.lineageId
        .foreignKeyName,
    ).toBe('subscription_google_token_aliases_lineage_id_foreign');
    hasUnique(
      subscriptionGoogleTokenAliasSchema,
      'subscription_google_token_aliases_purchase_token_hash_unique',
      ['purchaseTokenHash'],
    );
    hasCheck(
      subscriptionGoogleTokenAliasSchema,
      'subscription_google_token_aliases_seen_at_check',
    );
    hasIndex(
      subscriptionGoogleTokenAliasSchema,
      'subscription_google_token_aliases_lineage_last_current_index',
      ['lineageId', 'lastSeenAsCurrentAt'],
    );

    const ledgerProperties = Object.keys(
      subscriptionTransactionEventSchema.meta.properties,
    );
    expect(ledgerProperties).toEqual(
      expect.not.arrayContaining([
        'rawReceipt',
        'receipt',
        'jws',
        'purchaseToken',
        'linkedPurchaseToken',
        'webhookBody',
      ]),
    );
  });

  it('defines immutable ownership and transaction audit schemas with their required constraints', () => {
    expect(subscriptionOwnershipEventSchema.meta.tableName).toBe(
      'subscription_ownership_events',
    );
    expect(
      subscriptionOwnershipEventSchema.meta.properties.lineageId.foreignKeyName,
    ).toBe('subscription_ownership_events_lineage_id_foreign');
    hasCheck(
      subscriptionOwnershipEventSchema,
      'subscription_ownership_events_type_users_check',
    );
    expect(
      getCheckExpression(
        subscriptionOwnershipEventSchema,
        'subscription_ownership_events_type_users_check',
      ),
    ).toBe(
      '"event_type" = \'initial_claim\' and "from_user_id" is null or "event_type" = \'ownership_transfer\' and "from_user_id" is not null and "from_user_id" <> "to_user_id" or "event_type" = \'manual_release\' and "from_user_id" is not null and "to_user_id" is null',
    );
    // CR-20260929-strict-purchase-ownership: a manual release detaches a
    // lineage from its owner (owner -> null) without a new owner, so the
    // audit row's to_user_id must accept null.
    expect(
      subscriptionOwnershipEventSchema.meta.properties.toUserId.nullable,
    ).toBe(true);
    hasIndex(
      subscriptionOwnershipEventSchema,
      'subscription_ownership_events_lineage_occurred_at_index',
      ['lineageId', 'occurredAt'],
    );
    hasIndex(
      subscriptionOwnershipEventSchema,
      'subscription_ownership_events_to_user_id_index',
      ['toUserId'],
    );

    expect(subscriptionTransactionEventSchema.meta.tableName).toBe(
      'subscription_transaction_events',
    );
    expect(
      subscriptionTransactionEventSchema.meta.properties.storeSnapshotAt
        .nullable,
    ).toBe(true);
    expect(
      subscriptionTransactionEventSchema.meta.properties.normalizedState.type,
    ).toBe('jsonb');
    expect(
      subscriptionTransactionEventSchema.meta.properties.lineageId
        .foreignKeyName,
    ).toBe('subscription_transaction_events_lineage_id_foreign');
    hasUnique(
      subscriptionTransactionEventSchema,
      'subscription_transaction_events_lineage_snapshot_hash_unique',
      ['lineageId', 'storeSnapshotHash'],
    );
    hasCheck(
      subscriptionTransactionEventSchema,
      'subscription_transaction_events_type_check',
    );
    hasCheck(
      subscriptionTransactionEventSchema,
      'subscription_transaction_events_normalized_state_shape_check',
    );
    const normalizedStateCheck = getCheckExpression(
      subscriptionTransactionEventSchema,
      'subscription_transaction_events_normalized_state_shape_check',
    );
    expect(normalizedStateCheck).toContain(
      'jsonb_typeof("normalized_state") = \'object\'',
    );
    expect(normalizedStateCheck).toContain('"normalized_state" ?& array[');
    expect(normalizedStateCheck).toContain('"normalized_state" - array[');
    for (const key of [
      'currentProductId',
      'billingPeriod',
      'status',
      'currentPeriodStart',
      'currentPeriodEnd',
      'autoRenewing',
      'pendingProductId',
      'pendingEffectiveAt',
      'revokedAt',
      'revocationReason',
      'isEntitling',
    ]) {
      expect(normalizedStateCheck).toContain(`'${key}'`);
    }
    expect(normalizedStateCheck).toContain(
      "jsonb_typeof(\"normalized_state\"->'autoRenewing') = 'boolean'",
    );
    expect(normalizedStateCheck).toContain(
      "jsonb_typeof(\"normalized_state\"->'isEntitling') = 'boolean'",
    );
    expect(normalizedStateCheck).toContain(
      "jsonb_typeof(\"normalized_state\"->'pendingProductId') in ('string', 'null')",
    );
    hasIndex(
      subscriptionTransactionEventSchema,
      'subscription_transaction_events_lineage_store_snapshot_at_index',
      ['lineageId', 'storeSnapshotAt'],
    );
  });

  it('retains webhook provider/event dedup while adding nullable ordered-application evidence', () => {
    const properties = webhookEventSchema.meta.properties;

    for (const property of [
      'lineageId',
      'storeEventAt',
      'storeSnapshotAt',
      'storeSnapshotHash',
      'outcome',
      'processedAt',
    ]) {
      expect(properties[property].nullable).toBe(true);
    }

    expect(properties.lineageId.foreignKeyName).toBe(
      'webhook_events_lineage_id_foreign',
    );
    hasUnique(webhookEventSchema, 'webhook_event_provider_event_id_unique', [
      'provider',
      'eventId',
    ]);
    hasCheck(webhookEventSchema, 'webhook_events_outcome_check');
    hasIndex(
      webhookEventSchema,
      'webhook_events_lineage_store_event_at_index',
      ['lineageId', 'storeEventAt'],
    );
  });
});
