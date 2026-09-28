import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  Equals,
  IsBoolean,
  IsIn,
  IsLatitude,
  IsLongitude,
  IsEnum,
  IsDateString,
  IsNotEmpty,
  IsString,
  IsTimeZone,
  Matches,
  ValidateIf,
} from 'class-validator';

import {
  OnboardingCheckpoint,
  InterpretationLength,
  InterpretationStyle,
  ProfileGender,
  SexualOrientation,
} from '../enums';
import { MVP_ONBOARDING_INTERESTS } from '../constants';

/**
 * Command for one persisted onboarding checkpoint. The service reads only the
 * fields owned by `checkpoint` and ignores known fields from other steps.
 */
export class UpdateOnboardingDto {
  @ApiProperty({ enum: OnboardingCheckpoint })
  @IsEnum(OnboardingCheckpoint)
  checkpoint!: OnboardingCheckpoint;

  @ApiPropertyOptional()
  @ValidateIf(
    (dto: UpdateOnboardingDto) =>
      dto.checkpoint === OnboardingCheckpoint.PROFILE ||
      (dto.checkpoint === OnboardingCheckpoint.CONSENT && dto.name != null),
  )
  @IsString()
  @IsNotEmpty()
  name?: string;

  @ApiPropertyOptional({ enum: ProfileGender })
  @ValidateIf(
    (dto: UpdateOnboardingDto) =>
      dto.checkpoint === OnboardingCheckpoint.PROFILE ||
      (dto.checkpoint === OnboardingCheckpoint.CONSENT && dto.gender != null),
  )
  @IsEnum(ProfileGender)
  gender?: ProfileGender | null;

  @ApiPropertyOptional({ enum: SexualOrientation })
  @ValidateIf(
    (dto: UpdateOnboardingDto) =>
      dto.checkpoint === OnboardingCheckpoint.PROFILE ||
      (dto.checkpoint === OnboardingCheckpoint.CONSENT &&
        dto.sexual_orientation != null),
  )
  @IsEnum(SexualOrientation)
  sexual_orientation?: SexualOrientation | null;

  @ApiPropertyOptional({ example: '1990-01-01' })
  @ValidateIf(
    (dto: UpdateOnboardingDto) =>
      dto.checkpoint === OnboardingCheckpoint.BIRTH_DATE ||
      (dto.checkpoint === OnboardingCheckpoint.CONSENT &&
        dto.birth_date != null),
  )
  @IsDateString({ strict: true })
  birth_date?: string;

  @ApiPropertyOptional({ example: 'Hanoi' })
  @ValidateIf(
    (dto: UpdateOnboardingDto) =>
      dto.checkpoint === OnboardingCheckpoint.BIRTH_PLACE ||
      (dto.checkpoint === OnboardingCheckpoint.CONSENT &&
        dto.birth_city != null),
  )
  @IsString()
  @IsNotEmpty()
  birth_city?: string;

  @ApiPropertyOptional({ example: 'Asia/Ho_Chi_Minh' })
  @ValidateIf(
    (dto: UpdateOnboardingDto) =>
      dto.checkpoint === OnboardingCheckpoint.BIRTH_PLACE ||
      (dto.checkpoint === OnboardingCheckpoint.CONSENT && dto.timezone != null),
  )
  @IsTimeZone()
  timezone?: string;

  @ApiPropertyOptional({ example: 21.0285 })
  @ValidateIf(
    (dto: UpdateOnboardingDto) =>
      dto.checkpoint === OnboardingCheckpoint.BIRTH_PLACE &&
      dto.birth_latitude != null,
  )
  @IsLatitude()
  birth_latitude?: number;

  @ApiPropertyOptional({ example: 105.8542 })
  @ValidateIf(
    (dto: UpdateOnboardingDto) =>
      dto.checkpoint === OnboardingCheckpoint.BIRTH_PLACE &&
      dto.birth_longitude != null,
  )
  @IsLongitude()
  birth_longitude?: number;

  @ApiPropertyOptional({ enum: ['known', 'unknown'] })
  @ValidateIf(
    (dto: UpdateOnboardingDto) =>
      dto.checkpoint === OnboardingCheckpoint.BIRTH_TIME_KNOWLEDGE ||
      (dto.checkpoint === OnboardingCheckpoint.CONSENT &&
        dto.birth_time_knowledge != null),
  )
  @IsIn(['known', 'unknown'])
  birth_time_knowledge?: 'known' | 'unknown';

  @ApiPropertyOptional({ example: '10:30:00' })
  @ValidateIf(
    (dto: UpdateOnboardingDto) =>
      dto.checkpoint === OnboardingCheckpoint.BIRTH_TIME ||
      (dto.checkpoint === OnboardingCheckpoint.CONSENT &&
        dto.birth_time != null),
  )
  @Matches(/^([01]\d|2[0-3]):[0-5]\d:[0-5]\d$/)
  birth_time?: string;

  @ApiPropertyOptional({ enum: MVP_ONBOARDING_INTERESTS })
  @ValidateIf(
    (dto: UpdateOnboardingDto) =>
      dto.checkpoint === OnboardingCheckpoint.PREFERENCES ||
      (dto.checkpoint === OnboardingCheckpoint.CONSENT &&
        dto.selected_interest != null),
  )
  @IsIn(MVP_ONBOARDING_INTERESTS)
  selected_interest?: (typeof MVP_ONBOARDING_INTERESTS)[number];

  @ApiPropertyOptional({ enum: InterpretationStyle })
  @ValidateIf(
    (dto: UpdateOnboardingDto) =>
      dto.checkpoint === OnboardingCheckpoint.PREFERENCES ||
      (dto.checkpoint === OnboardingCheckpoint.CONSENT &&
        dto.reading_voice != null),
  )
  @IsEnum(InterpretationStyle)
  reading_voice?: InterpretationStyle;

  @ApiPropertyOptional({ enum: InterpretationLength })
  @ValidateIf(
    (dto: UpdateOnboardingDto) =>
      dto.checkpoint === OnboardingCheckpoint.READING_LENGTH ||
      (dto.checkpoint === OnboardingCheckpoint.CONSENT &&
        dto.reading_length != null),
  )
  @IsEnum(InterpretationLength)
  reading_length?: InterpretationLength;

  @ApiPropertyOptional({ example: true })
  @ValidateIf(
    (dto: UpdateOnboardingDto) =>
      dto.checkpoint === OnboardingCheckpoint.CONSENT,
  )
  @IsBoolean()
  @Equals(true)
  tos_accepted?: boolean;

  @ApiPropertyOptional({ example: true })
  @ValidateIf(
    (dto: UpdateOnboardingDto) =>
      dto.checkpoint === OnboardingCheckpoint.CONSENT,
  )
  @IsBoolean()
  @Equals(true)
  finance_disclaimer_shown?: boolean;
}
