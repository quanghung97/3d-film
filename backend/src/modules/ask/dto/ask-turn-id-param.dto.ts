import { ApiProperty } from '@nestjs/swagger';
import { IsNotEmpty, IsString } from 'class-validator';

export class AskTurnIdParamDto {
  @ApiProperty({ example: 'b1f2c3d4-...' })
  @IsString()
  @IsNotEmpty()
  id!: string;
}
