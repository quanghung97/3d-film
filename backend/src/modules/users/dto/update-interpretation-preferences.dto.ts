import { IsEnum, IsOptional } from 'class-validator';
import { ApiPropertyOptional } from '@nestjs/swagger';

import {
  InterpretationLength,
  InterpretationStyle,
} from '@/modules/onboarding/enums';

/**
 * PATCH /users/me/interpretation-preferences body. Partial update — a field
 * omitted from the payload is left untouched; only fields present are
 * validated/applied (mirrors `UpdatePreferencesDto` in the onboarding module,
 * under the settings-screen field names `reading_voice`/`reading_depth`).
 */
export class UpdateInterpretationPreferencesDto {
  @ApiPropertyOptional({ enum: InterpretationStyle })
  @IsOptional()
  @IsEnum(InterpretationStyle)
  reading_voice?: InterpretationStyle;

  @ApiPropertyOptional({ enum: InterpretationLength })
  @IsOptional()
  @IsEnum(InterpretationLength)
  reading_depth?: InterpretationLength;
}
