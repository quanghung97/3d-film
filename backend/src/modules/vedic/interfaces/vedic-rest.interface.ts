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
 * Field names mirror the SDK/gRPC birth shape (birthDate/birthTime/birthCity),
 * not the REST `CreateChartDto` (date/time/place), so synastry can forward
 * `partnerB` straight into the narrative/compute path.
 */
export interface PartnerBirthData {
  birthDate: string;
  birthTime?: string;
  birthCity: string;
  timezone: string;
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
 * Thin mirror of the SDK `PlanetTransitFact` — one transiting planet's daily
 * Gochara position. Mirrors the documented fields only (no over-modeling).
 */
export interface PanchangaEvent {
  planet: string;
  sign: string;
  degree: string;
  nakshatra: string;
  nakshatraLord: string;
  houseFromLagna: number;
  houseType: string;
  retrograde: boolean;
}

/**
 * Thin mirror of the SDK `TransitAspectFact` — one transit-transit Parashara
 * Drishti aspect active on a day. Mirrors the documented fields only.
 */
export interface PanchangaAspect {
  planetA: string;
  planetB: string;
  phase: string;
  orb: number;
  strength: string;
}
