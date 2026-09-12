import type { CanonicalUserSnapshot } from '@/modules/users/interfaces';

export interface OnboardingCheckpointResult {
  success: true;
  message: 'Onboarding checkpoint saved';
  data: CanonicalUserSnapshot;
}
