import { ApiProperty } from '@nestjs/swagger';
import { IsNotEmpty, IsString, MaxLength, Matches } from 'class-validator';
import { JOURNAL_PIN_REGEX } from '../constants';

/**
 * POST /journal/pin/reset — authenticated session plus a one-use reset proof.
 * Never leaks or recovers the old PIN.
 */
export class ResetPinDto {
  @ApiProperty({ description: 'One-use token from POST /journal/pin/reauth' })
  @IsString()
  @IsNotEmpty()
  @MaxLength(2048)
  resetToken!: string;

  @ApiProperty({
    example: '654321',
    description: 'New 6-digit numeric journal PIN',
  })
  @IsNotEmpty()
  @Matches(JOURNAL_PIN_REGEX, { message: 'pin must be exactly 6 digits' })
  pin!: string;

  @ApiProperty({
    example: '654321',
    description: 'Re-entered new PIN — must match `pin`',
  })
  @IsNotEmpty()
  @Matches(JOURNAL_PIN_REGEX, {
    message: 'confirmPin must be exactly 6 digits',
  })
  confirmPin!: string;
}
