import { Migration } from '@mikro-orm/migrations';

export class Migration20260924090217 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`create table "journal_leases" ("family_id" uuid not null, "user_id" uuid not null, "lease_id" uuid not null, "expires_at" timestamptz not null, primary key ("family_id"));`);
    this.addSql(`create index "journal_leases_user_id_index" on "journal_leases" ("user_id");`);

    this.addSql(`alter table "auth_sessions" add "installation_id" text null;`);
    this.addSql(`create index "auth_sessions_installation_id_index" on "auth_sessions" ("installation_id");`);
  }

  override down(): void | Promise<void> {
    this.addSql(`drop table if exists "journal_leases" cascade;`);

    this.addSql(`drop index "auth_sessions_installation_id_index";`);
    this.addSql(`alter table "auth_sessions" drop column "installation_id";`);
  }

}
