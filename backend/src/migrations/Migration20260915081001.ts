import { Migration } from '@mikro-orm/migrations';

export class Migration20260915081001 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`alter table "ask_messages" add "last_dispatch_error" text null;`);
    this.addSql(`alter table "ask_messages" rename column "dispatch_attempt_count" to "dispatch_attempts";`);
  }

  override down(): void | Promise<void> {
    this.addSql(`alter table "ask_messages" drop column "last_dispatch_error";`);
    this.addSql(`alter table "ask_messages" rename column "dispatch_attempts" to "dispatch_attempt_count";`);
  }

}
