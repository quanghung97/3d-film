import { ApiProperty } from '@nestjs/swagger';
import { InterpretationDomain, TimeScope } from '../enums';

/** Plain response DTO — returns the (decrypted) cached interpretation content. */
export class InterpretationDto {
  @ApiProperty({ example: 'health' })
  domain!: InterpretationDomain;

  @ApiProperty({ example: 'week' })
  timeScope!: TimeScope;

  @ApiProperty({ example: '2026-08-22' })
  scopeDate!: string;

  @ApiProperty({ example: 'beginner_friendly' })
  interpretationStyle!: string;

  @ApiProperty({ example: 'brief' })
  interpretationLength!: string;

  /** Decrypted interpretation text. */
  @ApiProperty({ example: 'Your chart shows...' })
  content!: string;

  @ApiProperty({ example: '2026-08-22T10:00:00.000Z' })
  generatedAt!: string;

  static fromEntity(entity: {
    domain: InterpretationDomain;
    timeScope: TimeScope;
    scopeDate: Date;
    interpretationStyle: string;
    interpretationLength: string;
    content: string;
    generatedAt: Date;
  }): InterpretationDto {
    const dto = new InterpretationDto();
    dto.domain = entity.domain;
    dto.timeScope = entity.timeScope;
    dto.scopeDate = entity.scopeDate.toISOString().slice(0, 10);
    dto.interpretationStyle = entity.interpretationStyle;
    dto.interpretationLength = entity.interpretationLength;
    dto.content = entity.content;
    dto.generatedAt = entity.generatedAt.toISOString();
    return dto;
  }
}
