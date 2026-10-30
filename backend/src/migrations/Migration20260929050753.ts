import { Migration } from '@mikro-orm/migrations';

/**
 * C5: audit-only column recording Apple's `inAppOwnershipType` ('PURCHASED' |
 * 'FAMILY_SHARED') on the purchase ledger. Nullable — Google has no
 * equivalent. Excluded from `store_snapshot_hash` (see apple/google adapters)
 * so it never perturbs the replay-idempotency key.
 *
 * NOTE: `db:migration:create` also emitted 9 unrelated pre-existing drift
 * statements (conversations index, messages content default/index,
 * subscription_transaction_events normalized_state check reformatting,
 * subscriptions_canonical_entitling_check reformatting) — see
 * docs/specs/planning/entitlement-quota-ownership/entitlement-quota-ownership-2026-09-29-brainstorm.md
 * §9. Deliberately dropped from this migration; out of scope for this task.
 */
export class Migration20260929050753 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`alter table "subscription_transaction_events" add "in_app_ownership_type" text null;`);
  }

  override down(): void | Promise<void> {
    this.addSql(`alter table "subscription_transaction_events" drop column "in_app_ownership_type";`);
  }

}
