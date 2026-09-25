import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';
import { SynastryAstrologyMode, SynastryProfileStatus } from '../enums';

/**
 * SYNASTRY_PROFILE — a saved partner (the "B" side of a synastry pairing).
 *
 * Birth data is stored as strings (the partner REST/gRPC wire format is
 * YYYY-MM-DD / HH:MM:SS) so `sendTurn` can forward it inline to
 * `VedicRestClient.createCompatibility({ partnerB })` without re-formatting.
 *
 * Immutable by design: created once, then only its `status` may transition
 * (draft → active → locked). There is NO edit/delete endpoint — the wallet's
 * applyDropLock / applyRepurchaseUnlock flip `status` between active/locked.
 */
export class SynastryProfile extends BaseEntity {
  userId!: string;
  name!: string;
  /** YYYY-MM-DD. */
  birthDate!: string;
  /** HH:MM:SS — required for a complete compatibility chart. */
  birthTime!: string;
  birthCity!: string;
  timezone!: string;
  latitude!: number;
  longitude!: number;
  gender!: string; // SynastryProfileGender
  /** Only meaningful when gender is `other`. */
  sexualOrientation?: string; // SynastryProfileOrientation
  status: SynastryProfileStatus = SynastryProfileStatus.ACTIVE;
  /** Astrology system the profile was captured under (pass-through, no chart is built at save time). */
  astrologyMode: SynastryAstrologyMode = SynastryAstrologyMode.WESTERN;
}

export const synastryProfileSchema = new EntitySchema<
  SynastryProfile,
  BaseEntity
>({
  class: SynastryProfile,
  extends: baseEntitySchema,
  tableName: 'synastry_profiles',
  indexes: [
    { properties: ['userId'], name: 'synastry_profiles_user_id_index' },
  ],
  properties: {
    userId: { type: 'uuid', fieldName: 'user_id' },
    name: { type: 'string' },
    birthDate: { type: 'string', fieldName: 'birth_date' },
    birthTime: { type: 'string', fieldName: 'birth_time' },
    birthCity: { type: 'text', fieldName: 'birth_city' },
    timezone: { type: 'string' },
    latitude: { type: 'float' },
    longitude: { type: 'float' },
    gender: { type: 'string' },
    sexualOrientation: {
      type: 'string',
      nullable: true,
      fieldName: 'sexual_orientation',
    },
    status: {
      type: 'string',
      default: SynastryProfileStatus.ACTIVE,
    },
    astrologyMode: {
      type: 'string',
      fieldName: 'astrology_mode',
      default: SynastryAstrologyMode.WESTERN,
    },
  },
});
