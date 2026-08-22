import {
  IsBoolean,
  IsIn,
  IsNotEmpty,
  IsNumber,
  IsOptional,
  IsString,
  ValidateIf,
} from 'class-validator';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';

import { IsValidTimezone } from '@common/validators';
import {
  INTERPRETATION_LENGTH_VALUES,
  INTERPRETATION_STYLE_VALUES,
} from '../constants';

// REQ-ONBD-003 allowed value sets — "Giá trị cho phép" list in
// docs/srs/04-features/F02-onboarding-birth-data.md. Local to this DTO: no
// other module needs these yet (unlike style/length, shared with
// UpdatePreferencesDto via ../constants).
const GENDER_VALUES = ['male', 'female', 'other', 'prefer_not_to_say'] as const;
const SEXUAL_ORIENTATION_VALUES = [
  'heterosexual',
  'homosexual',
  'bisexual',
  'queer',
  'other',
  'prefer_not_to_say',
] as const;

/**
 * POST /onboarding/complete body (REQ-ONBD-001..005, REQ-BIRTH-001,
 * REQ-ONBD-01/02/03 Workflow). One call writes User's new columns,
 * UserOnboarding, BirthData, Interest, and Consent in one transaction.
 *
 * `name`/`gender` are forwarded to core-vedic's partner API (via
 * `IdentityService.bootstrap`) when `birth_time_known` is true — `name` is
 * NOT persisted on `User` (no `display_name`/`name` column exists in the
 * approved `users` ALTER; see docs/specs/planning/vedic-partner-architecture/2026-08-21-database.md).
 * `sexual_orientation` is stored on `User` as-is but never forwarded to the
 * partner API — `PartnerSexualOrientation` has no lossless mapping for it.
 * `birth_latitude`/`birth_longitude` are forwarded to core-vedic's
 * `/partner/charts` (it requires coordinates and does not geocode `birth_city`).
 */
export class CompleteOnboardingDto {
  @ApiProperty({
    example: 'Alice',
    description: 'Partner-API display name only — not persisted on User',
  })
  @IsString()
  @IsNotEmpty()
  name!: string;

  @ApiPropertyOptional({ enum: GENDER_VALUES })
  @IsOptional()
  @IsIn(GENDER_VALUES)
  gender?: string;

  @ApiPropertyOptional({ enum: SEXUAL_ORIENTATION_VALUES })
  @IsOptional()
  @IsIn(SEXUAL_ORIENTATION_VALUES)
  sexual_orientation?: string;

  @ApiPropertyOptional({
    enum: INTERPRETATION_STYLE_VALUES,
    example: 'beginner_friendly',
    description: 'Defaults to beginner_friendly when omitted',
  })
  @IsOptional()
  @IsIn(INTERPRETATION_STYLE_VALUES)
  preferred_interpretation_style?: string;

  @ApiPropertyOptional({
    enum: INTERPRETATION_LENGTH_VALUES,
    example: 'brief',
    description: 'Free tier is capped to brief regardless of what is sent',
  })
  @IsOptional()
  @IsIn(INTERPRETATION_LENGTH_VALUES)
  preferred_interpretation_length?: string;

  @ApiProperty({ example: 'career' })
  @IsString()
  @IsNotEmpty()
  selected_interest!: string;

  @ApiProperty({
    description:
      '"Có biết chắc giờ sinh không?" — branches access_mode per REQ-BIRTH-001',
  })
  @IsBoolean()
  birth_time_known!: boolean;

  @ApiProperty({ example: '1990-01-01' })
  @IsString()
  @IsNotEmpty()
  birth_date!: string;

  @ApiPropertyOptional({
    example: '10:30:00',
    description: 'Required only when birth_time_known=true',
  })
  @ValidateIf((dto: CompleteOnboardingDto) => dto.birth_time_known === true)
  @IsString()
  @IsNotEmpty()
  birth_time?: string;

  @ApiProperty({ example: 'Hanoi' })
  @IsString()
  @IsNotEmpty()
  birth_city!: string;

  @ApiProperty({ example: 'Asia/Ho_Chi_Minh' })
  @IsString()
  @IsValidTimezone()
  timezone!: string;

  // core-vedic's /partner/charts REQUIRES latitude/longitude — it does NOT
  // geocode from `birth_city`/`timezone` (confirmed against the live API:
  // VAL-001 "latitude must be a latitude ... longitude must be a longitude").
  // Only needed when a chart is created (birth_time_known=true).
  @ApiProperty({
    example: 21.0285,
    description:
      'Required when birth_time_known=true — core-vedic createChart needs coordinates',
  })
  @ValidateIf((dto: CompleteOnboardingDto) => dto.birth_time_known === true)
  @IsNumber()
  birth_latitude?: number;

  @ApiProperty({ example: 105.8542 })
  @ValidateIf((dto: CompleteOnboardingDto) => dto.birth_time_known === true)
  @IsNumber()
  birth_longitude?: number;

  @ApiProperty({
    description: 'Must be true — T&C acceptance is mandatory (REQ-ONBD-002)',
  })
  @IsIn([true])
  tos_accepted!: boolean;

  @ApiProperty({
    description:
      'Must be true — finance disclaimer acknowledgement is mandatory (REQ-ONBD-002)',
  })
  @IsIn([true])
  finance_disclaimer_shown!: boolean;
}
