import { ApiProperty } from '@nestjs/swagger';
import { IsNotEmpty, IsString, MaxLength } from 'class-validator';
import { ASK_QUESTION_MAX } from '../constants';

export class CreateTurnDto {
  @ApiProperty({ example: 'What does my chart say about career this month?' })
  @IsString()
  @IsNotEmpty()
  @MaxLength(ASK_QUESTION_MAX)
  question!: string;
}
