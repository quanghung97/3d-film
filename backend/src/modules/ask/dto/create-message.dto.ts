import { ApiProperty } from '@nestjs/swagger';
import {
  IsNotEmpty,
  IsString,
  IsUUID,
  Matches,
  MaxLength,
} from 'class-validator';
import { ASK_QUESTION_MAX } from '../constants';

/** Shared message shape used by follow-up submissions. */
export class CreateMessageDto {
  @ApiProperty({ format: 'uuid' })
  @IsUUID()
  clientMessageId!: string;

  @ApiProperty({
    example: 'What should I focus on next?',
    maxLength: ASK_QUESTION_MAX,
  })
  @IsString()
  @IsNotEmpty()
  @Matches(/\S/)
  @MaxLength(ASK_QUESTION_MAX)
  message!: string;
}

/** Explicit name for callers that prefer the feature prefix. */
export class CreateAskMessageDto extends CreateMessageDto {}
