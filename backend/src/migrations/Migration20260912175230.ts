import { Migration } from '@mikro-orm/migrations';

export class Migration20260912175230 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`create table "subscription_lineages" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "provider" text not null, "provider_lineage_key" text not null, "current_owner_user_id" uuid null, primary key ("id"));`);
    this.addSql(`create index "subscription_lineages_current_owner_user_id_index" on "subscription_lineages" ("current_owner_user_id");`);
    this.addSql(`alter table "subscription_lineages" add constraint "subscription_lineages_provider_lineage_key_unique" unique ("provider", "provider_lineage_key");`);
    this.addSql(`alter table "subscription_lineages" add constraint "subscription_lineages_id_provider_unique" unique ("id", "provider");`);

    this.addSql(`create table "subscription_transaction_events" ("id" uuid not null default gen_random_uuid(), "lineage_id" uuid not null, "store_snapshot_hash" varchar(64) not null, "store_snapshot_at" timestamptz not null, "store_snapshot_id" text not null, "event_type" text not null, "latest_transaction_id" text not null, "normalized_state" jsonb not null, "applied_at" timestamptz not null default now(), primary key ("id"));`);
    this.addSql(`create index "subscription_transaction_events_lineage_store_snapshot_at_index" on "subscription_transaction_events" ("lineage_id", "store_snapshot_at");`);
    this.addSql(`alter table "subscription_transaction_events" add constraint "subscription_transaction_events_lineage_snapshot_hash_unique" unique ("lineage_id", "store_snapshot_hash");`);

    this.addSql(`create table "subscription_ownership_events" ("id" uuid not null default gen_random_uuid(), "lineage_id" uuid not null, "from_user_id" uuid null, "to_user_id" uuid not null, "event_type" text not null, "store_snapshot_id" text not null, "store_snapshot_hash" varchar(64) not null, "occurred_at" timestamptz not null default now(), primary key ("id"));`);
    this.addSql(`create index "subscription_ownership_events_lineage_occurred_at_index" on "subscription_ownership_events" ("lineage_id", "occurred_at");`);
    this.addSql(`create index "subscription_ownership_events_to_user_id_index" on "subscription_ownership_events" ("to_user_id");`);

    this.addSql(`create table "subscription_google_token_aliases" ("id" uuid not null default gen_random_uuid(), "lineage_id" uuid not null, "purchase_token_hash" varchar(64) not null, "purchase_token" text not null, "first_seen_at" timestamptz not null, "last_seen_at" timestamptz not null, "last_seen_as_current_at" timestamptz null, primary key ("id"));`);
    this.addSql(`create index "subscription_google_token_aliases_lineage_last_current_index" on "subscription_google_token_aliases" ("lineage_id", "last_seen_as_current_at");`);
    this.addSql(`alter table "subscription_google_token_aliases" add constraint "subscription_google_token_aliases_purchase_token_hash_unique" unique ("purchase_token_hash");`);

    this.addSql(`alter table "subscription_lineages" add constraint "subscription_lineages_current_owner_user_id_foreign" foreign key ("current_owner_user_id") references "users" ("id") on delete set null;`);
    this.addSql(`alter table "subscription_lineages" add constraint "subscription_lineages_provider_check" check ("provider" in ('apple', 'google'));`);

    this.addSql(`alter table "subscription_transaction_events" add constraint "subscription_transaction_events_lineage_id_foreign" foreign key ("lineage_id") references "subscription_lineages" ("id") on delete restrict;`);
    this.addSql(`alter table "subscription_transaction_events" add constraint "subscription_transaction_events_type_check" check ("event_type" in ('purchase', 'renewal', 'refund_or_revocation', 'material_state_change'));`);
    this.addSql(`alter table "subscription_transaction_events" add constraint "subscription_transaction_events_normalized_state_shape_check" check (
          jsonb_typeof("normalized_state") = 'object'
          and "normalized_state" ?& array[
            'currentProductId', 'billingPeriod', 'status',
            'currentPeriodStart', 'currentPeriodEnd', 'autoRenewing',
            'pendingProductId', 'pendingEffectiveAt',
            'revokedAt', 'revocationReason'
          ]
          and (
            "normalized_state" - array[
              'currentProductId', 'billingPeriod', 'status',
              'currentPeriodStart', 'currentPeriodEnd', 'autoRenewing',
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
          and jsonb_typeof("normalized_state"->'pendingProductId') in ('string', 'null')
          and jsonb_typeof("normalized_state"->'pendingEffectiveAt') in ('string', 'null')
          and jsonb_typeof("normalized_state"->'revokedAt') in ('string', 'null')
          and jsonb_typeof("normalized_state"->'revocationReason') in ('string', 'null')
        );`);

    this.addSql(`alter table "subscription_ownership_events" add constraint "subscription_ownership_events_lineage_id_foreign" foreign key ("lineage_id") references "subscription_lineages" ("id") on delete restrict;`);
    this.addSql(`alter table "subscription_ownership_events" add constraint "subscription_ownership_events_type_users_check" check ("event_type" = 'initial_claim' and "from_user_id" is null or "event_type" = 'ownership_transfer' and "from_user_id" is not null and "from_user_id" <> "to_user_id");`);

    this.addSql(`alter table "subscription_google_token_aliases" add constraint "subscription_google_token_aliases_lineage_id_foreign" foreign key ("lineage_id") references "subscription_lineages" ("id") on delete cascade;`);
    this.addSql(`alter table "subscription_google_token_aliases" add constraint "subscription_google_token_aliases_seen_at_check" check ("last_seen_at" >= "first_seen_at");`);

    this.addSql(`alter table "subscriptions" add "lineage_id" uuid null, add "current_product_id" text null, add "billing_period" text null, add "pending_product_id" text null, add "pending_effective_at" timestamptz null, add "latest_transaction_id" text null, add "store_snapshot_at" timestamptz null, add "store_snapshot_id" text null, add "store_snapshot_hash" varchar(64) null, add "revoked_at" timestamptz null, add "revocation_reason" text null;`);
    this.addSql(`alter table "subscriptions" add constraint "subscriptions_lineage_id_provider_foreign" foreign key ("lineage_id", "provider") references "subscription_lineages" ("id", "provider") on delete no action;`);
    this.addSql(`create index "subscriptions_status_store_snapshot_at_index" on "subscriptions" ("status", "store_snapshot_at");`);
    this.addSql(`create index "subscriptions_pending_effective_at_index" on "subscriptions" ("pending_effective_at");`);
    this.addSql(`alter table "subscriptions" add constraint "subscriptions_lineage_id_unique" unique ("lineage_id");`);
    this.addSql(`alter table "subscriptions" add constraint "subscriptions_store_product_period_check" check (
        "lineage_id" is null
        or (
          "current_product_id" is not null
          and "billing_period" is not null
          and (
            ("current_product_id" = 'com.geniport.lifelight.monthly' and "billing_period" = 'monthly')
            or ("current_product_id" = 'com.geniport.lifelight.annual' and "billing_period" = 'yearly')
          )
        )
      );`);
    this.addSql(`alter table "subscriptions" add constraint "subscriptions_pending_product_effective_at_check" check (
        "lineage_id" is null
        or ("pending_product_id" is null and "pending_effective_at" is null)
        or (
          "pending_product_id" is not null
          and "pending_effective_at" is not null
          and (
            "pending_product_id" = 'com.geniport.lifelight.monthly'
            or "pending_product_id" = 'com.geniport.lifelight.annual'
          )
        )
      );`);
    this.addSql(`alter table "subscriptions" add constraint "subscriptions_canonical_period_end_check" check ("lineage_id" is null or "current_period_end" is not null);`);
    this.addSql(`alter table "subscriptions" add constraint "subscriptions_store_snapshot_check" check (
        "lineage_id" is null
        or ("latest_transaction_id" is not null
          and "store_snapshot_at" is not null
          and "store_snapshot_id" is not null
          and "store_snapshot_hash" is not null)
      );`);
    this.addSql(`alter table "subscriptions" add constraint "subscriptions_canonical_status_check" check ("lineage_id" is null or "status"::text = 'active'::text or "status"::text = 'grace_period'::text or "status"::text = 'billing_retry'::text or "status"::text = 'expired'::text or "status"::text = 'revoked'::text or "status"::text = 'superseded'::text);`);

    this.addSql(`alter table "webhook_events" add "lineage_id" uuid null, add "store_event_at" timestamptz null, add "store_snapshot_at" timestamptz null, add "store_snapshot_hash" varchar(64) null, add "outcome" text null, add "processed_at" timestamptz null;`);
    this.addSql(`alter table "webhook_events" add constraint "webhook_events_lineage_id_foreign" foreign key ("lineage_id") references "subscription_lineages" ("id") on delete no action;`);
    this.addSql(`create index "webhook_events_lineage_store_event_at_index" on "webhook_events" ("lineage_id", "store_event_at");`);
    this.addSql(`alter table "webhook_events" add constraint "webhook_events_outcome_check" check (
        "outcome" is null
        or "outcome" in ('applied', 'ignored_stale', 'ignored_no_lineage', 'ignored_noop')
      );`);
  }

  override down(): void | Promise<void> {
    this.addSql(`alter table "subscription_transaction_events" drop constraint "subscription_transaction_events_lineage_id_foreign";`);
    this.addSql(`alter table "subscription_ownership_events" drop constraint "subscription_ownership_events_lineage_id_foreign";`);
    this.addSql(`alter table "subscription_google_token_aliases" drop constraint "subscription_google_token_aliases_lineage_id_foreign";`);
    this.addSql(`alter table "subscriptions" drop constraint "subscriptions_lineage_id_provider_foreign";`);
    this.addSql(`alter table "webhook_events" drop constraint "webhook_events_lineage_id_foreign";`);

    this.addSql(`drop table if exists "subscription_lineages" cascade;`);
    this.addSql(`drop table if exists "subscription_transaction_events" cascade;`);
    this.addSql(`drop table if exists "subscription_ownership_events" cascade;`);
    this.addSql(`drop table if exists "subscription_google_token_aliases" cascade;`);

    this.addSql(`drop index "subscriptions_status_store_snapshot_at_index";`);
    this.addSql(`drop index "subscriptions_pending_effective_at_index";`);
    this.addSql(`alter table "subscriptions" drop constraint "subscriptions_lineage_id_unique";`);
    this.addSql(`alter table "subscriptions" drop constraint "subscriptions_store_product_period_check";`);
    this.addSql(`alter table "subscriptions" drop constraint "subscriptions_pending_product_effective_at_check";`);
    this.addSql(`alter table "subscriptions" drop constraint "subscriptions_canonical_period_end_check";`);
    this.addSql(`alter table "subscriptions" drop constraint "subscriptions_store_snapshot_check";`);
    this.addSql(`alter table "subscriptions" drop constraint "subscriptions_canonical_status_check";`);
    this.addSql(`alter table "subscriptions" drop column "lineage_id", drop column "current_product_id", drop column "billing_period", drop column "pending_product_id", drop column "pending_effective_at", drop column "latest_transaction_id", drop column "store_snapshot_at", drop column "store_snapshot_id", drop column "store_snapshot_hash", drop column "revoked_at", drop column "revocation_reason";`);

    this.addSql(`drop index "webhook_events_lineage_store_event_at_index";`);
    this.addSql(`alter table "webhook_events" drop constraint "webhook_events_outcome_check";`);
    this.addSql(`alter table "webhook_events" drop column "lineage_id", drop column "store_event_at", drop column "store_snapshot_at", drop column "store_snapshot_hash", drop column "outcome", drop column "processed_at";`);
  }

}
