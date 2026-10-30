import { IsEnum, IsOptional } from 'class-validator';
import { ApiPropertyOptional } from '@nestjs/swagger';

import {
  InterpretationLength,
  InterpretationStyle,
} from '@/modules/onboarding/enums';
import { ConversationMode } from '@/modules/conversation/enums';

/**
 * PATCH /users/me/interpretation-preferences body. Partial update — a field
 * omitted from the payload is left untouched; only fields present are
 * validated/applied (mirrors `UpdatePreferencesDto` in the onboarding module,
 * under the settings-screen field names `reading_voice`/`reading_depth` and
 * the astrology system field `mode`).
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

  @ApiPropertyOptional({
    enum: ConversationMode,
    description:
      'Astrology system used for new readings: western or vedic. Vedic requires Pro.',
  })
  @IsOptional()
  @IsEnum(ConversationMode)
  mode?: ConversationMode;
}
