import { Migration } from '@mikro-orm/migrations';

export class Migration20261214090000_AppleAdsAttribution extends Migration {
  override up(): void {
    this.addSql(`create table "apple_ads_attributions" (
      "id" uuid not null default gen_random_uuid(),
      "created_at" timestamptz not null,
      "updated_at" timestamptz not null,
      "deleted_at" timestamptz null,
      "created_by" varchar(255) null,
      "updated_by" varchar(255) null,
      "installation_id" uuid not null,
      "user_id" uuid not null,
      "attributed" boolean not null,
      "campaign_id" text null,
      "ad_group_id" text null,
      "keyword_id" text null,
      primary key ("id"),
      constraint "apple_ads_attributions_installation_id_unique" unique ("installation_id"),
      constraint "apple_ads_attributions_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade
    );`);
    this.addSql(
      'create index "apple_ads_attributions_user_id_index" on "apple_ads_attributions" ("user_id");',
    );
  }

  override down(): void {
    this.addSql('drop table "apple_ads_attributions";');
  }
}
