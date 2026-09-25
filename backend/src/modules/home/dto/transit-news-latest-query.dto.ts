import { ApiPropertyOptional } from '@nestjs/swagger';
import { IsEnum, IsOptional } from 'class-validator';

import { ConversationMode } from '@/modules/conversation/enums';

/** Optional reader vocabulary for the combined Home panchanga feed. */
export class TransitNewsLatestQueryDto {
  @ApiPropertyOptional({
    enum: ConversationMode,
    description: 'Astrology vocabulary; defaults to western when omitted',
  })
  @IsOptional()
  @IsEnum(ConversationMode)
  mode?: ConversationMode;
}
