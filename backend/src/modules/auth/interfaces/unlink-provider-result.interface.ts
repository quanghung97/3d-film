import type { SocialProvider } from './social-provider.type';

export interface UnlinkProviderResult {
  provider: SocialProvider;
  unlinked: boolean;
}
