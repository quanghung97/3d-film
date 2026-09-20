import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsEnum, IsNumber, ValidateIf } from 'class-validator';
import { CreateMessageDto } from './create-message.dto';
import { ConversationLanguage } from '../enums';

/**
 * First-turn request. Mode and persona are intentionally absent: both are
 * read from the authenticated user's stored preferences by the server.
 */
export class CreateConversationDto extends CreateMessageDto {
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
