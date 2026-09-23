import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { SynastryTurn } from '../entities/synastry-turn.entity';
import {
  SynastryAstrologyMode,
  SynastryContentAccess,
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
 * Turn representation. When `teaser` is true (Free opening a sealed result),
 * `resultText` is truncated to a preview and structured fields are redacted.
 * Sealed, Free, and locked projections redact structured data; revealing is
 * what `openTurn` does. `contentLocked` preserves the historical seal/open
 * state, which is restored when entitlement returns.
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

  @ApiPropertyOptional({ enum: SynastryContentAccess })
  contentAccess?: SynastryContentAccess;

  @ApiPropertyOptional({
    description:
     'Null until answered; truncated for Free teaser; hidden when sealed/locked.',
  })
  resultText?: string;

  @ApiPropertyOptional()
  answeredAt?: Date;

  @ApiPropertyOptional()
  envelopeOpenedAt?: Date;

  @ApiProperty()
  createdAt!: Date;

  /**
   * Structured compatibility result (ashtaKoota + synastry) from core-vedic.
   * Redacted in sealed, Free-teaser, and subscription-locked projections.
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
    d.envelopeOpenedAt = t.envelopeOpenedAt;
    d.createdAt = t.createdAt;
    const locked =
      t.contentLocked || t.status === SynastryTurnStatus.ANSWERED_LOCKED;
    const sealed = t.status === SynastryTurnStatus.ANSWERED_SEALED;
    const hideContent = opts?.hideResultText || locked || sealed;
    if (locked) {
      d.contentAccess = SynastryContentAccess.LOCKED;
    } else if (opts?.teaser) {
      d.contentAccess = SynastryContentAccess.TEASER;
    } else if (sealed) {
      d.contentAccess = SynastryContentAccess.SEALED;
    } else if (t.status === SynastryTurnStatus.ANSWERED_OPENED) {
      d.contentAccess = SynastryContentAccess.FULL;
    }
    if (t.resultText && !hideContent) {
      const text = t.resultText;
      d.resultText = opts?.teaser
        ? text.length > SYNASTRY_TEASER_MAX
          ? text.slice(0, SYNASTRY_TEASER_MAX) + '…'
          : text
        : text;
    }
    if (!hideContent && !opts?.teaser) {
      d.result = t.result
        ? (t.result as SynastryCompatibilityResultDto)
        : undefined;
      d.dashaTimeline = t.dashaTimeline
        ? (t.dashaTimeline as DashaTimelineResultDto)
        : undefined;
    }
    return d;
  }
}
