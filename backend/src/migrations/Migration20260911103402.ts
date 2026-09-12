import { Migration } from '@mikro-orm/migrations';

export class Migration20260911103402 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`alter table "birth_data" alter column "birth_city" drop not null;`);
    this.addSql(`alter table "birth_data" alter column "birth_date" drop not null;`);
    this.addSql(`alter table "birth_data" alter column "timezone" drop not null;`);

    this.addSql(`alter table "users" add "name_source" text null;`);

    this.addSql(`alter table "user_onboardings" add "profile_submitted_at" timestamptz null, add "last_submitted_checkpoint" text null, add "reading_length_submitted_at" timestamptz null;`);
    this.addSql(`alter table "user_onboardings" alter column "birth_time_known" drop not null;`);
    this.addSql(`alter table "user_onboardings" alter column "completed_at" drop not null;`);
    this.addSql(`alter table "user_onboardings" alter column "entry_mode" drop not null;`);
    this.addSql(`alter table "user_onboardings" alter column "finance_disclaimer_shown" drop not null;`);
    this.addSql(`alter table "user_onboardings" alter column "selected_interest" drop not null;`);
    this.addSql(`alter table "user_onboardings" alter column "tos_accepted" drop not null;`);
  }

  override down(): void | Promise<void> {
    this.addSql(`alter table "birth_data" alter column "birth_date" set not null;`);
    this.addSql(`alter table "birth_data" alter column "birth_city" set not null;`);
    this.addSql(`alter table "birth_data" alter column "timezone" set not null;`);

    this.addSql(`alter table "user_onboardings" drop column "profile_submitted_at", drop column "last_submitted_checkpoint", drop column "reading_length_submitted_at";`);
    this.addSql(`alter table "user_onboardings" alter column "entry_mode" set not null;`);
    this.addSql(`alter table "user_onboardings" alter column "selected_interest" set not null;`);
    this.addSql(`alter table "user_onboardings" alter column "birth_time_known" set not null;`);
    this.addSql(`alter table "user_onboardings" alter column "tos_accepted" set not null;`);
    this.addSql(`alter table "user_onboardings" alter column "finance_disclaimer_shown" set not null;`);
    this.addSql(`alter table "user_onboardings" alter column "completed_at" set not null;`);

    this.addSql(`alter table "users" drop column "name_source";`);
  }

}
