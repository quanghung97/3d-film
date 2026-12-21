import { Migration } from '@mikro-orm/migrations';

/**
 * Birth time is mandatory and the `journal` access mode is retired. Users who
 * completed onboarding without a verified chart (unknown birth time, or no
 * time-verified chart on `birth_data`) are sent back through onboarding; the
 * app reopens exactly the step each one is still missing.
 *
 * Data-only migration, forward and idempotent (a second run finds no target).
 */
export class Migration20261221015636 extends Migration {
  override up(): void | Promise<void> {
    // Backfill BEFORE flipping the flag: the target predicate still matches
    // while `onboarding_completed = true`, so reopened users are not forced
    // back through the profile / reading-length steps they already completed.
    this.addSql(`
      update "user_onboardings" o
      set "profile_submitted_at" = coalesce(o."profile_submitted_at", o."completed_at", o."created_at"),
          "reading_length_submitted_at" = case
            when u."preferred_interpretation_length" is not null
              then coalesce(o."reading_length_submitted_at", o."completed_at", o."created_at")
            else o."reading_length_submitted_at"
          end
      from "users" u
      where o."user_id" = u."id"
        and u."onboarding_completed" = true
        and (
          u."access_mode" is distinct from 'life_map'
          or not exists (
            select 1 from "birth_data" b
            where b."owner_user_id" = u."id"
              and b."time_verified" = true
              and b."birth_time" is not null
              and b."chart_id" is not null
          )
        );
    `);

    this.addSql(`
      update "users" u
      set "onboarding_completed" = false,
          "updated_at" = now()
      where u."onboarding_completed" = true
        and (
          u."access_mode" is distinct from 'life_map'
          or not exists (
            select 1 from "birth_data" b
            where b."owner_user_id" = u."id"
              and b."time_verified" = true
              and b."birth_time" is not null
              and b."chart_id" is not null
          )
        );
    `);
  }

  override down(): void | Promise<void> {
    // The backfilled `profile_submitted_at` / `reading_length_submitted_at`
    // values are intentionally left in place: they only record steps the user
    // really completed and are harmless for users restored to completed.
    this.addSql(`
      update "users" u
      set "onboarding_completed" = true,
          "updated_at" = now()
      from "user_onboardings" o
      where o."user_id" = u."id"
        and o."completed_at" is not null
        and u."onboarding_completed" = false;
    `);
  }
}
