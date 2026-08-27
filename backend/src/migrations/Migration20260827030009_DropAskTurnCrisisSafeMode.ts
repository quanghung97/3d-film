import { Migration } from '@mikro-orm/migrations';

export class Migration20260827030009_DropAskTurnCrisisSafeMode extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`alter table "ask_turns" drop column "crisis_safe_mode";`);
  }

  override down(): void | Promise<void> {
    this.addSql(`alter table "ask_turns" add "crisis_safe_mode" boolean not null default false;`);
  }

}
