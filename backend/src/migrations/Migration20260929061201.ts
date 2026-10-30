import { Migration } from '@mikro-orm/migrations';

/**
 * CR-20260929-strict-purchase-ownership §5/§9 — the audit ledger could not
 * express an owner -> null transition (`to_user_id` was `NOT NULL`, and the
 * CHECK admitted only `initial_claim`/`ownership_transfer`). Widens the
 * column to nullable and adds a third CHECK branch for `manual_release`
 * (`from_user_id` set, `to_user_id` null) — the manual recovery release step
 * in `StoreClaimService.releaseLineageOwner`.
 *
 * NOTE: `db:migration:create` also emitted 6 unrelated pre-existing drift
 * statements (`conversations` index ordering, `messages` content default +
 * partial unique index reformatting, `subscription_transaction_events` and
 * `subscriptions` check-constraint reformatting) — see
 * docs/specs/planning/entitlement-quota-ownership/entitlement-quota-ownership-2026-09-29-brainstorm.md
 * §9. Deliberately dropped from this migration; out of scope for this task.
 */
export class Migration20260929061201 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`alter table "subscription_ownership_events" drop constraint "subscription_ownership_events_type_users_check";`);
    this.addSql(`alter table "subscription_ownership_events" alter column "to_user_id" drop not null;`);
    this.addSql(`alter table "subscription_ownership_events" add constraint "subscription_ownership_events_type_users_check" check ("event_type" = 'initial_claim' and "from_user_id" is null or "event_type" = 'ownership_transfer' and "from_user_id" is not null and "from_user_id" <> "to_user_id" or "event_type" = 'manual_release' and "from_user_id" is not null and "to_user_id" is null);`);
  }

  override down(): void | Promise<void> {
    this.addSql(`alter table "subscription_ownership_events" drop constraint "subscription_ownership_events_type_users_check";`);
    this.addSql(`alter table "subscription_ownership_events" alter column "to_user_id" set not null;`);
    this.addSql(`alter table "subscription_ownership_events" add constraint "subscription_ownership_events_type_users_check" check (((event_type = 'initial_claim'::text) AND (from_user_id IS NULL)) OR ((event_type = 'ownership_transfer'::text) AND (from_user_id IS NOT NULL) AND (from_user_id <> to_user_id)));`);
  }

}
