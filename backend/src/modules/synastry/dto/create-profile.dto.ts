import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsEnum,
  IsDateString,
  IsLatitude,
  IsLongitude,
  IsNotEmpty,
  IsOptional,
  IsString,
  IsTimeZone,
  Matches,
  MaxLength,
} from 'class-validator';
import {
  SynastryAstrologyMode,
  SynastryProfileGender,
  SynastryProfileOrientation,
} from '../enums';

/**
 * Create a saved partner profile (SYNASTRY_PROFILE). Birth fields are strings in
 * the partner wire format (YYYY-MM-DD / HH:MM:SS) — see synastry-profile.entity.
 */
export class CreateProfileDto {
  @ApiProperty({ example: 'Anjali' })
  @IsString()
  @IsNotEmpty()
  @MaxLength(120)
  name!: string;

  @ApiProperty({ example: '1992-04-18' })
  @IsDateString({ strict: true })
  birthDate!: string;

  @ApiProperty({ example: '07:30:00' })
  @Matches(/^([01]\d|2[0-3]):[0-5]\d:[0-5]\d$/)
  birthTime!: string;

  @ApiProperty({ example: 'Hanoi' })
  @IsString()
  @IsNotEmpty()
  birthCity!: string;

  @ApiProperty({ example: 'Asia/Ho_Chi_Minh' })
  @IsTimeZone()
  timezone!: string;

  @ApiProperty({ example: 21.0285 })
  @IsLatitude()
  latitude!: number;

  @ApiProperty({ example: 105.8542 })
  @IsLongitude()
  longitude!: number;

  @ApiProperty({
    enum: SynastryProfileGender,
    example: SynastryProfileGender.FEMALE,
  })
  @IsEnum(SynastryProfileGender)
  gender!: SynastryProfileGender;

  @ApiPropertyOptional({
    enum: SynastryProfileOrientation,
    example: SynastryProfileOrientation.OTHER,
  })
  @IsOptional()
  @IsEnum(SynastryProfileOrientation)
  sexualOrientation?: SynastryProfileOrientation;

  @ApiPropertyOptional({
    enum: SynastryAstrologyMode,
    default: SynastryAstrologyMode.WESTERN,
  })
  @IsOptional()
  @IsEnum(SynastryAstrologyMode)
  astrologyMode: SynastryAstrologyMode = SynastryAstrologyMode.WESTERN;
}
