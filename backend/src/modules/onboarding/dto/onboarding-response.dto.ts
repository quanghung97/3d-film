import { ApiPropertyOptional } from '@nestjs/swagger';
import { BirthDataDto } from './birth-data.dto';

/**
 * Response DTOs — plain classes, no validation decorators (this is the
 * outbound shape, not an input surface).
 */
export class OnboardingResponseDto {
  onboarding_completed!: boolean;
  access_mode!: string; // 'journal' | 'life_map'

  /** Caller's birth-data snapshot, including the full chart from core-vedic. */
  @ApiPropertyOptional({ type: BirthDataDto })
  birthData?: BirthDataDto;
}

export class PreferencesResponseDto {
  preferred_interpretation_style!: string;
  preferred_interpretation_length!: string;
}
