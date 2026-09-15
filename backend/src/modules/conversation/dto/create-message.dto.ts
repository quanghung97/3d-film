import { ApiProperty } from '@nestjs/swagger';
import {
  IsNotEmpty,
  IsString,
  IsUUID,
  Matches,
  MaxLength,
} from 'class-validator';
import { CONVERSATION_QUESTION_MAX } from '../constants';

/** Shared message shape used by follow-up submissions. */
export class CreateMessageDto {
  @ApiProperty({ format: 'uuid' })
  @IsUUID()
  clientMessageId!: string;

  @ApiProperty({
    example: 'What should I focus on next?',
    maxLength: CONVERSATION_QUESTION_MAX,
  })
  @IsString()
  @IsNotEmpty()
  @Matches(/\S/)
  @MaxLength(CONVERSATION_QUESTION_MAX)
  message!: string;
}
