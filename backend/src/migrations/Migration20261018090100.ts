import { Migration } from '@mikro-orm/migrations';

export class Migration20261018090100 extends Migration {
  override isTransactional(): boolean {
    return false; // Build the request lookup index without blocking writers.
  }

  override up(): void {
    this.addSql(`alter table "synastry_turns" add column if not exists "generation_owner_id" uuid null, add column if not exists "generation_lease_expires_at" timestamptz null;`);
    this.addSql(`create index concurrently if not exists "synastry_turns_request_shape_index" on "synastry_turns" ("user_id", "profile_id", "relationship_intent", "astrology_mode", "dasha_window_preset", "status");`);
  }

  override down(): void {
    this.addSql(`drop index concurrently if exists "synastry_turns_request_shape_index";`);
    this.addSql(`alter table "synastry_turns" drop column if exists "generation_owner_id", drop column if exists "generation_lease_expires_at";`);
  }
}
