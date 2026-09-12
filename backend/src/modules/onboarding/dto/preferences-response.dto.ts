import { ApiProperty } from '@nestjs/swagger';

import { InterpretationLength, InterpretationStyle } from '../enums';

/** Response shape for post-onboarding Settings preferences. */
export class PreferencesResponseDto {
  @ApiProperty({ enum: InterpretationStyle, example: 'beginner_friendly' })
  preferred_interpretation_style!: InterpretationStyle;

  @ApiProperty({ enum: InterpretationLength, example: 'brief' })
  preferred_interpretation_length!: InterpretationLength;
}
