import { ApiProperty } from '@nestjs/swagger';
import { IsNotEmpty, Matches } from 'class-validator';
import { JOURNAL_PIN_REGEX } from '../constants';

/**
 * PATCH /journal/pin — change an existing journal PIN (UC-JOUR-W-03).
 *
 * Distinct from POST /journal/pin/reset: this proves knowledge of the CURRENT
 * PIN rather than a fresh re-authentication, so it never needs the re-auth
 * stamp — but it is a second PIN-guessing surface and shares unlock()'s
 * lockout budget.
 */
export class ChangePinDto {
  @ApiProperty({
    example: '123456',
    description: 'The PIN currently in force',
  })
  @IsNotEmpty()
  @Matches(JOURNAL_PIN_REGEX, {
    message: 'currentPin must be exactly 6 digits',
  })
  currentPin!: string;

  @ApiProperty({
    example: '654321',
    description: '6-digit numeric PIN to replace it with',
  })
  @IsNotEmpty()
  @Matches(JOURNAL_PIN_REGEX, { message: 'newPin must be exactly 6 digits' })
  newPin!: string;

  @ApiProperty({
    example: '654321',
    description: 'Re-entered new PIN — must match `newPin`',
  })
  @IsNotEmpty()
  @Matches(JOURNAL_PIN_REGEX, {
    message: 'confirmNewPin must be exactly 6 digits',
  })
  confirmNewPin!: string;
}
