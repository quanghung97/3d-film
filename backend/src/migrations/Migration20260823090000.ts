import { Migration } from '@mikro-orm/migrations';

/**
 * Adds the user-selectable LLM `language` to the two LLM-interactive flows:
 *   - `ask_turns.language` (nullable) — persisted per turn so the `ask-reply`
 *     worker can forward it to the engine (falls back to `user.language`).
 *   - `interpretations.language` (nullable) — and rebuilds the
 *     `interpretations_unique_cache_key` unique to include `language` (9 cols),
 *     so a cached deep-dive is keyed by language too (different language →
 *     different output → must not serve a cached row from another language).
 *
 * Runs AFTER Migration20260823034510 (persona_id), which has already appended
 * `persona_id` to the same unique — hence the 8→9 column rebuild here.
 */
export class Migration20260823090000 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`alter table "ask_turns" add "language" varchar(255) null;`);

    this.addSql(`alter table "interpretations" drop constraint "interpretations_unique_cache_key";`);
    this.addSql(`alter table "interpretations" add "language" varchar(255) null;`);
    this.addSql(`alter table "interpretations" add constraint "interpretations_unique_cache_key" unique ("user_id", "domain", "time_scope", "scope_date", "mode", "interpretation_style", "interpretation_length", "persona_id", "language");`);
  }

  override down(): void | Promise<void> {
    this.addSql(`alter table "ask_turns" drop column "language";`);

    this.addSql(`alter table "interpretations" drop constraint "interpretations_unique_cache_key";`);
    this.addSql(`alter table "interpretations" drop column "language";`);
    this.addSql(`alter table "interpretations" add constraint "interpretations_unique_cache_key" unique ("user_id", "domain", "time_scope", "scope_date", "mode", "interpretation_style", "interpretation_length", "persona_id");`);
  }

}
