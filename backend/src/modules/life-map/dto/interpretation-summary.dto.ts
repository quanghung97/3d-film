import { ApiProperty } from '@nestjs/swagger';
import { InterpretationDomain, TimeScope, LifeMapMode } from '../enums';

/**
 * Lightweight list-view of an INTERPRETATION — deliberately omits `content`
 * (which is large and encrypted at rest) so `GET /interpretations/history`
 * stays cheap. Fetch the full row via `GET /interpretations` by key.
 */
export class InterpretationSummaryDto {
  @ApiProperty() id!: string;

  @ApiProperty({ enum: InterpretationDomain })
  domain!: InterpretationDomain;

  @ApiProperty({ enum: TimeScope })
  timeScope!: TimeScope;

  @ApiProperty({ example: '2026-08-22' })
  scopeDate!: string;

  @ApiProperty({ enum: LifeMapMode })
  mode!: LifeMapMode;

  @ApiProperty({ example: 'beginner_friendly' })
  interpretationStyle!: string;

  @ApiProperty({ example: 'brief' })
  interpretationLength!: string;

  @ApiProperty({ example: '2026-08-22T10:00:00.000Z' })
  generatedAt!: string;

  @ApiProperty() createdAt!: string;

  @ApiProperty() updatedAt!: string;

  static fromEntity(e: {
    id: string;
    domain: InterpretationDomain;
    timeScope: TimeScope;
    scopeDate: Date;
    mode: LifeMapMode;
    interpretationStyle: string;
    interpretationLength: string;
    generatedAt: Date;
    createdAt: Date;
    updatedAt: Date;
  }): InterpretationSummaryDto {
    const dto = new InterpretationSummaryDto();
    dto.id = e.id;
    dto.domain = e.domain;
    dto.timeScope = e.timeScope;
    dto.scopeDate = e.scopeDate.toISOString().slice(0, 10);
    dto.mode = e.mode;
    dto.interpretationStyle = e.interpretationStyle;
    dto.interpretationLength = e.interpretationLength;
    dto.generatedAt = e.generatedAt.toISOString();
    dto.createdAt = e.createdAt.toISOString();
    dto.updatedAt = e.updatedAt.toISOString();
    return dto;
  }
}
