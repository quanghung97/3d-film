import { Migration } from '@mikro-orm/migrations';

/**
 * Provider credential capture — the prerequisite for revoking a provider grant
 * when an account is deleted (App Store Review Guideline 5.1.1(v) requires this
 * for Sign in with Apple).
 *
 * `provider_refresh_token` is obtained by exchanging the sign-in authorization
 * code; an `id_token` cannot be exchanged for one. Stored encrypted at rest via
 * EncryptedType (hence `text`, like journal_entries.body). Both columns are
 * nullable: every identity that signed in before capture shipped has no
 * credential, and never will unless its owner signs in again.
 *
 * Safe additive — two nullable columns, no rewrite, no backfill.
 *
 * NOTE: `migration:create` also emitted unrelated pre-existing drift (index and
 * CHECK-constraint churn on conversations/messages/subscriptions/
 * subscription_transaction_events) that belongs to other features and whose
 * generated `down()` was malformed (`check (CHECK (...) NOT VALID)`). That drift
 * was removed from this migration rather than shipped inside an unrelated
 * change.
 */
export class Migration20260918181042 extends Migration {
  override up(): void | Promise<void> {
    this.addSql(
      `alter table "user_oauth_identities" add "provider_refresh_token" text null, add "provider_refresh_token_captured_at" timestamptz null;`,
    );
  }

  override down(): void | Promise<void> {
    this.addSql(
      `alter table "user_oauth_identities" drop column "provider_refresh_token", drop column "provider_refresh_token_captured_at";`,
    );
  }
}
