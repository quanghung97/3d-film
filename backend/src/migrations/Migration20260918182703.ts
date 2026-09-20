import { Migration } from '@mikro-orm/migrations';

/**
 * Permanent account deletion — Task 1 (schema + registry foundation).
 *
 * Adds the seven new tables (`account_deletion_requests`, `auth_sessions`,
 * `legacy_refresh_consumptions`, `provider_revocation_jobs`, `quota_subjects`,
 * `quota_identity_aliases`, `quota_subject_merges`), the deletion-state
 * columns + indexes on `users`, and the `subject_user_id`/`subject_unresolved`
 * infrastructure-targetability columns on `outbox_messages` and
 * `worker_failed_jobs`. See
 * docs/specs/planning/account-deletion/permanent-deletion-2026-09-19-database.md.
 *
 * Safe additive (M1 of that reference) — new tables plus nullable/defaulted
 * columns, no rewrite, no backfill. The three lifecycle CHECK constraints are
 * added `NOT VALID` then `VALIDATE CONSTRAINT` in a second statement so none
 * of them takes a long ACCESS EXCLUSIVE lock (`users` is a hot table; the
 * other two are brand-new empty tables, done the same way for consistency).
 *
 * NOTE: `migration:create` also emitted unrelated pre-existing drift (an
 * index re-ordering on `conversations` and a unique-index expression
 * normalization on `messages`) that belongs to other in-flight work. That
 * drift was removed from this migration rather than shipped inside an
 * unrelated change — same precedent as Migration20260918181042.ts.
 */
