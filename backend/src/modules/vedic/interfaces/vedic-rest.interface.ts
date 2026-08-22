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

/**
 * Inline birth data for a partner — accepted as an alternative to
 * `PartnerChartRef` for `partnerB` (Wave-2 synastry). partnerA keeps the
 * persisted-chart shape only (F11). The two are mutually exclusive per partner
 * on the core-vedic side, so a caller picks one form or the other.
 *
 * Field names match the core-vedic `partnerB` inline contract (date/time/place
 * + lat/long), verified against the live dev server — NOT the SDK/gRPC birth
 * shape or the REST `CreateChartDto`. `latitude`/`longitude` are REQUIRED by
 * core-vedic (a 400 "Invalid data" is returned without them), so synastry must
 * store and forward coordinates from the saved profile.
 */
export interface PartnerBirthData {
  date: string;
  time?: string;
  place: string;
  latitude: number;
  longitude: number;
  timezone?: string;
  gender: PartnerGender;
  sexualOrientation?: PartnerSexualOrientation;
}

/** POST /partner/compatibility body — computes and persists a pairing. */
export interface CreateCompatibilityDto {
  customerId: string;
  partnerA: PartnerChartRef;
  partnerB: PartnerChartRef | PartnerBirthData;
  mode?: 'vedic' | 'western';
}

/** POST /partner/compatibility response. */
export interface CreateCompatibilityResult {
  compatibilityId: string;
  result: unknown;
}

/**
 * GET /partner/panchanga/events query. `from`/`to` are ISO8601, `timezone` an
 * IANA tz. `timezone`/`page`/`limit` are filled in by the client wrapper; callers
 * only need `from`/`to` plus any optional filters. A 14-day window (the cap used
 * by our callers) can never exceed the server's 180-day `VAL-005` limit, so the
 * wrapper never special-cases it.
 */
export interface PanchangaEventsQuery {
  from: string;
  to: string;
  timezone?: string;
  planets?: string[];
  excludePlanets?: string[];
  eventTypes?: string[];
  page?: number;
  limit?: number;
}

/** GET /partner/panchanga/aspects query — same as events plus aspect filters. */
export interface PanchangaAspectsQuery {
  from: string;
  to: string;
  timezone?: string;
  aspectingPlanets?: string[];
  aspectedPlanets?: string[];
  aspectTypes?: string[];
  page?: number;
  limit?: number;
}

/**
 * One transiting planet's Gochara event, as returned in the
 * `GET /partner/panchanga/events` response `data[]` (verified against the live
 * dev server — the envelope is `{ data, meta }`, not `{ transits }`).
 */
export interface PanchangaEvent {
  id: string;
  planet: string;
  eventType: string;
  occursAtUtc: string;
  occursAtLocal: string;
  timezone: string;
  from: string;
  to: string;
  longitude: number;
  sign: string;
  nakshatra: string;
  nakshatraLord: string;
  pada: number;
}

/**
 * One transit-transit Parashara Drishti aspect active in the window, as
 * returned in the `GET /partner/panchanga/aspects` response `data[]` (verified
 * against the live dev server).
 */
export interface PanchangaAspect {
  pairKey: string;
  aspectingPlanet: string;
  aspectedPlanet: string;
  aspectType: string;
  aspectHouse: number;
  entryAtUtc: string;
  entryAtLocal: string;
  exactAtUtc: string;
  exactAtLocal: string;
  exitAtUtc: string;
  exitAtLocal: string;
  timezone: string;
  orb: number;
  aspectingRetrograde: boolean;
  aspectedRetrograde: boolean;
  aspectingSign: string;
  aspectedSign: string;
}
