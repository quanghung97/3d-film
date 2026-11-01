import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { SynastryTurn } from '../entities/synastry-turn.entity';
import {
  SynastryAstrologyMode,
  SynastryContentAccess,
  SynastryDashaWindowPreset,
  SynastryRelationshipIntent,
  SynastryTurnStatus,
} from '../enums';
import {
  SynastryCompatibilityResultDto,
  DashaTimelineResultDto,
} from './synastry-compatibility-result.dto';

function normalizeDashaTimeline(value: unknown): DashaTimelineResultDto {
  const timeline = value as Record<string, unknown>;
  const points = Array.isArray(timeline.points)
    ? timeline.points.map((point) => {
        if (!point || typeof point !== 'object') return point;
        const pointRecord = point as Record<string, unknown>;
        const rawSignals = pointRecord.signals;
        if (!rawSignals || typeof rawSignals !== 'object') return point;

        const signals = {
          ...(rawSignals as Record<string, unknown>),
        };
        for (const key of ['relationship', 'strength', 'varga']) {
          if (key in signals) signals[key] = String(signals[key]);
        }
        return { ...pointRecord, signals };
      })
    : timeline.points;

  return { ...timeline, points } as DashaTimelineResultDto;
}

/**
 * Turn representation. Sealed and locked projections redact protected
 * reading fields; opening the envelope reveals the complete reading.
 * `contentLocked` preserves the historical seal/open state, which is restored
 * when entitlement returns.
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

  @ApiProperty({
    enum: SynastryTurnStatus,
    description: 'Persisted lifecycle; clients reject unknown values.',
  })
  status!: SynastryTurnStatus;

  @ApiProperty({
    description: 'Completed generation milestone: 0, 45, 90 or 100 percent.',
  })
  progressPercent!: number;

  @ApiPropertyOptional({
    enum: SynastryContentAccess,
    description:
      'Authorization projection. Missing is safe before an answer; clients fail closed for an unknown non-null value.',
  })
  contentAccess?: SynastryContentAccess;

  @ApiPropertyOptional({
    description: 'Null until answered; hidden when sealed/locked.',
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
   * Redacted in sealed and subscription-locked projections.
   */
  @ApiPropertyOptional({ type: SynastryCompatibilityResultDto })
  result?: SynastryCompatibilityResultDto;

  /** Best-effort dasha timeline between the two charts. */
  @ApiPropertyOptional({ type: DashaTimelineResultDto })
  dashaTimeline?: DashaTimelineResultDto;

  static fromEntity(
    t: Pick<
      SynastryTurn,
      | 'id'
      | 'profileId'
      | 'relationshipIntent'
      | 'astrologyMode'
      | 'dashaWindowPreset'
      | 'status'
      | 'progressPercent'
      | 'answeredAt'
      | 'envelopeOpenedAt'
      | 'createdAt'
      | 'contentLocked'
      | 'resultText'
      | 'result'
      | 'dashaTimeline'
    >,
    opts?: { hideResultText?: boolean; preview?: boolean },
  ): SynastryTurnDto {
    const d = new SynastryTurnDto();
    d.id = t.id;
    d.profileId = t.profileId;
    d.relationshipIntent = t.relationshipIntent;
    d.astrologyMode = t.astrologyMode;
    d.dashaWindowPreset = t.dashaWindowPreset;
    d.status = t.status;
    d.progressPercent = [
      SynastryTurnStatus.ANSWERED_SEALED,
      SynastryTurnStatus.ANSWERED_OPENED,
      SynastryTurnStatus.ANSWERED_LOCKED,
    ].includes(t.status)
      ? 100
      : (t.progressPercent ?? 0);
    d.answeredAt = t.answeredAt;
    d.envelopeOpenedAt = t.envelopeOpenedAt;
    d.createdAt = t.createdAt;
    const locked =
      t.contentLocked || t.status === SynastryTurnStatus.ANSWERED_LOCKED;
    const sealed = t.status === SynastryTurnStatus.ANSWERED_SEALED;
    const hideContent = opts?.hideResultText || locked || sealed;
    if (locked) {
      d.contentAccess = SynastryContentAccess.LOCKED;
    } else if (sealed) {
      d.contentAccess = SynastryContentAccess.SEALED;
    } else if (t.status === SynastryTurnStatus.ANSWERED_OPENED) {
      d.contentAccess = SynastryContentAccess.FULL;
    }
    if (!hideContent && opts?.preview) {
      d.contentAccess = SynastryContentAccess.PREVIEW;
      const result = t.result as SynastryCompatibilityResultDto | undefined;
      if (result?.ashtaKoota?.scores) {
        // Canonical identities, never translated labels or Markdown offsets.
        const factors = ['Varna', 'Vashya', 'Tara', 'Yoni'];
        const scores = factors.flatMap((factor) => {
          const score = result.ashtaKoota.scores.find(
            (item) => (item.vedicFactor ?? item.factor) === factor,
          );
          return score ? [score] : [];
        });
        d.result = {
          mode: result.mode,
          partnerA: result.partnerA,
          partnerB: result.partnerB,
          ashtaKoota: { ...result.ashtaKoota, scores },
          // Preserve the existing client shape without delivering premium facts.
          synastry: {
            houseOverlay: [],
            crossAspects: [],
            tightConjunctions: [],
          },
          presentation: result.presentation,
        } as SynastryCompatibilityResultDto;
      }
      return d;
    }
    if (t.resultText && !hideContent) {
      d.resultText = t.resultText;
    }
    if (!hideContent) {
      d.result = t.result
        ? (t.result as SynastryCompatibilityResultDto)
        : undefined;
      d.dashaTimeline = t.dashaTimeline
        ? normalizeDashaTimeline(t.dashaTimeline)
        : undefined;
    }
    return d;
  }
}
