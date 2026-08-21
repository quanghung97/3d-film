import { IsNotEmpty, IsString } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

/** POST /rectification/:id/apply body. */
export class ApplyRectificationDto {
  @ApiProperty({
    description:
      'id of the ProposedTime entry (RectificationSession.proposedTimes) to apply',
  })
  @IsString()
  @IsNotEmpty()
  selectedTimeId!: string;
}

/** POST /rectification/:id/apply response — plain class, no decorators
 *  (outbound shape, not an input surface). */
export class ApplyRectificationResponseDto {
  sessionId!: string;
  status!: string; // 'applied'
  appliedTime!: string;
  accessMode!: string; // 'life_map'
  freeSwapUntil?: string; // YYYY-MM-DD
}
