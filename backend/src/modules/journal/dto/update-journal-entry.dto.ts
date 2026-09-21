import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsNotEmpty, IsOptional, IsString, MaxLength } from 'class-validator';

/**
 * PATCH /journal/entries/:id — update of the body, and optionally the title.
 * `entryTimestamp` and the attached calendar day are immutable (no backdate —
 * REQ-JOUR-03). Omitting `title` leaves the stored one untouched.
 */
export class UpdateJournalEntryDto {
  @ApiProperty({ description: 'Updated journal body (encrypted at rest)' })
  @IsString()
  @IsNotEmpty()
  @MaxLength(50000)
  body!: string;

  @ApiPropertyOptional({
    description: 'Updated entry title (encrypted at rest); omit to keep',
    maxLength: 120,
  })
  @IsOptional()
  @IsString()
  @MaxLength(120)
  title?: string;
}
