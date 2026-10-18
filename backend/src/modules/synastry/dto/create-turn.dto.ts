import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsEnum, IsNotEmpty, IsOptional, IsString } from 'class-validator';
import { Language } from '@common/enums';
import { InterpretationStyle } from '@/modules/onboarding/enums';
import {
  SynastryAstrologyMode,
  SynastryDashaWindowPreset,
  SynastryRelationshipIntent,
} from '../enums';

/** `POST /synastry` body — spend a turn against a saved partner profile. */
export class CreateTurnDto {
  @ApiProperty({ example: 'f47ac10b-58cc-4372-a567-0e02b2c3d479' })
  @IsString()
  @IsNotEmpty()
  profileId!: string;

  @ApiProperty({
    enum: SynastryRelationshipIntent,
    example: SynastryRelationshipIntent.LOVE,
  })
  @IsEnum(SynastryRelationshipIntent)
  relationshipIntent!: SynastryRelationshipIntent;

  @ApiProperty({ enum: InterpretationStyle })
  @IsEnum(InterpretationStyle)
  readingVoice!: InterpretationStyle;

  @ApiPropertyOptional({
    enum: Language,
    description:
      'Content language; overrides the saved account language when provided.',
  })
  @IsOptional()
  @IsEnum(Language, { message: 'VAL-001' })
  language?: Language;

  @ApiPropertyOptional({
    enum: SynastryAstrologyMode,
    default: SynastryAstrologyMode.WESTERN,
  })
  @IsOptional()
  @IsEnum(SynastryAstrologyMode)
  astrologyMode: SynastryAstrologyMode = SynastryAstrologyMode.WESTERN;

  @ApiPropertyOptional({
    enum: SynastryDashaWindowPreset,
    default: SynastryDashaWindowPreset.THREE_YEARS,
  })
  @IsOptional()
  @IsEnum(SynastryDashaWindowPreset)
  dashaWindowPreset: SynastryDashaWindowPreset =
    SynastryDashaWindowPreset.THREE_YEARS;
}
