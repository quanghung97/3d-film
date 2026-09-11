import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { BirthDataDto } from './birth-data.dto';
import { InterpretationLength, InterpretationStyle } from '../enums';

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
  @ApiProperty({ enum: InterpretationStyle, example: 'beginner_friendly' })
  preferred_interpretation_style!: InterpretationStyle;

  @ApiProperty({ enum: InterpretationLength, example: 'brief' })
  preferred_interpretation_length!: InterpretationLength;
}
