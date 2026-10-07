import { ApiProperty } from '@nestjs/swagger';
import { InterpretationDomain, TimeScope, LifeMapMode } from '../enums';
import {
  InterpretationLength,
  InterpretationStyle,
} from '@/modules/onboarding/enums';

/** Plain response DTO — returns the (decrypted) cached interpretation content. */
export class InterpretationDto {
  @ApiProperty({ example: 'health' })
  domain!: InterpretationDomain;

  /** all_time when both request axes are omitted; scoped values remain unchanged. */
  @ApiProperty({ enum: TimeScope, example: 'all_time' })
  timeScope!: TimeScope;

  /** All-time: generation day in UTC, not a horizon or cache lookup date. */
  @ApiProperty({ example: '2026-08-22' })
  scopeDate!: string;

  @ApiProperty({ enum: LifeMapMode })
  mode!: LifeMapMode;

  @ApiProperty({ enum: InterpretationStyle, example: 'beginner_friendly' })
  interpretationStyle!: InterpretationStyle;

  @ApiProperty({ enum: InterpretationLength, example: 'brief' })
  interpretationLength!: InterpretationLength;

  /** Decrypted interpretation text. */
  @ApiProperty({ example: 'Your chart shows...' })
  content!: string;

  @ApiProperty({ example: '2026-08-22T10:00:00.000Z' })
  generatedAt!: string;

  static fromEntity(entity: {
    domain: InterpretationDomain;
    timeScope: TimeScope;
    scopeDate: Date;
    mode: LifeMapMode;
    interpretationStyle: InterpretationStyle;
    interpretationLength: InterpretationLength;
    content: string;
    generatedAt: Date;
  }): InterpretationDto {
    const dto = new InterpretationDto();
    dto.domain = entity.domain;
    dto.timeScope = entity.timeScope;
    dto.scopeDate = entity.scopeDate.toISOString().slice(0, 10);
    dto.mode = entity.mode;
    dto.interpretationStyle = entity.interpretationStyle;
    dto.interpretationLength = entity.interpretationLength;
    dto.content = entity.content;
    dto.generatedAt = entity.generatedAt.toISOString();
    return dto;
  }
}
