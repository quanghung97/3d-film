import { IsOptional, IsString } from 'class-validator';

/**
 * POST /users/onboarding body. Only self_description is kept; all other
 * personalization fields have been stripped.
 */
export class OnboardingDto {
  @IsOptional()
  @IsString()
  self_description?: string;
}
