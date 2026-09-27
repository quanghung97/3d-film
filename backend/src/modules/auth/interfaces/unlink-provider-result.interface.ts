import type { SocialProvider } from '../enums';

export interface UnlinkProviderResult {
  provider: SocialProvider;
  unlinked: boolean;
}
