import { ApiProperty } from '@nestjs/swagger';
import { IsNotEmpty, IsString } from 'class-validator';

export class ReportTurnDto {
  @ApiProperty({ example: 'This answer was off-topic for my question.' })
  @IsString()
  @IsNotEmpty()
  reason!: string;
}
