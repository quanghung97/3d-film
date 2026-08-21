import type {
  PartnerGender,
  PartnerSexualOrientation,
} from '../../vedic/interfaces';

/**
 * Input to `CustomerChartResolverService.updateBirthTime` — called by
 * `rectification` (Task 4) on apply/swap. Re-creates the chart with the
 * rectified time; `gender`/coordinates are required again for the same
 * reason as `BootstrapBirthInput` — `BirthData` does not persist them.
 */
export interface UpdateBirthTimeInput {
  birthTime: string; // HH:MM:SS — the newly rectified time
  gender: PartnerGender;
  sexualOrientation?: PartnerSexualOrientation;
  latitude?: number;
  longitude?: number;
}
