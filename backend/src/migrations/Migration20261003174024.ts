import { Migration } from '@mikro-orm/migrations';

/**
 * Ask the Priest about a transit — see
 * docs/specs/planning/transit-ask-priest/transit-ask-priest-2026-10-04-plan.md.
 * Safe additive, no backfill: existing rows stay NULL (not from a transit).
 *
 * - `conversations.transit_context` — the Home transit snapshot the
 *   conversation was asked from, stored as given (editorial, not encrypted).
 * - `messages.quote` — the passage the first user message quotes; ciphertext
 *   via `EncryptedType`, like `content`.
 *
 * NOTE: `db:migration:create` also emitted the known pre-existing drift
 * statements (`conversations` index ordering, `messages` content default +
 * partial unique index reformatting, `subscription_transaction_events` and
 * `subscriptions` check-constraint reformatting) — see Migration20260929061201.
 * Deliberately dropped from this migration and from the snapshot update;
 * out of scope for this task.
 */
export class Migration20261003174024 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`alter table "conversations" add "transit_context" jsonb null;`);

    this.addSql(`alter table "messages" add "quote" text null;`);
  }

  override down(): void | Promise<void> {
    this.addSql(`alter table "conversations" drop column "transit_context";`);

    this.addSql(`alter table "messages" drop column "quote";`);
  }

}
