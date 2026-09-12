import type { EntitlementSnapshot } from './entitlement-snapshot.interface';
import type { CanonicalUserSnapshot } from '@/modules/users/interfaces';

export interface SocialAuthResult {
  access_token: string;
  refresh_token: string;
  token_type: 'Bearer';
  expires_in: number;
  user: CanonicalUserSnapshot;
  // REQ-AUTH-02: the user's tier + interpretation preferences alongside the
  // auth envelope, so the client doesn't need a second round trip.
  entitlement: EntitlementSnapshot;
}
