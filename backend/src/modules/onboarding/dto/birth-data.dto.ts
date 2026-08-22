import { ApiPropertyOptional } from '@nestjs/swagger';

/**
 * Birth-data snapshot returned to the caller after onboarding completes. The
 * `chartResult` blob is the full native chart from core-vedic's
 * `createChart` (mirrors `SynastryTurn.result`) — NOT a secret, but large, so
 * it is only included when an endpoint explicitly chooses to surface it.
 */
export class BirthDataDto {
  @ApiPropertyOptional()
  birthDate?: string;

  @ApiPropertyOptional()
  birthTime?: string;

  @ApiPropertyOptional()
  birthCity?: string;

  @ApiPropertyOptional()
  timezone?: string;

  @ApiPropertyOptional()
  timeVerified?: boolean;

  @ApiPropertyOptional()
  chartId?: string;

  @ApiPropertyOptional()
  customerId?: string;

  /** Full native chart from core-vedic (planets/houses/nakshatras/dashas). */
  @ApiPropertyOptional()
  chartResult?: unknown;
}
