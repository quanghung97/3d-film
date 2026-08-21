/** Mirrors the partner REST `PersonGender` enum (backend/docs/vedic-partner-rest-api.md §3). */
export type PartnerGender = 'male' | 'female' | 'other';

/** Mirrors the partner REST `SexualOrientation` enum — only accepted when
 *  `gender` is `'other'` (backend/docs/vedic-partner-rest-api.md §3). */
export type PartnerSexualOrientation =
  | 'gay'
  | 'lesbian'
  | 'bisexual'
  | 'pansexual'
  | 'asexual'
  | 'other';

/** POST /partner/customers body — find-or-create, scoped to the calling key. */
export interface FindOrCreateCustomerDto {
  name: string;
  gender?: PartnerGender;
  sexualOrientation?: PartnerSexualOrientation;
}

/** POST /partner/charts body — computes and persists a chart for a customer. */
export interface CreateChartDto {
  customerId: string;
  date: string;
  time: string;
  place: string;
  latitude?: number;
  longitude?: number;
  timezone?: string;
  gender: PartnerGender;
  sexualOrientation?: PartnerSexualOrientation;
  mode?: 'vedic' | 'western';
}

/** POST /partner/charts response. */
export interface CreateChartResult {
  id: string;
  result: unknown;
}

/** Reference to an already-persisted chart, used by createCompatibility. */
export interface PartnerChartRef {
  chartId: string;
}

/** POST /partner/compatibility body — computes and persists a pairing. */
export interface CreateCompatibilityDto {
  customerId: string;
  partnerA: PartnerChartRef;
  partnerB: PartnerChartRef;
  mode?: 'vedic' | 'western';
}

/** POST /partner/compatibility response. */
export interface CreateCompatibilityResult {
  compatibilityId: string;
  result: unknown;
}
