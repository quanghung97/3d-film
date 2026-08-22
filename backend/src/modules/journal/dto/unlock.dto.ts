import { ApiProperty } from '@nestjs/swagger';
import { IsNotEmpty, Matches } from 'class-validator';
import { JOURNAL_PIN_REGEX } from '../constants';

/** POST /journal/unlock — unlock the journal session with the PIN. */
export class UnlockDto {
  @ApiProperty({
    example: '123456',
    description: '6-digit numeric journal PIN',
  })
  @IsNotEmpty()
  @Matches(JOURNAL_PIN_REGEX, { message: 'pin must be exactly 6 digits' })
  pin!: string;
}
