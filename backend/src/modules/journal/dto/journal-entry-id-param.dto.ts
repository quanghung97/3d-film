import { ApiProperty } from '@nestjs/swagger';
import { IsNotEmpty, IsString } from 'class-validator';

/** :id route param for /journal/entries/:id. */
export class JournalEntryIdParamDto {
  @ApiProperty({ description: 'JournalEntry.id' })
  @IsString()
  @IsNotEmpty()
  id!: string;
}
