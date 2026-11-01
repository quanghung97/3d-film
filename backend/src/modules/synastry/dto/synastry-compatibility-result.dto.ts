import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';

/**
 * Response DTOs mirroring the structured `result` returned by core-vedic's
 * `/partner/compatibility` (ashtaKoota + synastry) and the best-effort
 * `/partner/compatibility/dasha-timeline`. Shapes match the frontend demo's
 * `CompatibilityResult` / `DashaTimelineResult` (frontend_demo/src/types.ts) so
 * the UI can render without changes. These are OUTBOUND only — no validators.
 */

// ---- Ashta Koota (Guna Milan) ----
// 8 factors, summed out of 36: Varna(1) Vashya(2) Tara(3) Yoni(4)
// Graha Maitri(5) Gana(6) Bhakoot(7) Nadi(8).
export class KootaScoreDto {
  @ApiProperty({ example: 'Varna' })
  factor!: string;
  @ApiPropertyOptional({
    example: 'Varna',
    description: 'Stable factor identity used by mobile localization.',
  })
  vedicFactor?: string;
  @ApiPropertyOptional({
    example: 'Vai trò xã hội',
    description: 'Localized display label; canonical factor remains unchanged.',
  })
  factorLabel?: string;
  @ApiProperty({ example: 1 })
  score!: number;
  @ApiProperty({ example: 1 })
  maxScore!: number;
  @ApiProperty({ example: 'Same varna' })
  detail!: string;
  @ApiPropertyOptional({
    example: 'Cùng nhóm vai trò xã hội',
    description: 'Localized explanation; absent on saved legacy reports.',
  })
  detailLabel?: string;
}

export class AshtaKootaDto {
  @ApiProperty({ type: [KootaScoreDto] })
  scores!: KootaScoreDto[];
  @ApiProperty({ example: 28 })
  total!: number;
  /** Always 36. */
  @ApiProperty({ example: 36 })
  maxTotal!: number;
}

// ---- Partner info ----
export class CompatibilityBirthInfoDto {
  @ApiProperty({ example: '1992-04-18' })
  date!: string;
  @ApiProperty({ example: '07:30:00' })
  time!: string;
  @ApiProperty({ example: 'Hanoi' })
  place!: string;
  @ApiProperty({ example: 21.0285 })
  latitude!: number;
  @ApiProperty({ example: 105.8542 })
  longitude!: number;
  @ApiProperty({ example: 'Asia/Ho_Chi_Minh' })
  timezone!: string;
}

export class CompatibilityPartnerInfoDto {
  @ApiProperty({ type: CompatibilityBirthInfoDto })
  birthInfo!: CompatibilityBirthInfoDto;
  @ApiProperty({ example: 'Leo' })
  ascSign!: string;
}

// ---- Synastry facts ----
export class LagnaComparisonDto {
  @ApiProperty({ example: 'Leo' })
  signA!: string;
  @ApiProperty({ example: 'Scorpio' })
  signB!: string;
  @ApiProperty({ example: false })
  sameSign!: boolean;
  @ApiProperty({ example: 'friend' })
  lordRelationship!: 'same' | 'friend' | 'enemy' | 'neutral';
}

export class HouseOverlayEntryDto {
  @ApiProperty({ example: 'Mars' })
  planet!: string;
  @ApiProperty({ example: 'A' })
  ownerLabel!: 'A' | 'B';
  @ApiProperty({ example: 7 })
  houseInPartnerChart!: number;
}

export class CrossAspectFactDto {
  @ApiProperty({ example: 'Mars' })
  fromPlanet!: string;
  @ApiProperty({ example: 'A' })
  fromOwner!: 'A' | 'B';
  @ApiProperty({ example: 7 })
  toHouseInOtherChart!: number;
  @ApiProperty({ example: 'B' })
  toOwner!: 'A' | 'B';
  @ApiProperty({ example: 4 })
  houseCount!: number;
  @ApiProperty({ example: 'strong' })
  strength!: string;
}

export class TightConjunctionFactDto {
  @ApiProperty({ example: 'Venus' })
  planetA!: string;
  @ApiProperty({ example: 'Jupiter' })
  planetB!: string;
  @ApiProperty({ example: 'Taurus' })
  sign!: string;
  @ApiProperty({ example: 2.5 })
  orbDegrees!: number;
}

export class SynastryFactsDto {
  @ApiPropertyOptional({
    type: LagnaComparisonDto,
    description: 'Omitted from free previews to redact premium facts.',
  })
  lagnaComparison?: LagnaComparisonDto;
  @ApiProperty({ type: [HouseOverlayEntryDto] })
  houseOverlay!: HouseOverlayEntryDto[];
  @ApiProperty({ type: [CrossAspectFactDto] })
  crossAspects!: CrossAspectFactDto[];
  @ApiProperty({ type: [TightConjunctionFactDto] })
  tightConjunctions!: TightConjunctionFactDto[];
}

