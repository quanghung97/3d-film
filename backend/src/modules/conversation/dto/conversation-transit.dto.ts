import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsISO8601,
  IsNotEmpty,
  IsOptional,
  IsString,
  Matches,
  MaxLength,
} from 'class-validator';

/**
 * Snapshot of the Home transit a first turn is asked from. Stored as given:
 * `eventId` is opaque because the partner has no get-by-id.
 */
export class ConversationTransitDto {
  @ApiProperty({ example: 'evt-mars-leo-20261005', maxLength: 128 })
  @IsString()
  @IsNotEmpty()
  @Matches(/\S/)
  @MaxLength(128)
  eventId!: string;

  @ApiProperty({ example: 'Mars enters Leo', maxLength: 200 })
  @IsString()
  @IsNotEmpty()
  @Matches(/\S/)
  @MaxLength(200)
  title!: string;

  @ApiProperty({ example: 'Mars', maxLength: 32 })
  @IsString()
  @IsNotEmpty()
  @MaxLength(32)
  planet!: string;

  @ApiProperty({
    example: '2026-10-05T03:12:00Z',
    description: "ISO-8601; the feed's occursAtUtc",
  })
  @IsISO8601()
  occursAt!: string;

  @ApiPropertyOptional({
    example: 'Mars brings **drive** to your creative house.',
    maxLength: 4000,
    description: 'The reading the user saw (Markdown)',
  })
  @IsOptional()
  @IsString()
  @MaxLength(4000)
  description?: string;

  @ApiPropertyOptional({
    example: 'Mars transits your 5th house during your Mars period.',
    maxLength: 2000,
    description: "The upcoming-transit card's astroNote",
  })
  @IsOptional()
  @IsString()
  @MaxLength(2000)
  astroNote?: string;

  @ApiPropertyOptional({
    example: '2026-10-05T03:12:00Z',
    description: "ISO-8601; the card's milestones.entryAtUtc",
  })
  @IsOptional()
  @IsISO8601()
  entryAt?: string;

  @ApiPropertyOptional({
    example: '2026-11-20T08:00:00Z',
    description: "ISO-8601; the card's milestones.exitAtUtc",
  })
  @IsOptional()
  @IsISO8601()
  exitAt?: string;
}
