import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsIn,
  IsNotEmpty,
  IsNumber,
  IsOptional,
  IsString,
  MaxLength,
} from 'class-validator';
import { SynastryProfileGender, SynastryProfileOrientation } from '../enums';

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
  @IsString()
  @IsNotEmpty()
  birthDate!: string;

  @ApiPropertyOptional({ example: '07:30:00' })
  @IsOptional()
  @IsString()
  birthTime?: string;

  @ApiProperty({ example: 'Hanoi' })
  @IsString()
  @IsNotEmpty()
  birthCity!: string;

  @ApiProperty({ example: 'Asia/Ho_Chi_Minh' })
  @IsString()
  @IsNotEmpty()
  timezone!: string;

  @ApiPropertyOptional({ example: 21.0285 })
  @IsOptional()
  @IsNumber()
  latitude?: number;

  @ApiPropertyOptional({ example: 105.8542 })
  @IsOptional()
  @IsNumber()
  longitude?: number;

  @ApiProperty({
    enum: SynastryProfileGender,
    example: SynastryProfileGender.FEMALE,
  })
  @IsIn(Object.values(SynastryProfileGender))
  gender!: SynastryProfileGender;

  @ApiPropertyOptional({
    enum: SynastryProfileOrientation,
    example: SynastryProfileOrientation.OTHER,
  })
  @IsOptional()
  @IsIn(Object.values(SynastryProfileOrientation))
  sexualOrientation?: SynastryProfileOrientation;
}
