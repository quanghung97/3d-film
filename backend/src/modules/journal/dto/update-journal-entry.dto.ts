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

  /**
   * Omit to keep the stored title; send an explicit `null` to clear it.
   * `@IsOptional()` skips validation for null as well as undefined, so the
   * nullable type reflects a request shape that genuinely reaches the service.
   */
  @ApiPropertyOptional({
    description:
      'Updated entry title (encrypted at rest); omit to keep, null to clear',
    maxLength: 120,
    nullable: true,
  })
  @IsOptional()
  @IsString()
  @MaxLength(120)
  title?: string | null;
}
