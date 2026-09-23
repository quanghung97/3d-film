import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { SynastryTurn } from '../entities/synastry-turn.entity';
import {
  SynastryAstrologyMode,
  SynastryDashaWindowPreset,
  SynastryRelationshipIntent,
  SynastryTurnStatus,
} from '../enums';
import { SYNASTRY_TEASER_MAX } from '../constants';
import {
  SynastryCompatibilityResultDto,
  DashaTimelineResultDto,
} from './synastry-compatibility-result.dto';

/**
 * Turn representation. When `teaser` is true (free tier opening a sealed result)
 * `resultText` is truncated to a preview — the full text is paid-only. When
 * `hideResultText` is true (sealed/locked turn in a list) the answer is omitted
 * entirely — revealing is what `openTurn` does.
 */
export class SynastryTurnDto {
  @ApiProperty()
  id!: string;

  @ApiProperty()
  profileId!: string;

  @ApiProperty()
  @ApiProperty({ enum: SynastryRelationshipIntent })
  relationshipIntent!: SynastryRelationshipIntent;

  @ApiProperty({ enum: SynastryAstrologyMode })
  astrologyMode!: SynastryAstrologyMode;

  @ApiProperty({ enum: SynastryDashaWindowPreset })
  dashaWindowPreset!: SynastryDashaWindowPreset;

  @ApiProperty({ enum: SynastryTurnStatus })
  status!: SynastryTurnStatus;

  @ApiPropertyOptional({
    description:
      'Null until answered; truncated for free teaser; hidden when sealed/locked.',
  })
  resultText?: string;

  @ApiPropertyOptional()
  answeredAt?: Date;

  @ApiProperty()
  createdAt!: Date;

  /**
   * Structured compatibility result (ashtaKoota + synastry) from core-vedic.
   * NOT a secret — always returned (unlike the encrypted `resultText`).
   */
  @ApiPropertyOptional({ type: SynastryCompatibilityResultDto })
  result?: SynastryCompatibilityResultDto;

  /** Best-effort dasha timeline between the two charts. */
  @ApiPropertyOptional({ type: DashaTimelineResultDto })
  dashaTimeline?: DashaTimelineResultDto;

  static fromEntity(
    t: SynastryTurn,
    opts?: { teaser?: boolean; hideResultText?: boolean },
  ): SynastryTurnDto {
    const d = new SynastryTurnDto();
    d.id = t.id;
    d.profileId = t.profileId;
    d.relationshipIntent = t.relationshipIntent;
    d.astrologyMode = t.astrologyMode;
    d.dashaWindowPreset = t.dashaWindowPreset;
    d.status = t.status;
    d.answeredAt = t.answeredAt;
    d.createdAt = t.createdAt;
    if (t.resultText && !opts?.hideResultText) {
      const text = t.resultText;
      d.resultText = opts?.teaser
        ? text.length > SYNASTRY_TEASER_MAX
          ? text.slice(0, SYNASTRY_TEASER_MAX) + '…'
          : text
        : text;
    }
    // Scores are not secret — pass through as-is (cast; jsonb stored verbatim).
    d.result = t.result
      ? (t.result as SynastryCompatibilityResultDto)
      : undefined;
    d.dashaTimeline = t.dashaTimeline
      ? (t.dashaTimeline as DashaTimelineResultDto)
      : undefined;
    return d;
  }
}
