import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import type {
  UpcomingTransitKind,
  UpcomingTransitResonance,
  UpcomingTransitTiming,
  UpcomingTransitNarrativeWindow,
  UpcomingTransitTopic,
} from 'public-vedic-sdk';
import { UpcomingTransitWhyDto } from './upcoming-transit-why.dto';

export class UpcomingTransitNarrativeWindowDto implements UpcomingTransitNarrativeWindow {
  @ApiProperty() startAtUtc!: string;
  @ApiProperty() startAtLocal!: string;
  @ApiProperty() endAtUtc!: string;
  @ApiProperty() endAtLocal!: string;
  @ApiProperty({
    description: 'computed-transition | projected-snapshot | incomplete',
  })
  precision!: UpcomingTransitNarrativeWindow['precision'];
  @ApiProperty({ description: 'transition | trigger | background' })
  role!: UpcomingTransitNarrativeWindow['role'];
}

export class UpcomingTransitTopicDto implements UpcomingTransitTopic {
  @ApiProperty() topicId!: string;

  @ApiProperty() label!: string;

  @ApiProperty() title!: string;

  @ApiProperty() narrative!: string;

  @ApiProperty() chatQuestion!: string;
}

/** A card's timing. The partner's `''` (no such milestone) is served as null. */
export class UpcomingTransitMilestonesDto {
  @ApiProperty({
    type: String,
    nullable: true,
    example: '2026-10-05T03:12:00.000Z',
  })
  entryAtUtc!: string | null;

  @ApiProperty({ type: String, nullable: true, example: null })
  exactAtUtc!: string | null;

  @ApiProperty({
    type: String,
    nullable: true,
    example: '2026-11-20T08:00:00.000Z',
  })
  exitAtUtc!: string | null;

  @ApiProperty({
    example: false,
    description: 'An earlier milestone fell before the query window',
  })
  earlierMilestoneMissing!: boolean;
}

/**
 * One upcoming transit from the partner's `upcomingTransits` timeline.
 * `planet`/`sign`/`house` come from the card's first transit fact, so a
 * two-planet aspect card is drawn as its first planet. `why` retains every
 * transit fact and chart connection for the detail screen.
 */
export class UpcomingTransitCardDto {
  @ApiProperty({
    example: 'ut_9f2c',
    description: "Opaque; the conversation transit snapshot's eventId",
  })
  id!: string;

  @ApiProperty({ enum: ['event', 'aspect'], example: 'event' })
  kind!: UpcomingTransitKind;

  @ApiProperty({
    enum: ['just_happened', 'ongoing', 'future'],
    example: 'future',
  })
  timing!: UpcomingTransitTiming;

  @ApiProperty({
    example: 'Sign_Change',
    description: "The partner's event type, passed through",
  })
  eventType!: string;

  @ApiProperty({ example: 'Mars' })
  planet!: string;

  @ApiProperty({ example: 'Leo' })
  sign!: string;

  @ApiProperty({ example: 5 })
  house!: number;

  @ApiProperty({ example: 'Mars enters Leo' })
  title!: string;

  @ApiProperty({
    example: 'Drive gathers around your creative life.',
    description: 'Template-rendered reading',
  })
  narrative!: string;

  @ApiProperty({
    example: 'Mars transits your 5th house during your Mars period.',
    description: 'Technical prose for the detail panel',
  })
  astroNote!: string;

  @ApiProperty({
    type: [String],
    example: ['How can I use this drive well?', 'What should I focus on?'],
    description: 'Suggested questions for the chat composer, in partner order',
  })
  chatQuestions!: string[];

  @ApiProperty({ example: true })
  highlighted!: boolean;

  @ApiProperty({ enum: ['none', 'indirect', 'direct'], example: 'direct' })
  resonance!: UpcomingTransitResonance;

  @ApiProperty({ type: UpcomingTransitWhyDto })
  why!: UpcomingTransitWhyDto;

  @ApiProperty({ example: '2026-10-05T03:12:00.000Z' })
  sortAtUtc!: string;

  @ApiProperty({ type: UpcomingTransitMilestonesDto })
  milestones!: UpcomingTransitMilestonesDto;

  @ApiPropertyOptional({ type: UpcomingTransitNarrativeWindowDto })
  narrativeWindow?: UpcomingTransitNarrativeWindowDto;

  @ApiPropertyOptional({ example: 'Mars through your fifth house' })
  masterTitle?: string;

  @ApiPropertyOptional({ type: [UpcomingTransitTopicDto] })
  topics?: UpcomingTransitTopicDto[];
}
