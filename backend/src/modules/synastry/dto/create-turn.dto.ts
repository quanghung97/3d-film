import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsEnum, IsNotEmpty, IsOptional, IsString } from 'class-validator';
import { SynastryCompatibilityType } from '../enums';

/** `POST /synastry` body — spend a turn against a saved partner profile. */
export class CreateTurnDto {
  @ApiProperty({ example: 'f47ac10b-58cc-4372-a567-0e02b2c3d479' })
  @IsString()
  @IsNotEmpty()
  profileId!: string;

  @ApiPropertyOptional({
    enum: SynastryCompatibilityType,
    example: SynastryCompatibilityType.VEDIC,
  })
  @IsOptional()
  @IsEnum(SynastryCompatibilityType)
  compatibilityType?: SynastryCompatibilityType;
}
