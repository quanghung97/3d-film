import { UserActionStatus } from '../enums';

export interface OnboardingResult {
  status: UserActionStatus.ONBOARDING_SAVED;
  profile_id: string;
}
