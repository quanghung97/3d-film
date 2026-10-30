import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import {
  IsEnum,
  IsNumber,
  IsObject,
  IsOptional,
  IsString,
  Matches,
  MaxLength,
  ValidateIf,
  ValidateNested,
} from 'class-validator';
import {
  InterpretationLength,
  InterpretationStyle,
} from '@/modules/onboarding/enums';
import { CreateMessageDto } from './create-message.dto';
import { ConversationTransitDto } from './conversation-transit.dto';
import { CONVERSATION_QUOTE_MAX } from '../constants';
import { ConversationLanguage, ConversationMode } from '../enums';

/**
 * First-turn request. Mode is required so the conversation's astrology system
 * is immutable after creation. Reading voice is required from the
 * authenticated client's current snapshot.
 */
export class CreateConversationDto extends CreateMessageDto {
  @ApiProperty({ enum: ConversationMode, example: ConversationMode.WESTERN })
  @IsEnum(ConversationMode)
  mode!: ConversationMode;

  @ApiProperty({ enum: InterpretationStyle })
  @IsEnum(InterpretationStyle)
  readingVoice!: InterpretationStyle;

  @ApiPropertyOptional({ enum: InterpretationLength })
  @IsOptional()
  @IsEnum(InterpretationLength)
  readingLength?: InterpretationLength;

  @ApiProperty({ enum: ConversationLanguage, example: ConversationLanguage.EN })
  @IsEnum(ConversationLanguage)
  language!: ConversationLanguage;

  @ApiPropertyOptional({ example: 10.8231, nullable: true })
  @ValidateIf(
    (dto: CreateConversationDto) =>
      dto.currentLatitude !== undefined || dto.currentLongitude !== undefined,
  )
  @IsNumber({ allowNaN: false, allowInfinity: false })
  currentLatitude?: number;

  @ApiPropertyOptional({ example: 106.6297, nullable: true })
  @ValidateIf(
    (dto: CreateConversationDto) =>
      dto.currentLatitude !== undefined || dto.currentLongitude !== undefined,
  )
  @IsNumber({ allowNaN: false, allowInfinity: false })
  currentLongitude?: number;

  @ApiPropertyOptional({
    type: ConversationTransitDto,
    description:
      'Home transit the conversation is asked from; kept for every turn.',
  })
  @IsOptional()
  @IsObject()
  @ValidateNested()
  @Type(() => ConversationTransitDto)
  transit?: ConversationTransitDto;

  @ApiPropertyOptional({
    example: 'Mars brings drive to your creative house.',
    maxLength: CONVERSATION_QUOTE_MAX,
    description:
      'Passage selected in the transit reading; stored on the first user message.',
  })
  @IsOptional()
  @IsString()
  @Matches(/\S/)
  @MaxLength(CONVERSATION_QUOTE_MAX)
  quote?: string;
}
