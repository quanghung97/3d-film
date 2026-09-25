import { Migration } from '@mikro-orm/migrations';

export class Migration20260924165104 extends Migration {
  override up(): void | Promise<void> {
    this.addSql(
      `create table "synastry_stream_events" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "turn_id" uuid not null, "sequence" int not null, "kind" varchar(255) not null, "content" text null, "payload" jsonb null, primary key ("id"));`,
    );
    this.addSql(
      `create index "synastry_stream_events_turn_id_sequence_index" on "synastry_stream_events" ("turn_id", "sequence");`,
    );
    this.addSql(
      `alter table "synastry_stream_events" add constraint "synastry_stream_events_turn_id_sequence_unique" unique ("turn_id", "sequence");`,
    );
  }

  override down(): void | Promise<void> {
    this.addSql(`drop table if exists "synastry_stream_events" cascade;`);
  }
}
