import { ApiProperty } from '@nestjs/swagger';

import { TransitAspectDto } from './transit-aspect.dto';
import { TransitEventDto } from './transit-event.dto';

/** `GET /transit-news/latest` — the combined home-hero payload. */
export class TransitNewsLatestResponseDto {
  @ApiProperty({ type: [TransitEventDto] })
  events!: TransitEventDto[];

  @ApiProperty({ type: [TransitAspectDto] })
  aspects!: TransitAspectDto[];

  @ApiProperty({
    example: '2026-09-21T02:50:00.000Z',
    description: 'When the backend read the partner feed',
  })
  asOf!: string;

  @ApiProperty({
    example: false,
    description:
      'Both collections came back empty. A valid state, not a failure — clients hide the section rather than erroring',
  })
  empty!: boolean;
}
