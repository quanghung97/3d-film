import { IsNotEmpty, IsString, Matches, MaxLength } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

import { IsValidTimezone } from '@common/validators';

/** Device timezone only; birth timezone and notification local times are separate. */
export class UpdateUserTimezoneDto {
  @ApiProperty({
    example: 'Asia/Ho_Chi_Minh',
    description:
      'Device IANA timezone identifier; raw signed offsets are not accepted.',
    maxLength: 255,
  })
  @IsString({ message: 'VAL-001' })
  @IsNotEmpty({ message: 'VAL-001' })
  @MaxLength(255, { message: 'VAL-001' })
  @Matches(/^[^+-]/, { message: 'VAL-001' })
  @IsValidTimezone({ message: 'VAL-001' })
  timezone!: string;
}
