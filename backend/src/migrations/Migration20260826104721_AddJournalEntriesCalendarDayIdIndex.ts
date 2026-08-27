import { Migration } from '@mikro-orm/migrations';

export class Migration20260826104721_AddJournalEntriesCalendarDayIdIndex extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`create index "journal_entries_calendar_day_id_index" on "journal_entries" ("calendar_day_id");`);
  }

  override down(): void | Promise<void> {
    this.addSql(`drop index "journal_entries_calendar_day_id_index";`);
  }

}
