import { Migration } from '@mikro-orm/migrations';

export class Migration20260915083647 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`create unique index "ask_messages_conversation_id_active_assistant_unique" on "ask_messages" ("conversation_id") where "role" = 'assistant' and "status" in ('queued', 'generating');`);
  }

  override down(): void | Promise<void> {
    this.addSql(`drop index "ask_messages_conversation_id_active_assistant_unique";`);
  }

}
