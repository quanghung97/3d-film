import { ApiProperty } from '@nestjs/swagger';
import { IsNotEmpty, IsString, MaxLength } from 'class-validator';

/**
 * PATCH /journal/entries/:id — optional update of the body only. `entryTimestamp`
 * and the attached calendar day are immutable (no backdate — REQ-JOUR-03).
 */
export class UpdateJournalEntryDto {
  @ApiProperty({ description: 'Updated journal body (encrypted at rest)' })
  @IsString()
  @IsNotEmpty()
  @MaxLength(50000)
  body!: string;
}
