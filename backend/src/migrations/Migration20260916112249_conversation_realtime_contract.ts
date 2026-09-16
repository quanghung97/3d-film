import { Migration } from '@mikro-orm/migrations';

export class Migration20260916112249_conversation_realtime_contract extends Migration {
  override up(): void | Promise<void> {
    this.addSql(
      `alter table "conversations" alter column "current_latitude" drop not null;`,
    );
    this.addSql(
      `alter table "conversations" alter column "current_longitude" drop not null;`,
    );
  }

  override down(): void | Promise<void> {
    this.addSql(
      `alter table "conversations" alter column "current_latitude" set not null;`,
    );
    this.addSql(
      `alter table "conversations" alter column "current_longitude" set not null;`,
    );
  }
}
