import { ApiProperty } from '@nestjs/swagger';

import { UpcomingTransitCardDto } from './upcoming-transit-card.dto';

/** `GET /home/upcoming-transits` — the Home transit orbit's cards. */
export class UpcomingTransitsResponseDto {
  @ApiProperty({
    type: [UpcomingTransitCardDto],
    description: "At most 20, in the partner's order (soonest first)",
  })
  cards!: UpcomingTransitCardDto[];

  @ApiProperty({
    example: '2026-10-04T00:00:00.000Z',
    description: "The partner's query anchor (asOfUtc)",
  })
  asOf!: string;

  @ApiProperty({
    example: false,
    description:
      'No cards: no partner chart yet, or no transit in the window. A valid state, not a failure',
  })
  empty!: boolean;
}
