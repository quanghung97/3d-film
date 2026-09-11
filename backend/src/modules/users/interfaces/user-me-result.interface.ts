export interface UserMeResult {
  success: true;
  message: 'User profile retrieved';
  data: {
    user_id: string;
    is_new_user: boolean;
    has_completed_onboarding: boolean;
    language: string;
    name: string | null;
    avatar_url: string | null;
    access_mode: string | null;
    gender: string | null;
    sexual_orientation: string | null;
    birth_date: string | null;
    birth_time_knowledge: 'known' | 'unknown' | null;
    birth_hour: number | null;
    birth_minute: number | null;
    interests: string[];
    reading_voice: string | null;
    reading_length: string | null;
    is_pro: boolean;
    consent_accepted: boolean;
  };
}
