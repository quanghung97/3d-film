import { ApiProperty } from '@nestjs/swagger';

import { TransitAspectDto } from './transit-aspect.dto';

/** `GET /transit-news/aspects` — aspect-only read with its own filter set. */
export class TransitNewsAspectsResponseDto {
  @ApiProperty({ type: [TransitAspectDto] })
  aspects!: TransitAspectDto[];

  @ApiProperty({
    example: '2026-09-21T02:50:00.000Z',
    description: 'When the backend read the partner feed',
  })
  asOf!: string;

  @ApiProperty({
    example: false,
    description: 'No aspects in the window. A valid state, not a failure',
  })
  empty!: boolean;
}
