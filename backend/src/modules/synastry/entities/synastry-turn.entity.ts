import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';
import { EncryptedType } from '@common/database/encrypted.type';
import {
  SynastryAstrologyMode,
  SynastryDashaWindowPreset,
  SynastryRelationshipIntent,
  SynastryTurnStatus,
} from '../enums';

/**
 * SYNASTRY_TURN — one synastry request, answered asynchronously by the
 * `synastry-reply` SQS job. Created `pending` by `POST /synastry`; the job sets
 * it `answered_sealed` (result encrypted at rest, PRIN-006) or `failed` (after
 * refunding the wallet). `openTurn` reveals the text for paid tiers
 * (`answered_opened`) or returns a free-tier teaser (stays `answered_sealed`).
 *
 * No DB-level FK — `wallet_id`/`profile_id` are uuid columns with indexes only
 * (FK convention). `compatibility_id` is core-vedic's saved pairing id.
 *
 * `relationshipIntent`, `astrologyMode`, and `dashaWindowPreset` snapshot the
 * user's request. The structured result/timeline remain JSONB; response access
 * is controlled separately from persistence.
 */
export class SynastryTurn extends BaseEntity {
  userId!: string;
  walletId!: string;
  profileId!: string;
  compatibilityId!: string;
  relationshipIntent!: SynastryRelationshipIntent;
  astrologyMode: SynastryAstrologyMode = SynastryAstrologyMode.WESTERN;
  dashaWindowPreset: SynastryDashaWindowPreset =
    SynastryDashaWindowPreset.THREE_YEARS;
  status: SynastryTurnStatus = SynastryTurnStatus.PENDING;
  /** Encrypted at rest (PRIN-006) — never returned as plaintext to a client. */
  resultText?: string;
  /** Structured compatibility result (ashtaKoota + synastry) from core-vedic. */
  result?: unknown;
  /** Best-effort dasha timeline between the two charts. */
  dashaTimeline?: unknown;
  answeredAt?: Date;
}

export const synastryTurnSchema = new EntitySchema<SynastryTurn, BaseEntity>({
  class: SynastryTurn,
  extends: baseEntitySchema,
  tableName: 'synastry_turns',
  indexes: [
    { properties: ['userId'], name: 'synastry_turns_user_id_index' },
    { properties: ['walletId'], name: 'synastry_turns_wallet_id_index' },
    { properties: ['profileId'], name: 'synastry_turns_profile_id_index' },
  ],
  properties: {
    userId: { type: 'uuid', fieldName: 'user_id' },
    walletId: { type: 'uuid', fieldName: 'wallet_id' },
    profileId: { type: 'uuid', fieldName: 'profile_id' },
    compatibilityId: { type: 'text', fieldName: 'compatibility_id' },
    relationshipIntent: {
      type: 'string',
      fieldName: 'relationship_intent',
    },
    astrologyMode: {
      type: 'string',
      fieldName: 'astrology_mode',
      default: SynastryAstrologyMode.WESTERN,
    },
    dashaWindowPreset: {
      type: 'string',
      fieldName: 'dasha_window_preset',
      default: SynastryDashaWindowPreset.THREE_YEARS,
    },
    status: {
      type: 'string',
      default: SynastryTurnStatus.PENDING,
    },
    resultText: {
      type: EncryptedType,
      columnType: 'text',
      nullable: true,
      fieldName: 'result_text',
    },
    result: {
      type: 'jsonb',
      nullable: true,
      fieldName: 'result',
    },
    dashaTimeline: {
      type: 'jsonb',
      nullable: true,
      fieldName: 'dasha_timeline',
    },
    answeredAt: {
      type: 'Date',
      nullable: true,
      fieldName: 'answered_at',
    },
  },
});
