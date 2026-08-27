import type { EntitlementSnapshot } from './entitlement-snapshot.interface';

export interface SocialAuthResult {
  access_token: string;
  refresh_token: string;
  token_type: 'Bearer';
  expires_in: number;
  user: {
    user_id: string;
    is_new_user: boolean;
    has_completed_onboarding: boolean;
    language: string;
    name: string | null;
    avatar_url: string | null;
    // MED-2: unset until OnboardingService.complete() — null for a
    // not-yet-onboarded user, never a guessed default.
    access_mode: string | null;
  };
  // REQ-AUTH-02: the user's tier + interpretation preferences alongside the
  // auth envelope, so the client doesn't need a second round trip.
  entitlement: EntitlementSnapshot;
}
