import { IsIn, IsOptional } from 'class-validator';
import { ApiPropertyOptional } from '@nestjs/swagger';

import {
  INTERPRETATION_LENGTH_VALUES,
  INTERPRETATION_STYLE_VALUES,
} from '../constants';

/**
 * PATCH /users/me/preferences body (REQ-ONBD-005 "change-preferences-in-settings").
 * Post-onboarding style/length change — no IAP check; Free tier still caps
 * `preferred_interpretation_length` to `brief` server-side.
 */
export class UpdatePreferencesDto {
  @ApiPropertyOptional({ enum: INTERPRETATION_STYLE_VALUES })
  @IsOptional()
  @IsIn(INTERPRETATION_STYLE_VALUES)
  preferred_interpretation_style?: string;

  @ApiPropertyOptional({ enum: INTERPRETATION_LENGTH_VALUES })
  @IsOptional()
  @IsIn(INTERPRETATION_LENGTH_VALUES)
  preferred_interpretation_length?: string;
}
