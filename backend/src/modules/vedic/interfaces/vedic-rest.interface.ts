import type { PartnerChartResult } from './partner-chart-result.interface';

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
  /** Required so the partner never falls back to its default Vedic mode. */
  mode: 'vedic' | 'western';
}

/** POST /partner/charts and GET /partner/charts/:id response. */
export interface CreateChartResult {
  id: string;
  result: PartnerChartResult;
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
  /** Locale for display labels; canonical factors and calculation stay stable. */
  language?: string;
}

/** POST /partner/compatibility response. */
export interface CreateCompatibilityResult {
  compatibilityId: string;
  /** Core persists inline B once; older responses can omit the chart ID. */
  partnerBChartId?: string;
  result: unknown;
}

/** One dasha period in a synastry dasha-timeline (between two charts). */
export interface DashaTimelineEvent {
  kind: 'aspect' | 'station' | 'ingress' | 'nakshatra_change' | 'pada_change';
  planet: string;
  occursAtUtc: string;
  detail: string;
}

/** One point on the merged A/B dasha timeline. */
export interface DashaTimelinePoint {
  startDate: string;
  endDate: string;
  representativeDate: string;
  mahaLordA: string;
  antarLordA: string;
  pratyantarLordA: string;
  mahaLordB: string;
  antarLordB: string;
  pratyantarLordB: string;
  tag: 'supportive' | 'neutral' | 'caution';
  score: number;
  /** Localized explanation; older engine responses and saved reports may omit it. */
  meaning?: string | null;
  signals: {
    relationship: string;
    strength: string;
    varga: string;
    eventDensity?: number;
  };
  events?: DashaTimelineEvent[];
}

/** POST /partner/compatibility/dasha-timeline response. */
export interface DashaTimelineResult {
  windowPreset: '1y' | '3y' | '7y';
  granularity: 'year' | 'month';
  anchorDate: string;
  from: string;
  to: string;
  points: DashaTimelinePoint[];
  mergedCount?: number;
}

/** POST /partner/compatibility/dasha-timeline body. */
export interface GetDashaTimelineDto {
  partnerAChartId: string;
  partnerBChartId: string;
  mode?: 'vedic' | 'western';
  language?: string;
  windowPreset: '1y' | '3y' | '7y';
  anchorDate?: string;
}

/**
 * GET /partner/panchanga/events query. `from`/`to` are ISO8601, `timezone` an
 * IANA tz. `timezone`/`page`/`limit` are filled in by the client wrapper; callers
 * only need `from`/`to` plus any optional filters. A 14-day window (the cap used
 * by our callers) can never exceed the server's 180-day `VAL-005` limit, so the
 * wrapper never special-cases it. `mode` selects the reader vocabulary the
 * partner projects; absent means `vedic`.
 */
export interface PanchangaEventsQuery {
  from: string;
  to: string;
  timezone?: string;
  mode?: 'vedic' | 'western';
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
  mode?: 'vedic' | 'western';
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
 *
 * Mode-split: the partner populates the requested mode's fields and leaves the
 * other mode's fields **absent**, so `nakshatra`/`nakshatraLord`/`pada` are
 * optional (vedic mode only) and the `lunarMansion`/`mansionLord`/
 * `mansionQuarter` trio is western mode only. `sign` and `longitude` are
 * mode-invariant.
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
  nakshatra?: string;
  nakshatraLord?: string;
  pada?: number;
  lunarMansion?: string;
  mansionLord?: string;
  mansionQuarter?: number;
  /** Optional editorial headline supplied with this transit event. */
  title?: string;
  /** Optional Markdown explanation supplied with this transit event. */
  description?: string;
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
  /** Optional Markdown explanation supplied with this transit aspect. */
  description?: string;
}
