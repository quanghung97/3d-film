import type { UserNameSource } from '../enums';
import type { ConversationMode } from '@/modules/conversation/enums';

export type NextRequiredCheckpoint =
  | 'profile'
  | 'birthDate'
  | 'birthPlace'
  | 'birthTimeKnowledge'
  | 'birthTime'
  | 'preferences'
  | 'readingLength'
  | 'consent'
  | null;

export interface CanonicalUserSnapshot {
  user_id: string;
  is_new_user: boolean;
  has_completed_onboarding: boolean;
  language: string;
  /** Most recently synced device timezone, independent of birth_timezone. */
  timezone: string;
  email: string | null;
  name: string | null;
  name_source: UserNameSource | null;
  avatar_url: string | null;
  mode: ConversationMode;
  access_mode: string | null;
  gender: string | null;
  birth_date: string | null;
  birth_city: string | null;
  birth_timezone: string | null;
  birth_latitude: number | null;
  birth_longitude: number | null;
  birth_time_knowledge: 'known' | 'unknown' | null;
  birth_hour: number | null;
  birth_minute: number | null;
  interests: string[];
  reading_voice: string | null;
  reading_length: string | null;
  consent_accepted: boolean;
  profile_submitted_at: string | null;
  last_submitted_checkpoint: string | null;
  next_required_checkpoint: NextRequiredCheckpoint;
  is_pro: boolean;
  /** Whether the account has a journal PIN configured, without exposing its hash. */
  has_journal_pin: boolean;
  /**
   * REQ-JOUR-003 — whether The Priest may read journal entries for context.
   * Additive: older clients ignore it. Without it the Profile toggle has no
   * way to learn its own state after a reinstall, and would render `false`
   * for a user who had opted in.
   */
  journal_ai_optin: boolean;
  /**
   * Whether Life Map and Film can use a verified natal chart: life_map access
   * plus a verified birth time and Core customer/chart ids. Additive: older
   * clients ignore it; newer clients reopen birth-time onboarding when false.
   */
  has_verified_chart: boolean;
}
