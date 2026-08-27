import { Migration } from '@mikro-orm/migrations';

export class Migration20260827045817_AddLifeEventsUserIdEventDateIndex extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`create index "life_events_user_id_event_date_index" on "life_events" ("user_id", "event_date");`);
  }

  override down(): void | Promise<void> {
    this.addSql(`drop index "life_events_user_id_event_date_index";`);
  }

}
