import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import type { UpcomingTransitScene, UpcomingTransitTiming } from 'public-vedic-sdk';
import type { SkyEphemerisSample } from '@/modules/vedic/interfaces';
import {
  UpcomingTransitCardDto,
  UpcomingTransitMilestonesDto,
  UpcomingTransitTopicDto,
} from './upcoming-transit-card.dto';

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

export class FilmUpcomingCardDto {
  @ApiProperty() id!: string;
  @ApiProperty() masterTitle!: string;
  @ApiProperty() sortAtUtc!: string;
  @ApiPropertyOptional({
    enum: ['just_happened', 'ongoing', 'future'],
    description: 'Core event lifecycle relative to the requested time',
  })
  timing?: UpcomingTransitTiming;
  @ApiPropertyOptional({ type: UpcomingTransitMilestonesDto })
  milestones?: UpcomingTransitMilestonesDto;
  @ApiPropertyOptional({ description: 'Core Rework event code used to direct the scene' })
  eventType?: string;
  @ApiPropertyOptional({ description: 'Natal house used by the ordered Story topics' })
  house?: number;
  @ApiProperty({ type: [UpcomingTransitTopicDto] })
  topics!: UpcomingTransitTopicDto[];
  @ApiPropertyOptional({ type: Object })
  scene?: UpcomingTransitScene;
}

export class FilmUpcomingResponseDto {
  @ApiProperty({ type: [FilmUpcomingCardDto] })
  cards!: FilmUpcomingCardDto[];
  @ApiProperty() asOf!: string;
  @ApiProperty() empty!: boolean;
  @ApiProperty({ type: Object })
  sky!: SkyEphemerisSample;
}
