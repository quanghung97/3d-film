/**
 * Window after a soft-delete during which a returning user is undeleted
 * (USER_DELETION_CANCELLED) instead of being treated as a fresh account.
 */
export const SOFT_DELETE_WINDOW_MS = 30 * 24 * 60 * 60 * 1000; // 30 days

/**
 * Fixed provider endpoints used to verify mobile social `id_token`s server-side.
 * These are public, environment-independent infrastructure URLs — provider
 * credentials (client/app ids) live in config (APP_CONFIG.oauth), not here.
 */
export const APPLE_ISSUER = 'https://appleid.apple.com';
export const APPLE_JWKS_URI = 'https://appleid.apple.com/auth/keys';

/**
 * OAuth2 token endpoints used to exchange an authorization code for a provider
 * REFRESH TOKEN. Capture is a prerequisite for provider revocation on account
 * deletion — Apple's `/auth/revoke` (App Store Review Guideline 5.1.1(v))
 * requires a refresh/access token, and an `id_token` cannot be exchanged for
 * one.
 */
export const APPLE_TOKEN_URL = 'https://appleid.apple.com/auth/token';

/**
 * Apple's token-revocation endpoint. App Store Review Guideline 5.1.1(v)
 * requires calling this when an account offering Sign in with Apple is deleted.
 * Takes the captured refresh token plus the same ES256 client_secret the token
 * endpoint uses.
 */
export const APPLE_REVOKE_URL = 'https://appleid.apple.com/auth/revoke';

/**
 * Lifetime of the ES256 `client_secret` JWT minted per Apple token exchange.
 * Apple caps it at 6 months; it is minted fresh per call, so keep it short.
 */
export const APPLE_CLIENT_SECRET_TTL_SECONDS = 300;
export const FACEBOOK_ISSUER = 'https://www.facebook.com';
export const FACEBOOK_JWKS_URI =
  'https://www.facebook.com/.well-known/oauth/openid/jwks/';
export const FACEBOOK_GRAPH_ME =
  'https://graph.facebook.com/me?fields=id,email,name,picture.type(large)&access_token=';
export const FACEBOOK_DEBUG_TOKEN = 'https://graph.facebook.com/debug_token';
