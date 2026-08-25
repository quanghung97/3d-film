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
export const FACEBOOK_ISSUER = 'https://www.facebook.com';
export const FACEBOOK_JWKS_URI =
  'https://www.facebook.com/.well-known/oauth/openid/jwks/';
export const FACEBOOK_GRAPH_ME =
  'https://graph.facebook.com/me?fields=id,email,name,picture.type(large)&access_token=';
export const FACEBOOK_DEBUG_TOKEN = 'https://graph.facebook.com/debug_token';
