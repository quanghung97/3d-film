import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import {
  IsDate,
  IsNotEmpty,
  IsOptional,
  IsString,
  MaxLength,
} from 'class-validator';

/** POST /journal/entries — create a journal entry. */
export class CreateJournalEntryDto {
  @ApiProperty({ description: 'Journal body (encrypted at rest)' })
  @IsString()
  @IsNotEmpty()
  @MaxLength(50000)
  body!: string;

  @ApiPropertyOptional({
    description: 'Optional entry title (encrypted at rest)',
    maxLength: 120,
  })
  @IsOptional()
  @IsString()
  @MaxLength(120)
  title?: string;

  /**
   * Optional explicit timestamp. The server always overwrites this with `now`
   * (no backdate — REQ-JOUR-03); a past value is rejected with VAL-001.
   */
  @ApiPropertyOptional({
    description:
      'Optional timestamp; ignored/overwritten by server. A past value is rejected (VAL-001).',
    type: 'string',
    format: 'date-time',
  })
  @IsOptional()
  @Type(() => Date)
  @IsDate()
  entryTimestamp?: Date;
}
