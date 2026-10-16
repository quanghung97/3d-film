import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';
import type { Language } from '@common/enums';
import type { PartnerChartResult } from '../../vedic/interfaces';

/**
 * BIRTH_DATA — the caller's own 1:1 chart-bearing birth record. Owned by
 * exactly one of a User (`ownerUserId`) or, once a future feature needs it
 * (F11 Synastry), a Profile (`ownerProfileId`) — never both, never neither
 * (XOR). `ownerProfileId` is declared now (per
 * docs/specs/planning/vedic-partner-architecture/2026-08-21-database.md
 * Migration Plan item 1) but unused until that future feature — no
 * `profiles` table exists yet.
 *
 * `customerId`/`chartId` cache core-vedic's partner-REST ids, resolved and
 * self-healed by `CustomerChartResolverService`.
 */
export class BirthData extends BaseEntity {
  ownerUserId?: string;
  ownerProfileId?: string;
  birthDate?: string; // YYYY-MM-DD
  birthTime?: string; // HH:MM:SS — unknown when the user doesn't know their birth time
  birthCity?: string;
  timezone?: string;
  // core-vedic's /partner/charts AND its rectifyBirthTime gRPC both REQUIRE
  // latitude/longitude (it does not geocode from birthCity/timezone — confirmed
  // by live integration). These are persisted here so every downstream partner
  // call (createChart on bootstrap/apply, rectifyBirthTime on a rectify turn)
  // has them without re-collecting from the client. Nullable: a user who
  // doesn't know their birth time won't have coordinates until rectification.
  latitude?: number;
  longitude?: number;
  timeVerified: boolean = false;
  customerId?: string;
  chartId?: string;
  /**
   * The complete partner chart, including bilingual signatures and evidence,
   * returned by creation or explicit sync. Persisted as one JSONB snapshot
   * (mirrors `SynastryTurn.result`). NOT a secret
   * — unlike the sealed narrative text — but a large blob, so it's only read
   * back when an endpoint explicitly chooses to surface it.
   */
  chartResult?: PartnerChartResult;
  /** Null on legacy snapshots, which refresh on their next chart read. */
  chartResultExpiresAt?: Date;
  /** Account language retained for period meanings; null legacy labels refresh. */
  chartResultLanguage?: Language;
}

export const birthDataSchema = new EntitySchema<BirthData, BaseEntity>({
  class: BirthData,
  extends: baseEntitySchema,
  tableName: 'birth_data',
  uniques: [
    { properties: ['ownerUserId'], name: 'birth_data_owner_user_id_unique' },
  ],
  properties: {
    ownerUserId: { type: 'uuid', fieldName: 'owner_user_id', nullable: true },
    ownerProfileId: {
      type: 'uuid',
      fieldName: 'owner_profile_id',
      nullable: true,
    },
    birthDate: { type: 'date', fieldName: 'birth_date', nullable: true },
    birthTime: { type: 'time', fieldName: 'birth_time', nullable: true },
    birthCity: { type: 'text', fieldName: 'birth_city', nullable: true },
    timezone: { type: 'string', nullable: true },
    latitude: { type: 'float', fieldName: 'latitude', nullable: true },
    longitude: { type: 'float', fieldName: 'longitude', nullable: true },
    timeVerified: {
      type: 'boolean',
      fieldName: 'time_verified',
      default: false,
    },
    customerId: { type: 'text', fieldName: 'customer_id', nullable: true },
    chartId: { type: 'text', fieldName: 'chart_id', nullable: true },
    chartResult: { type: 'jsonb', fieldName: 'chart_result', nullable: true },
    chartResultExpiresAt: {
      type: 'timestamptz',
      fieldName: 'chart_result_expires_at',
      nullable: true,
    },
    chartResultLanguage: {
      type: 'text',
      fieldName: 'chart_result_language',
      nullable: true,
    },
  },
});
