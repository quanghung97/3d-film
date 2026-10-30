import type { PartnerGender } from '../../vedic/interfaces';

/**
 * Input to `CustomerChartResolverService.updateBirthTime` — called by
 * `rectification` (Task 4) on apply/swap. Re-creates the chart with the
 * rectified time. Coordinates are read from the persisted `BirthData`, not
 * supplied here, since core-vedic requires them and does no geocoding.
 */
export interface UpdateBirthTimeInput {
  birthTime: string; // HH:MM:SS — the newly rectified time
  gender: PartnerGender;
  /** Preserve the user's selected chart system during re-generation. */
  mode: 'vedic' | 'western';
}
