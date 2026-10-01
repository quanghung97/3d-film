import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsEnum, IsNumber, IsOptional, ValidateIf } from 'class-validator';
import {
  InterpretationLength,
  InterpretationStyle,
} from '@/modules/onboarding/enums';
import { CreateMessageDto } from './create-message.dto';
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
}
