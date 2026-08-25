/**
 * Verified claims extracted from a provider `id_token` (or Facebook access
 * token). `providerUserId` is the stable source-of-truth subject; the remaining
 * fields are an optional per-provider snapshot persisted on the
 * `user_oauth_identities` row. Apple only emits `name`/`email` on the FIRST
 * authorization, so they may be absent on later sign-ins.
 */
export interface SocialIdentity {
  providerUserId: string;
  email?: string;
  emailVerified?: boolean;
  displayName?: string;
  firstName?: string;
  lastName?: string;
  avatarUrl?: string;
  locale?: string;
  /** Provider-specific extras (Apple private-relay flag, Google Workspace domain). */
  metadata?: Record<string, unknown>;
}
