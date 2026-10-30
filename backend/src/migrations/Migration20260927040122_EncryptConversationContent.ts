import { Migration } from '@mikro-orm/migrations';

export class Migration20260927040122_EncryptConversationContent extends Migration {
  override async up(): Promise<void> {
    await this.execute(
      `alter table "stream_events" add column if not exists "content" text null`,
    );
    await this.execute(
      `alter table "messages" alter column "content" drop default`,
    );
  }

  override async down(): Promise<void> {
    await this.execute(
      `alter table "messages" alter column "content" set default ''`,
    );
    await this.execute(
      `alter table "stream_events" drop column if exists "content"`,
    );
  }
}
