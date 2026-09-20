import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';
import { EncryptedType } from '@common/database/encrypted.type';

/**
 * USER_OAUTH_IDENTITY — one row per (provider, provider subject) bound to a USER.
 *
 * Splitting social identity off the USER row lets a single USER sign in through
 * many providers (Google / Apple / Facebook) and lets `social()` merge accounts
 * that share an email. `userId` is a plain FK to `users` — matching the house
 * convention used by user_profiles / notification_setting (no DB-level FK). The
 * unique constraint on (provider, provider_user_id) guarantees at most one USER
 * owns a given provider identity.
 *
 * The per-provider snapshot (email, name, avatar, locale, email_verified,
 * last_used_at) is captured at link time because some providers (Apple) only
 * hand over name/email on the FIRST authorization and never again — so the
 * identity row is the only durable place to keep it. `metadata` holds
 * provider-specific extras (Apple private-relay flag, Google Workspace domain).
 */
export class UserOAuthIdentity extends BaseEntity {
  userId!: string;
  provider!: string;
  providerUserId!: string;

  email?: string | null;
  emailVerified?: boolean | null;
  displayName?: string | null;
  firstName?: string | null;
  lastName?: string | null;
  avatarUrl?: string | null;
  locale?: string | null;
  lastUsedAt?: Date | null;
  metadata?: Record<string, unknown> | null;

  /**
   * Provider REFRESH TOKEN, captured by exchanging the sign-in authorization
   * code. This is the credential Apple's `/auth/revoke` requires (App Store
   * Review Guideline 5.1.1(v)) and Google's revoke endpoint accepts, so without
   * it an identity can never be revoked on account deletion.
   *
   * Encrypted at rest — it is a live credential, not a snapshot field. Null for
   * every identity that signed in before capture shipped, and for any sign-in
   * where the client sent no authorization code or the exchange failed.
   */
  providerRefreshToken?: string | null;

  /**
   * When the credential above was captured. Lets the revocability gap be
   * counted without decrypting anything.
   */
  providerRefreshTokenCapturedAt?: Date | null;
}

export const userOAuthIdentitySchema = new EntitySchema<
  UserOAuthIdentity,
  BaseEntity
>({
  class: UserOAuthIdentity,
  extends: baseEntitySchema,
  tableName: 'user_oauth_identities',
  indexes: [{ properties: ['userId'] }],
  uniques: [{ properties: ['provider', 'providerUserId'] }],
  properties: {
    userId: { type: 'uuid', fieldName: 'user_id', nullable: false },
    provider: { type: 'string', fieldName: 'provider' },
    providerUserId: { type: 'string', fieldName: 'provider_user_id' },
    email: { type: 'string', fieldName: 'email', nullable: true },
    emailVerified: {
      type: 'boolean',
      fieldName: 'email_verified',
      nullable: true,
    },
    displayName: { type: 'string', fieldName: 'display_name', nullable: true },
    firstName: { type: 'string', fieldName: 'first_name', nullable: true },
    lastName: { type: 'string', fieldName: 'last_name', nullable: true },
    avatarUrl: { type: 'string', fieldName: 'avatar_url', nullable: true },
    locale: { type: 'string', fieldName: 'locale', nullable: true },
    lastUsedAt: {
      type: 'Date',
      fieldName: 'last_used_at',
      nullable: true,
    },
    metadata: { type: 'jsonb', fieldName: 'metadata', nullable: true },
    // A live provider credential, not a snapshot field — encrypted at rest via
    // EncryptedType (same treatment as journal_entries.body).
    providerRefreshToken: {
      type: EncryptedType,
      columnType: 'text',
      fieldName: 'provider_refresh_token',
      nullable: true,
    },
    providerRefreshTokenCapturedAt: {
      type: 'Date',
      fieldName: 'provider_refresh_token_captured_at',
      nullable: true,
    },
  },
});
