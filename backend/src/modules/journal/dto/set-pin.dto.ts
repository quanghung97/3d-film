import { ApiProperty } from '@nestjs/swagger';
import { IsNotEmpty, Matches } from 'class-validator';
import { JOURNAL_PIN_REGEX } from '../constants';

/** POST /journal/pin — set a journal PIN for the first time (hashed, never plaintext). */
export class SetPinDto {
  @ApiProperty({
    example: '123456',
    description: '6-digit numeric journal PIN',
  })
  @IsNotEmpty()
  @Matches(JOURNAL_PIN_REGEX, { message: 'pin must be exactly 6 digits' })
  pin!: string;

  @ApiProperty({
    example: '123456',
    description: 'Re-entered PIN — must match `pin`',
  })
  @IsNotEmpty()
  @Matches(JOURNAL_PIN_REGEX, {
    message: 'confirmPin must be exactly 6 digits',
  })
  confirmPin!: string;
}
