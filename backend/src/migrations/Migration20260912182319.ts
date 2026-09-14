import { Migration } from '@mikro-orm/migrations';

export class Migration20260912182319 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`alter table "subscription_transaction_events" drop constraint "subscription_transaction_events_normalized_state_shape_check";`);
    // Manual compatibility exception: Task-1 ledger rows predate isEntitling; MikroORM cannot express NOT VALID.
    this.addSql(`alter table "subscription_transaction_events" add constraint "subscription_transaction_events_normalized_state_shape_check" check (
          jsonb_typeof("normalized_state") = 'object'
          and "normalized_state" ?& array[
            'currentProductId', 'billingPeriod', 'status',
            'currentPeriodStart', 'currentPeriodEnd', 'autoRenewing', 'isEntitling',
            'pendingProductId', 'pendingEffectiveAt',
            'revokedAt', 'revocationReason'
          ]
          and (
            "normalized_state" - array[
              'currentProductId', 'billingPeriod', 'status',
              'currentPeriodStart', 'currentPeriodEnd', 'autoRenewing', 'isEntitling',
              'pendingProductId', 'pendingEffectiveAt',
              'revokedAt', 'revocationReason'
            ]
          ) = '{}'::jsonb
          and jsonb_typeof("normalized_state"->'currentProductId') = 'string'
          and jsonb_typeof("normalized_state"->'billingPeriod') = 'string'
          and jsonb_typeof("normalized_state"->'status') = 'string'
          and jsonb_typeof("normalized_state"->'currentPeriodStart') = 'string'
          and jsonb_typeof("normalized_state"->'currentPeriodEnd') = 'string'
          and jsonb_typeof("normalized_state"->'autoRenewing') = 'boolean'
          and jsonb_typeof("normalized_state"->'isEntitling') = 'boolean'
          and jsonb_typeof("normalized_state"->'pendingProductId') in ('string', 'null')
          and jsonb_typeof("normalized_state"->'pendingEffectiveAt') in ('string', 'null')
          and jsonb_typeof("normalized_state"->'revokedAt') in ('string', 'null')
          and jsonb_typeof("normalized_state"->'revocationReason') in ('string', 'null')
        ) not valid;`);

    this.addSql(`alter table "subscriptions" add "is_entitling" boolean null;`);
    // Manual compatibility exception: canonical Task-1 projections may have a lineage before this fact existed.
    this.addSql(`alter table "subscriptions" add constraint "subscriptions_canonical_entitling_check" check ("lineage_id" is null or "is_entitling" is not null) not valid;`);
  }

  override down(): void | Promise<void> {
    this.addSql(`alter table "subscription_transaction_events" drop constraint "subscription_transaction_events_normalized_state_shape_check";`);
    // Task-1's exact JSON shape rejects Task-2's additive fact, so remove it first.
    this.addSql(`update "subscription_transaction_events" set "normalized_state" = "normalized_state" - 'isEntitling' where "normalized_state" ? 'isEntitling';`);
    this.addSql(`alter table "subscription_transaction_events" add constraint "subscription_transaction_events_normalized_state_shape_check" check ((jsonb_typeof(normalized_state) = 'object'::text) AND (normalized_state ?& ARRAY['currentProductId'::text, 'billingPeriod'::text, 'status'::text, 'currentPeriodStart'::text, 'currentPeriodEnd'::text, 'autoRenewing'::text, 'pendingProductId'::text, 'pendingEffectiveAt'::text, 'revokedAt'::text, 'revocationReason'::text]) AND ((normalized_state - ARRAY['currentProductId'::text, 'billingPeriod'::text, 'status'::text, 'currentPeriodStart'::text, 'currentPeriodEnd'::text, 'autoRenewing'::text, 'pendingProductId'::text, 'pendingEffectiveAt'::text, 'revokedAt'::text, 'revocationReason'::text]) = '{}'::jsonb) AND (jsonb_typeof((normalized_state -> 'currentProductId'::text)) = 'string'::text) AND (jsonb_typeof((normalized_state -> 'billingPeriod'::text)) = 'string'::text) AND (jsonb_typeof((normalized_state -> 'status'::text)) = 'string'::text) AND (jsonb_typeof((normalized_state -> 'currentPeriodStart'::text)) = 'string'::text) AND (jsonb_typeof((normalized_state -> 'currentPeriodEnd'::text)) = 'string'::text) AND (jsonb_typeof((normalized_state -> 'autoRenewing'::text)) = 'boolean'::text) AND (jsonb_typeof((normalized_state -> 'pendingProductId'::text)) = ANY (ARRAY['string'::text, 'null'::text])) AND (jsonb_typeof((normalized_state -> 'pendingEffectiveAt'::text)) = ANY (ARRAY['string'::text, 'null'::text])) AND (jsonb_typeof((normalized_state -> 'revokedAt'::text)) = ANY (ARRAY['string'::text, 'null'::text])) AND (jsonb_typeof((normalized_state -> 'revocationReason'::text)) = ANY (ARRAY['string'::text, 'null'::text])));`);

    this.addSql(`alter table "subscriptions" drop constraint "subscriptions_canonical_entitling_check";`);
    this.addSql(`alter table "subscriptions" drop column "is_entitling";`);
  }

}
