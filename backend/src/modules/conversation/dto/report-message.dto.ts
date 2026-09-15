import { ApiProperty } from '@nestjs/swagger';
import { IsNotEmpty, IsString, Matches, MaxLength } from 'class-validator';

/** POST /messages/:assistantMessageId/report body. */
export class ReportMessageDto {
  @ApiProperty({
    example: 'This answer was not relevant to my question.',
    maxLength: 2000,
  })
  @IsString()
  @IsNotEmpty()
  @Matches(/\S/)
  @MaxLength(2000)
  reason!: string;
}

export class CreateMessageReportDto extends ReportMessageDto {}
