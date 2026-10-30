import { Migration } from '@mikro-orm/migrations';

export class Migration20261018090300 extends Migration {
  override isTransactional(): boolean {
    return false;
  }

  override up(): void {
    this.addSql(`alter table "outbox_messages" add column if not exists "relay_owner_id" uuid null, add column if not exists "relay_lease_expires_at" timestamptz null;`);
    this.addSql(`create index concurrently if not exists "outbox_messages_status_relay_lease_expires_at_index" on "outbox_messages" ("status", "relay_lease_expires_at");`);
  }

  override down(): void {
    this.addSql(`drop index concurrently if exists "outbox_messages_status_relay_lease_expires_at_index";`);
    this.addSql(`alter table "outbox_messages" drop column if exists "relay_owner_id", drop column if exists "relay_lease_expires_at";`);
  }
}
