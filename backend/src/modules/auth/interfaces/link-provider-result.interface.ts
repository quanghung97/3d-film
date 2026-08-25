import type { SocialProvider } from './social-provider.type';

export interface LinkProviderResult {
  provider: SocialProvider;
  provider_user_id: string;
  already_linked: boolean;
}
