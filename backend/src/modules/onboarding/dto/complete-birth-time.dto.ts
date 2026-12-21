import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsLatitude,
  IsLongitude,
  IsNotEmpty,
  IsString,
  IsTimeZone,
  Matches,
  ValidateIf,
} from 'class-validator';

/** True when the caller started the optional place group (any field present). */
const hasPlaceGroup = (dto: CompleteBirthTimeDto): boolean =>
  dto.birth_city != null ||
  dto.timezone != null ||
  dto.birth_latitude != null ||
  dto.birth_longitude != null;

/**
 * Command for `PATCH /onboarding/birth-time`: a legacy journal user who already
 * finished onboarding supplies the missing birth time and, when the stored
 * birth data lacks coordinates, the whole birth place. The place group is
 * all-or-nothing: once any of its four fields is sent, all four are required.
 */
export class CompleteBirthTimeDto {
  @ApiProperty({ example: '10:30:00', description: '24h HH:mm:ss' })
  @Matches(/^([01]\d|2[0-3]):[0-5]\d:[0-5]\d$/)
  birth_time!: string;

  @ApiPropertyOptional({ example: 'Hanoi' })
  @ValidateIf(hasPlaceGroup)
  @IsString()
  @IsNotEmpty()
  birth_city?: string;

  @ApiPropertyOptional({ example: 'Asia/Ho_Chi_Minh' })
  @ValidateIf(hasPlaceGroup)
  @IsTimeZone()
  timezone?: string;

  @ApiPropertyOptional({ example: 21.0285 })
  @ValidateIf(hasPlaceGroup)
  @IsLatitude()
  birth_latitude?: number;

  @ApiPropertyOptional({ example: 105.8542 })
  @ValidateIf(hasPlaceGroup)
  @IsLongitude()
  birth_longitude?: number;
}
