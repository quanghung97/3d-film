import type { EntitlementTier } from '@common/security/entitlement-reader';

/**
 * REQ-AUTH-02 — the entitlement snapshot returned alongside the auth envelope
 * so the client has the user's tier + interpretation preferences without a
 * second round trip. `plan` is resolved via the `EntitlementReader` port (the
 * same tier used by every other quota/tier check — HIGH-28's canonical
 * resolver). Quota figures are intentionally NOT included here — those are
 * scoped to the still-unimplemented UC-SUBS-J-02 unified entitlement endpoint.
 */
export interface EntitlementSnapshot {
  plan: EntitlementTier;
  preferred_interpretation_style: string;
  preferred_interpretation_length: string;
  aha_consumed: boolean;
}
