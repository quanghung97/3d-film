import { Migration } from '@mikro-orm/migrations';

export class Migration20261030070948 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`drop index "conversations_user_id_last_message_at_id_index";`);
    this.addSql(`create index "conversations_user_id_last_message_at_id_index" on "conversations" ("user_id", "last_message_at" DESC, "id" DESC);`);

    this.addSql(`drop index "messages_conversation_id_active_assistant_unique";`);
    this.addSql(`alter table "messages" alter column "content" set default '';`);
    this.addSql(`create unique index "messages_conversation_id_active_assistant_unique" on "messages" ("conversation_id") where "role" = 'assistant' and "status" in ('queued', 'generating');`);

    this.addSql(`alter table "subscription_transaction_events" drop constraint "subscription_transaction_events_normalized_state_shape_check";`);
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
        );`);

    this.addSql(`alter table "subscriptions" drop constraint "subscriptions_canonical_entitling_check";`);
    this.addSql(`alter table "subscriptions" drop constraint "subscriptions_pending_product_effective_at_check";`);
    this.addSql(`alter table "subscriptions" add constraint "subscriptions_canonical_entitling_check" check ("lineage_id" is null or "is_entitling" is not null);`);
    this.addSql(`alter table "subscriptions" add constraint "subscriptions_pending_product_effective_at_check" check (
        "lineage_id" is null
        or ("pending_product_id" is null and "pending_effective_at" is null)
        or (
          "pending_product_id" is not null
          and "pending_effective_at" is not null
          and (
            "pending_product_id" = 'com.geniport.astara.monthly'
            or "pending_product_id" = 'com.geniport.astara.annual'
          )
        )
      );`);
  }

  override down(): void | Promise<void> {
    this.addSql(`drop index "conversations_user_id_last_message_at_id_index";`);
    this.addSql(`create index "conversations_user_id_last_message_at_id_index" on "conversations" ("user_id", "last_message_at" DESC, "id");`);

    this.addSql(`drop index "messages_conversation_id_active_assistant_unique";`);
    this.addSql(`alter table "messages" alter column "content" drop default;`);
    this.addSql(`create unique index "messages_conversation_id_active_assistant_unique" on "messages" ("conversation_id") where ((role)::text = 'assistant'::text) AND ((status)::text = ANY ((ARRAY['queued'::character varying, 'generating'::character varying])::text[]));`);

    this.addSql(`alter table "subscription_transaction_events" drop constraint "subscription_transaction_events_normalized_state_shape_check";`);
    this.addSql(`alter table "subscription_transaction_events" add constraint "subscription_transaction_events_normalized_state_shape_check" check (CHECK (((jsonb_typeof(normalized_state) = 'object'::text) AND (normalized_state ?& ARRAY['currentProductId'::text, 'billingPeriod'::text, 'status'::text, 'currentPeriodStart'::text, 'currentPeriodEnd'::text, 'autoRenewing'::text, 'isEntitling'::text, 'pendingProductId'::text, 'pendingEffectiveAt'::text, 'revokedAt'::text, 'revocationReason'::text]) AND ((normalized_state - ARRAY['currentProductId'::text, 'billingPeriod'::text, 'status'::text, 'currentPeriodStart'::text, 'currentPeriodEnd'::text, 'autoRenewing'::text, 'isEntitling'::text, 'pendingProductId'::text, 'pendingEffectiveAt'::text, 'revokedAt'::text, 'revocationReason'::text]) = '{}'::jsonb) AND (jsonb_typeof((normalized_state -> 'currentProductId'::text)) = 'string'::text) AND (jsonb_typeof((normalized_state -> 'billingPeriod'::text)) = 'string'::text) AND (jsonb_typeof((normalized_state -> 'status'::text)) = 'string'::text) AND (jsonb_typeof((normalized_state -> 'currentPeriodStart'::text)) = 'string'::text) AND (jsonb_typeof((normalized_state -> 'currentPeriodEnd'::text)) = 'string'::text) AND (jsonb_typeof((normalized_state -> 'autoRenewing'::text)) = 'boolean'::text) AND (jsonb_typeof((normalized_state -> 'isEntitling'::text)) = 'boolean'::text) AND (jsonb_typeof((normalized_state -> 'pendingProductId'::text)) = ANY (ARRAY['string'::text, 'null'::text])) AND (jsonb_typeof((normalized_state -> 'pendingEffectiveAt'::text)) = ANY (ARRAY['string'::text, 'null'::text])) AND (jsonb_typeof((normalized_state -> 'revokedAt'::text)) = ANY (ARRAY['string'::text, 'null'::text])) AND (jsonb_typeof((normalized_state -> 'revocationReason'::text)) = ANY (ARRAY['string'::text, 'null'::text])))) NOT VALID);`);

    this.addSql(`alter table "subscriptions" drop constraint "subscriptions_pending_product_effective_at_check";`);
    this.addSql(`alter table "subscriptions" drop constraint "subscriptions_canonical_entitling_check";`);
    this.addSql(`alter table "subscriptions" add constraint "subscriptions_pending_product_effective_at_check" check ((lineage_id IS NULL) OR ((pending_product_id IS NULL) AND (pending_effective_at IS NULL)) OR ((pending_product_id IS NOT NULL) AND (pending_effective_at IS NOT NULL) AND (pending_product_id = ANY (ARRAY['com.geniport.astara.monthly'::text, 'com.geniport.astara.annual'::text]))));`);
    this.addSql(`alter table "subscriptions" add constraint "subscriptions_canonical_entitling_check" check (CHECK (((lineage_id IS NULL) OR (is_entitling IS NOT NULL))) NOT VALID);`);
  }

}
