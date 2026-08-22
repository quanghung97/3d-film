import {
  IsIn,
  IsNotEmpty,
  IsNumber,
  IsOptional,
  IsString,
  ValidateIf,
  ValidateNested,
} from 'class-validator';
import { Type } from 'class-transformer';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';

/** `estimatedWindow` shape for Case B (docs/srs/04-features/F03-rectification.md). */
export class TimeWindowDto {
  @ApiProperty({ example: '20:00', description: 'HH:MM local' })
  @IsString()
  @IsNotEmpty()
  start!: string;

  @ApiProperty({ example: '22:00', description: 'HH:MM local' })
  @IsString()
  @IsNotEmpty()
  end!: string;
}

/**
 * POST /rectification/sessions body — reused for every turn of the Q&A
 * conversation (see the module's design note). Absence of `sessionId` marks
 * the first turn; `message` is then required on every follow-up turn.
 * `date`/`place`/`timezone`/`gender`/`sexualOrientation`/`customerId` are
 * NOT accepted from the client — the service resolves them from
 * `identity`/`users` (onboarding already collected them).
 *
 * core-vedic's `rectifyBirthTime` gRPC REQUIRES latitude/longitude (it does
 * not geocode from `place`/`timezone`). A user who knew their time at
 * onboarding already has them persisted on `BirthData`; a `journal`-mode user
 * rectifying for the first time must supply them here (first turn only).
 */
export class RectifyTurnDto {
  @ApiPropertyOptional({
    description:
      'Our RectificationSession.id from a prior turn — absent means first turn',
  })
  @IsOptional()
  @IsString()
  @IsNotEmpty()
  sessionId?: string;

  @ApiPropertyOptional({
    description: "Client's answer — required when sessionId is present",
  })
  @ValidateIf((dto: RectifyTurnDto) => !!dto.sessionId)
  @IsString()
  @IsNotEmpty()
  message?: string;

  @ApiPropertyOptional({
    example: '21:30:00',
    description: 'Case A — known but unverified birth time (first turn only)',
  })
  @IsOptional()
  @IsString()
  knownTime?: string;

  @ApiPropertyOptional({
    type: TimeWindowDto,
    description: 'Case B — estimated window (first turn only)',
  })
  @IsOptional()
  @ValidateNested()
  @Type(() => TimeWindowDto)
  estimatedWindow?: TimeWindowDto;

  @ApiPropertyOptional({
    example: 21.0285,
    description:
      'Required on a first turn when BirthData has no coordinates yet (e.g. a journal-mode user rectifying for the first time). Ignored on follow-up turns.',
  })
  @IsOptional()
  @IsNumber()
  birth_latitude?: number;

  @ApiPropertyOptional({
    example: 105.8542,
    description:
      'Required on a first turn when BirthData has no coordinates yet. Ignored on follow-up turns.',
  })
  @IsOptional()
  @IsNumber()
  birth_longitude?: number;

  @ApiPropertyOptional({ enum: ['vedic', 'western'] })
  @IsOptional()
  @IsIn(['vedic', 'western'])
  mode?: string;

  @ApiPropertyOptional({ example: 'vi' })
  @IsOptional()
  @IsString()
  language?: string;
}
