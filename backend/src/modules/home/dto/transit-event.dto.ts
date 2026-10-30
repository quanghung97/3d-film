import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';

/**
 * One transiting planet's Gochara event, as served to clients.
 *
 * A passthrough of the partner's `PanchangaEvent`
 * (`@/modules/vedic/interfaces`) — no field is derived here. The partner
 * projects the reader's vocabulary: `nakshatra`/`nakshatraLord`/`pada` come
 * back in vedic mode only, `lunarMansion`/`mansionLord`/`mansionQuarter` in
 * western mode only — the other trio is absent, not empty.
 */
export class TransitEventDto {
  @ApiProperty({ example: 'evt-moon-rohini-20260921' })
  id!: string;

  @ApiProperty({ example: 'Moon' })
  planet!: string;

  @ApiProperty({
    example: 'Nakshatra_Change',
    description: "The engine's Title_Case event spelling; it owns this set",
  })
  eventType!: string;

  @ApiProperty({ example: '2026-09-21T02:50:00.000Z' })
  occursAtUtc!: string;

  @ApiProperty({ example: '2026-09-21T09:50:00+07:00' })
  occursAtLocal!: string;

  @ApiProperty({ example: 'Asia/Ho_Chi_Minh' })
  timezone!: string;

  @ApiProperty({
    example: 'Krittika',
    description: 'Position BEFORE the event — a position, not a timestamp',
  })
  from!: string;

  @ApiProperty({
    example: 'Rohini',
    description: 'Position AFTER the event — a position, not a timestamp',
  })
  to!: string;

  @ApiProperty({ example: 43.21 })
  longitude!: number;

  @ApiProperty({ example: 'Taurus' })
  sign!: string;

  @ApiPropertyOptional({ example: 'Rohini', description: 'Vedic mode only' })
  nakshatra?: string;

  @ApiPropertyOptional({ example: 'Moon', description: 'Vedic mode only' })
  nakshatraLord?: string;

  @ApiPropertyOptional({ example: 2, description: 'Vedic mode only' })
  pada?: number;

  @ApiPropertyOptional({
    example: 'Aldebaran',
    description: 'Western mode only',
  })
  lunarMansion?: string;

  @ApiPropertyOptional({
    example: 'Moon',
    description: 'Western mode only',
  })
  mansionLord?: string;

  @ApiPropertyOptional({ example: 2, description: 'Western mode only' })
  mansionQuarter?: number;

  @ApiPropertyOptional({
    example: 'A changing rhythm around marriage',
    description:
      'Partner-provided editorial headline; absent until the partner sends one',
  })
  title?: string;

  @ApiPropertyOptional({
    example: '### Transit\n\nA **Markdown** description of this event.',
    description: 'Partner-provided Markdown description of the transit',
  })
  description?: string;
}