export class CompatibilityPresentationDto {
  @ApiProperty({ example: 'vi' })
  language!: string;
  @ApiProperty({ type: 'object', additionalProperties: { type: 'string' } })
  labels!: Record<string, string>;
  @ApiProperty({ type: 'object', additionalProperties: { type: 'string' } })
  planets!: Record<string, string>;
  @ApiProperty({ type: 'object', additionalProperties: { type: 'string' } })
  signs!: Record<string, string>;
  @ApiProperty({ type: 'object', additionalProperties: { type: 'string' } })
  lordRelationships!: Record<string, string>;
  @ApiProperty({ type: 'object', additionalProperties: { type: 'string' } })
  strengths!: Record<string, string>;
}

export class SynastryCompatibilityResultDto {
  @ApiProperty({ example: 'vedic' })
  mode!: string;
  @ApiProperty({ type: CompatibilityPartnerInfoDto })
  partnerA!: CompatibilityPartnerInfoDto;
  @ApiProperty({ type: CompatibilityPartnerInfoDto })
  partnerB!: CompatibilityPartnerInfoDto;
  @ApiProperty({ type: AshtaKootaDto })
  ashtaKoota!: AshtaKootaDto;
  @ApiProperty({ type: SynastryFactsDto })
  synastry!: SynastryFactsDto;
  @ApiPropertyOptional({
    type: CompatibilityPresentationDto,
    description: 'Localized display catalog; absent on saved legacy reports.',
  })
  presentation?: CompatibilityPresentationDto;
}

// ---- Dasha timeline ----
export class DashaTimelineEventDto {
  @ApiProperty({ example: 'aspect' })
  kind!: 'aspect' | 'station' | 'ingress' | 'nakshatra_change' | 'pada_change';
  @ApiProperty({ example: 'Mars' })
  planet!: string;
  @ApiProperty({ example: '2026-09-01T00:00:00Z' })
  occursAtUtc!: string;
  @ApiProperty({ example: 'Mars aspects ascendant' })
  detail!: string;
}

export class DashaTimelineSignalsDto {
  @ApiProperty({ example: 'supportive' })
  relationship!: string;
  @ApiProperty({ example: 'strong' })
  strength!: string;
  @ApiProperty({ example: 'D9' })
  varga!: string;
  @ApiPropertyOptional({ example: 3 })
  eventDensity?: number;
}

export class DashaTimelinePointDto {
  @ApiProperty({ example: '2026-01-01' })
  startDate!: string;
  @ApiProperty({ example: '2026-04-01' })
  endDate!: string;
  @ApiProperty({ example: '2026-02-15' })
  representativeDate!: string;
  @ApiProperty({ example: 'Mars' })
  mahaLordA!: string;
  @ApiProperty({ example: 'Rahu' })
  antarLordA!: string;
  @ApiProperty({ example: 'Jupiter' })
  pratyantarLordA!: string;
  @ApiProperty({ example: 'Venus' })
  mahaLordB!: string;
  @ApiProperty({ example: 'Saturn' })
  antarLordB!: string;
  @ApiProperty({ example: 'Mercury' })
  pratyantarLordB!: string;
  @ApiProperty({ example: 'supportive' })
  tag!: 'supportive' | 'neutral' | 'caution';
  @ApiProperty({ example: 72 })
  score!: number;
  @ApiPropertyOptional({
    type: String,
    nullable: true,
    description:
      'Localized explanation from core-vedic; may be absent on saved legacy reports.',
  })
  meaning?: string | null;
  @ApiProperty({ type: DashaTimelineSignalsDto })
  signals!: DashaTimelineSignalsDto;
  @ApiPropertyOptional({ type: [DashaTimelineEventDto] })
  events?: DashaTimelineEventDto[];
}

export class DashaTimelineResultDto {
  @ApiProperty({ example: '3y' })
  windowPreset!: '1y' | '3y' | '7y';
  @ApiProperty({ example: 'month' })
  granularity!: 'year' | 'month';
  @ApiProperty({ example: '2026-08-22' })
  anchorDate!: string;
  @ApiProperty({ example: '2026-01-01' })
  from!: string;
  @ApiProperty({ example: '2028-12-31' })
  to!: string;
  @ApiProperty({ type: [DashaTimelinePointDto] })
  points!: DashaTimelinePointDto[];
  @ApiPropertyOptional({ example: 0 })
  mergedCount?: number;
}
