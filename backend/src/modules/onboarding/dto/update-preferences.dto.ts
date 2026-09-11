import { IsEnum, IsOptional } from 'class-validator';
import { ApiPropertyOptional } from '@nestjs/swagger';

import { InterpretationLength, InterpretationStyle } from '../enums';

/**
 * PATCH /users/me/preferences body (REQ-ONBD-005 "change-preferences-in-settings").
 * Post-onboarding style/length change — no IAP check; Free tier still caps
 * `preferred_interpretation_length` to `brief` server-side.
 */
export class UpdatePreferencesDto {
  @ApiPropertyOptional({ enum: InterpretationStyle })
  @IsOptional()
  @IsEnum(InterpretationStyle)
  preferred_interpretation_style?: InterpretationStyle;

  @ApiPropertyOptional({ enum: InterpretationLength })
  @IsOptional()
  @IsEnum(InterpretationLength)
  preferred_interpretation_length?: InterpretationLength;
}
