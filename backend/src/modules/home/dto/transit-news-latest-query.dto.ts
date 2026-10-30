import { ApiPropertyOptional } from '@nestjs/swagger';
import { IsEnum, IsOptional } from 'class-validator';

import { ConversationMode } from '@/modules/conversation/enums';

/** Optional reader vocabulary for the combined Home panchanga feed. */
export class TransitNewsLatestQueryDto {
  @ApiPropertyOptional({
    enum: ConversationMode,
    description:
      "Astrology vocabulary. Western latest uses today's date in the user's timezone; Vedic latest keeps the existing 14-day window. Defaults to the saved mode, or western when omitted.",
  })
  @IsOptional()
  @IsEnum(ConversationMode)
  mode?: ConversationMode;
}
