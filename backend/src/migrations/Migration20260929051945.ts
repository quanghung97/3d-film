import { Migration } from '@mikro-orm/migrations';

/**
 * C2 — Synastry paid turns move from user identity to entitlement identity
 * (`subscription_lineages.id`), so account deletion cannot reset remaining
 * paid turns, consumed paid turns, or top-up eligibility (see
 * docs/specs/planning/entitlement-quota-ownership/entitlement-quota-ownership-2026-09-29-brainstorm.md
 * §3-4).
 *
 * - `synastry_entitlement_balances` — new table, RETAIN on account purge,
 *   `lineage_id` FK `ON DELETE RESTRICT` so it outlives the account.
 * - `synastry_turns.paid_turn` — records which bucket a spend drew from, so
 *   a refund credits the correct bucket back.
 * - `synastry_wallets` — keeps only user-scoped state: `turns_remaining`
 *   renamed to `free_turns_remaining`, and `last_topup_at` (now per-lineage,
 *   on the balance row) dropped.
 * - Data backfill (best-effort, see the comment in `up()`): existing wallets
 *   only ever stored one COMBINED remaining count, never a granted/consumed
 *   split, so historical paid consumption before this migration is NOT
 *   reconstructible. For every currently-owned lineage, the owner's current
 *   combined balance is split at the free cap (1) into the wallet's free
 *   turn and the balance's paid grant, with zero recorded consumption —
 *   this conserves the user's current total remaining turns exactly, but
 *   cannot recover how many paid turns were already spent pre-migration.
 *
 * NOTE: `db:migration:create` also emitted 4 unrelated pre-existing drift
 * statements (`conversations` index ordering, `messages` content default +
 * partial unique index reformatting, `subscription_transaction_events` and
 * `subscriptions` check-constraint reformatting) — see the design doc §9.
 * Deliberately dropped from this migration; out of scope for this task.
 */
export class Migration20260929051945 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`create table "synastry_entitlement_balances" ("lineage_id" uuid not null, "paid_turns_granted" int not null default 0, "paid_turns_consumed" int not null default 0, "initial_grant_at" timestamptz null, "last_topup_at" timestamptz null, "created_at" timestamptz not null, "updated_at" timestamptz not null, primary key ("lineage_id"));`);

    this.addSql(`alter table "synastry_entitlement_balances" add constraint "synastry_entitlement_balances_lineage_id_foreign" foreign key ("lineage_id") references "subscription_lineages" ("id") on update no action on delete restrict;`);
    this.addSql(`alter table "synastry_entitlement_balances" add constraint "synastry_entitlement_balances_consumed_check" check ("paid_turns_consumed" >= 0 and "paid_turns_granted" >= 0 and "paid_turns_consumed" <= "paid_turns_granted");`);

    this.addSql(`alter table "synastry_turns" add "paid_turn" boolean not null default false;`);

    this.addSql(`alter table "synastry_wallets" drop column "last_topup_at";`);
    this.addSql(`alter table "synastry_wallets" rename column "turns_remaining" to "free_turns_remaining";`);

    // Backfill (best-effort — see class docblock): existing wallets stored one
    // combined remaining count for both free + paid, so the true historical
    // paid_turns_granted/paid_turns_consumed split is NOT reconstructible.
    // For every lineage that IS currently owned, split its owner's current
    // combined balance at the free cap (1): up to 1 stays the free turn, the
    // rest becomes the paid grant with zero recorded consumption (there is
    // nothing to recover that from). This conserves the owner's total
    // remaining turn count exactly; it does not — and cannot — recover how
    // many paid turns were already spent before this migration.
    this.addSql(`
      insert into "synastry_entitlement_balances"
        ("lineage_id", "paid_turns_granted", "paid_turns_consumed", "initial_grant_at", "created_at", "updated_at")
      select sl."id", greatest(sw."free_turns_remaining" - 1, 0), 0, now(), now(), now()
      from "subscription_lineages" sl
      join "synastry_wallets" sw on sw."user_id" = sl."current_owner_user_id"
      where sl."current_owner_user_id" is not null
      on conflict ("lineage_id") do nothing;
    `);
    this.addSql(`
      update "synastry_wallets" sw
      set "free_turns_remaining" = least(sw."free_turns_remaining", 1)
      from "subscription_lineages" sl
      where sl."current_owner_user_id" = sw."user_id";
    `);
  }

  override down(): void | Promise<void> {
    // Restore each wallet's pre-split combined balance before the balance
    // table (and its seeded values) is dropped, so a rollback does not strand
    // the paid remainder that up() moved off the wallet.
    // Restore the paid REMAINDER (granted - consumed), not the gross grant:
    // the legacy `turns_remaining` column means "turns still available", so
    // adding back `paid_turns_granted` would re-credit every paid turn spent
    // since up() ran and hand the user free turns on a rollback.
    this.addSql(`
      update "synastry_wallets" sw
      set "free_turns_remaining" = sw."free_turns_remaining" + coalesce(
        greatest(seb."paid_turns_granted" - seb."paid_turns_consumed", 0), 0)
      from "subscription_lineages" sl
      left join "synastry_entitlement_balances" seb on seb."lineage_id" = sl."id"
      where sl."current_owner_user_id" = sw."user_id";
    `);
    this.addSql(`drop table if exists "synastry_entitlement_balances" cascade;`);

    this.addSql(`alter table "synastry_turns" drop column "paid_turn";`);

    this.addSql(`alter table "synastry_wallets" add "last_topup_at" timestamptz(6) null;`);
    this.addSql(`alter table "synastry_wallets" rename column "free_turns_remaining" to "turns_remaining";`);
  }

}
