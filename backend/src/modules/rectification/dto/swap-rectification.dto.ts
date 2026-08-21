import { IsNotEmpty, IsString } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

/** POST /rectification/:id/swap body. */
export class SwapRectificationDto {
  @ApiProperty({
    description:
      'id of the ProposedTime entry (RectificationSession.proposedTimes) to swap to',
  })
  @IsString()
  @IsNotEmpty()
  selectedTimeId!: string;
}

/** POST /rectification/:id/swap response — plain class, no decorators
 *  (outbound shape, not an input surface). */
export class SwapRectificationResponseDto {
  sessionId!: string;
  status!: string; // 'applied'
  appliedTime!: string;
  freeSwapUntil?: string; // YYYY-MM-DD, undefined once outside the window (quota was consumed)
}
