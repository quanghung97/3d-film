import { ApiProperty } from '@nestjs/swagger';
import { IsEnum, IsNumber } from 'class-validator';
import { CreateMessageDto } from './create-message.dto';
import { AskLanguage } from '../enums';

/**
 * First-turn request. Mode and persona are intentionally absent: both are
 * read from the authenticated user's stored preferences by the server.
 */
export class CreateConversationDto extends CreateMessageDto {
  @ApiProperty({ enum: AskLanguage, example: AskLanguage.EN })
  @IsEnum(AskLanguage)
  language!: AskLanguage;

  @ApiProperty({ example: 10.8231 })
  @IsNumber({ allowNaN: false, allowInfinity: false })
  currentLatitude!: number;

  @ApiProperty({ example: 106.6297 })
  @IsNumber({ allowNaN: false, allowInfinity: false })
  currentLongitude!: number;
}

/** Explicit name for callers that prefer the feature prefix. */
export class CreateAskConversationDto extends CreateConversationDto {}