export class Migration20260918182703 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`create table "account_deletion_requests" ("id" uuid not null default gen_random_uuid(), "user_id" uuid null, "idempotency_key_hash" bytea not null, "state" text not null, "requested_at" timestamptz not null, "completed_at" timestamptz null, "expires_at" timestamptz null, "attempts" int not null default 0, "last_error" text null, "residue_checked_at" timestamptz null, "response_body" jsonb null, primary key ("id"));`);
    this.addSql(`create index "account_deletion_requests_state_index" on "account_deletion_requests" ("state");`);
    this.addSql(`create index "account_deletion_requests_expires_at_index" on "account_deletion_requests" ("expires_at");`);
    this.addSql(`alter table "account_deletion_requests" add constraint "account_deletion_requests_idempotency_key_hash_unique" unique ("idempotency_key_hash");`);
    this.addSql(`create unique index "account_deletion_requests_user_id_unique" on "account_deletion_requests" ("user_id") where "user_id" is not null;`);

    this.addSql(`create table "auth_sessions" ("id" uuid not null default gen_random_uuid(), "user_id" uuid not null, "family_id" uuid not null, "refresh_token_hash" bytea not null, "expires_at" timestamptz not null, "revoked_at" timestamptz null, "revoked_reason" text null, "rotated_from" uuid null, "last_used_at" timestamptz null, primary key ("id"));`);
    this.addSql(`create index "auth_sessions_user_id_index" on "auth_sessions" ("user_id");`);
    this.addSql(`create index "auth_sessions_family_id_index" on "auth_sessions" ("family_id");`);
    this.addSql(`create index "auth_sessions_expires_at_index" on "auth_sessions" ("expires_at");`);
    this.addSql(`alter table "auth_sessions" add constraint "auth_sessions_refresh_token_hash_unique" unique ("refresh_token_hash");`);

    this.addSql(`create table "legacy_refresh_consumptions" ("id" uuid not null default gen_random_uuid(), "legacy_token_hash" bytea not null, "session_id" uuid not null, "consumed_at" timestamptz not null, "expires_at" timestamptz not null, primary key ("id"));`);
    this.addSql(`create index "legacy_refresh_consumptions_expires_at_index" on "legacy_refresh_consumptions" ("expires_at");`);
    this.addSql(`create index "legacy_refresh_consumptions_session_id_index" on "legacy_refresh_consumptions" ("session_id");`);
    this.addSql(`alter table "legacy_refresh_consumptions" add constraint "legacy_refresh_consumptions_legacy_token_hash_unique" unique ("legacy_token_hash");`);

    this.addSql(`create table "provider_revocation_jobs" ("id" uuid not null default gen_random_uuid(), "deletion_request_id" uuid not null, "provider" text not null, "provider_refresh_token" text not null, "state" text not null, "attempts" int not null default 0, "next_attempt_at" timestamptz not null, "expires_at" timestamptz not null, "last_error" text null, primary key ("id"));`);
    this.addSql(`create index "provider_revocation_jobs_deletion_request_id_index" on "provider_revocation_jobs" ("deletion_request_id");`);
    this.addSql(`create index "provider_revocation_jobs_next_attempt_at_index" on "provider_revocation_jobs" ("next_attempt_at") where "state" = 'pending';`);
    this.addSql(`create index "provider_revocation_jobs_expires_at_index" on "provider_revocation_jobs" ("expires_at");`);

    this.addSql(`create table "quota_subjects" ("id" uuid not null default gen_random_uuid(), "purge_after" timestamptz null, "created_at" timestamptz not null default now(), "updated_at" timestamptz not null default now(), primary key ("id"));`);
    this.addSql(`create index "quota_subjects_purge_after_index" on "quota_subjects" ("purge_after") where "purge_after" is not null;`);

    this.addSql(`create table "quota_identity_aliases" ("id" uuid not null default gen_random_uuid(), "alias_hash" bytea not null, "quota_subject_id" uuid not null, "created_at" timestamptz not null default now(), "reassigned_at" timestamptz null, primary key ("id"));`);
    this.addSql(`create index "quota_identity_aliases_quota_subject_id_index" on "quota_identity_aliases" ("quota_subject_id");`);
    this.addSql(`alter table "quota_identity_aliases" add constraint "quota_identity_aliases_alias_hash_unique" unique ("alias_hash");`);

    this.addSql(`create table "quota_subject_merges" ("id" uuid not null default gen_random_uuid(), "losing_subject_id" uuid not null, "surviving_subject_id" uuid not null, "merged_at" timestamptz not null, "expires_at" timestamptz not null, primary key ("id"));`);
    this.addSql(`create index "quota_subject_merges_expires_at_index" on "quota_subject_merges" ("expires_at");`);
    this.addSql(`create index "quota_subject_merges_surviving_subject_id_index" on "quota_subject_merges" ("surviving_subject_id");`);
    this.addSql(`alter table "quota_subject_merges" add constraint "quota_subject_merges_losing_subject_id_unique" unique ("losing_subject_id");`);

    // NOT VALID then VALIDATE in a second statement, matching the house pattern
    // for every lifecycle CHECK in this migration (see the users_deletion_state_check
    // comment below) — harmless on these brand-new empty tables, but consistent.
    this.addSql(`alter table "account_deletion_requests" add constraint "account_deletion_requests_state_check" check ("state" in ('pending', 'purging', 'residue_failed', 'purged', 'failed')) not valid;`);
    this.addSql(`alter table "account_deletion_requests" validate constraint "account_deletion_requests_state_check";`);

    this.addSql(`alter table "provider_revocation_jobs" add constraint "provider_revocation_jobs_state_check" check ("state" in ('pending', 'succeeded', 'abandoned')) not valid;`);
    this.addSql(`alter table "provider_revocation_jobs" validate constraint "provider_revocation_jobs_state_check";`);

    this.addSql(`alter table "quota_identity_aliases" add constraint "quota_identity_aliases_quota_subject_id_foreign" foreign key ("quota_subject_id") references "quota_subjects" ("id") on delete cascade;`);

    this.addSql(`alter table "outbox_messages" add "subject_user_id" uuid null, add "subject_unresolved" boolean not null default false;`);
    this.addSql(`create index "outbox_messages_subject_user_id_index" on "outbox_messages" ("subject_user_id") where "subject_user_id" is not null;`);

    this.addSql(`alter table "users" add "deletion_state" text not null default 'active', add "deletion_requested_at" timestamptz null, add "quota_subject_id" uuid null;`);
    this.addSql(`create index "users_quota_subject_id_index" on "users" ("quota_subject_id");`);
    this.addSql(`create index "users_deletion_state_index" on "users" ("deletion_state") where "deletion_state" <> 'active';`);
    this.addSql(`create unique index "users_active_quota_subject_unique" on "users" ("quota_subject_id") where "quota_subject_id" is not null and "deletion_state" = 'active';`);
    // NOT VALID then VALIDATE in a second statement — avoids a long ACCESS
    // EXCLUSIVE lock on the hot `users` table (database reference, "Lifecycle
    // CHECK constraints").
    this.addSql(`alter table "users" add constraint "users_deletion_state_check" check ("deletion_state" in ('active', 'deletion_pending', 'purging')) not valid;`);
    this.addSql(`alter table "users" validate constraint "users_deletion_state_check";`);

    this.addSql(`alter table "worker_failed_jobs" add "subject_user_id" uuid null, add "subject_unresolved" boolean not null default false;`);
    this.addSql(`create index "worker_failed_jobs_subject_user_id_index" on "worker_failed_jobs" ("subject_user_id") where "subject_user_id" is not null;`);
  }

  override down(): void | Promise<void> {
    this.addSql(`alter table "quota_identity_aliases" drop constraint "quota_identity_aliases_quota_subject_id_foreign";`);

    this.addSql(`drop table if exists "account_deletion_requests" cascade;`);
    this.addSql(`drop table if exists "auth_sessions" cascade;`);
    this.addSql(`drop table if exists "legacy_refresh_consumptions" cascade;`);
    this.addSql(`drop table if exists "provider_revocation_jobs" cascade;`);
    this.addSql(`drop table if exists "quota_subjects" cascade;`);
    this.addSql(`drop table if exists "quota_identity_aliases" cascade;`);
    this.addSql(`drop table if exists "quota_subject_merges" cascade;`);

    this.addSql(`drop index "outbox_messages_subject_user_id_index";`);
    this.addSql(`alter table "outbox_messages" drop column "subject_user_id", drop column "subject_unresolved";`);

    this.addSql(`drop index "users_quota_subject_id_index";`);
    this.addSql(`drop index "users_deletion_state_index";`);
    this.addSql(`drop index "users_active_quota_subject_unique";`);
    this.addSql(`alter table "users" drop constraint "users_deletion_state_check";`);
    this.addSql(`alter table "users" drop column "deletion_state", drop column "deletion_requested_at", drop column "quota_subject_id";`);

    this.addSql(`drop index "worker_failed_jobs_subject_user_id_index";`);
    this.addSql(`alter table "worker_failed_jobs" drop column "subject_user_id", drop column "subject_unresolved";`);
  }

}
