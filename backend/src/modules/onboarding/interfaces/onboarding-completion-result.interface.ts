import type { SocialAuthResult } from '@/modules/auth/interfaces';
import type { LocalizedChartSignature } from '@/modules/vedic/interfaces';

export interface OnboardingCompletionResult extends SocialAuthResult {
  signatures: LocalizedChartSignature[];
}
