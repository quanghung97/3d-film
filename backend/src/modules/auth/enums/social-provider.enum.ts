/**
 * Social identity providers accepted by sign-in, provider linking and journal
 * PIN re-authentication.
 *
 * The string values are the public wire contract sent by mobile
 * (`provider: "apple" | "google" | "facebook"`) and stored in
 * `user_oauth_identities.provider`; they must not change. Modelled as an enum
 * so `@IsEnum` validation, exhaustive switches and the published Swagger enum
 * all derive from this single declaration.
 */
export enum SocialProvider {
  APPLE = 'apple',
  GOOGLE = 'google',
  FACEBOOK = 'facebook',
}
