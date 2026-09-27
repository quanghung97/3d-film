import type { SocialProvider } from '../enums';

export interface LinkProviderResult {
  provider: SocialProvider;
  provider_user_id: string;
  already_linked: boolean;
}
