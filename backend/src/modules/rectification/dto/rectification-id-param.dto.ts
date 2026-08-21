import { IsNotEmpty, IsString } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

/** :id route param for /rectification/:id/apply and /rectification/:id/swap. */
export class RectificationIdParamDto {
  @ApiProperty({ description: 'RectificationSession.id' })
  @IsString()
  @IsNotEmpty()
  id!: string;
}
