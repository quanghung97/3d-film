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
  };
}
