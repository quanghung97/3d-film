import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';
import { EncryptedType } from '@common/database/encrypted.type';
import { InterpretationLength } from '@/modules/onboarding/enums';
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
 * refunding the wallet). Any first `openTurn` persists `answered_opened` and
 * the first envelope-opened timestamp.
 *
 * No DB-level FK — `wallet_id`/`profile_id` are uuid columns with indexes only
 * (FK convention). `compatibility_id` is core-vedic's saved pairing id.
 *
 * `relationshipIntent`, `astrologyMode`, and `dashaWindowPreset` snapshot the
 * user's request. The structured result/timeline remain JSONB; sealed and
 * locked projections redact them, while `contentLocked` redacts content
 * without changing the historical seal/open state, which is restored when
 * entitlement returns.
 */
export class SynastryTurn extends BaseEntity {
  userId!: string;
  walletId!: string;
  profileId!: string;
  /** Empty for a reserved turn until the worker persists Core preparation. */
  compatibilityId!: string;
  /** Fencing token and bounded lease for one narrative/preparation owner. */
  generationOwnerId?: string;
  generationLeaseExpiresAt?: Date;
  relationshipIntent!: SynastryRelationshipIntent;
  astrologyMode: SynastryAstrologyMode = SynastryAstrologyMode.WESTERN;
  dashaWindowPreset: SynastryDashaWindowPreset =
    SynastryDashaWindowPreset.THREE_YEARS;
  status: SynastryTurnStatus = SynastryTurnStatus.PENDING;
  /** Completed generation milestones: preparation 45%, narrative 90%. */
  progressPercent: number = 0;
  /** Encrypted at rest (PRIN-006) — never returned as plaintext to a client. */
  resultText?: string;
  /** Structured compatibility result (ashtaKoota + synastry) from core-vedic. */
  result?: unknown;
  /** Best-effort dasha timeline between the two charts. */
  dashaTimeline?: unknown;
  answeredAt?: Date;
  /** Records the first envelope opening for badge and analytics state. */
  envelopeOpenedAt?: Date;
  /** Hides all historical reading content after a Pro entitlement loss. */
  contentLocked: boolean = false;
  /**
   * Which bucket this turn's spend drew from — free wallet allowance
   * (`false`) or the entitlement's paid balance (`true`). Recorded at spend
   * time so a refund credits the correct bucket back instead of guessing.
   */
  paidTurn: boolean = false;
  /** Exact paid pool debited at reservation; absent on legacy turns. */
  paidLineageId?: string;
  /** Failed legacy refund needs reconciliation rather than a guessed credit. */
  refundReconciliationRequired: boolean = false;
  /**
   * The interpretation length resolved (and tier-clamped, mirroring
   * life-map's HIGH-11 generate-time re-check) when the reply job ran.
   * Recorded for future use — core-vedic's `CompatibilityNarrativeRequest`
   * has no length/verbosity field today, so this is never sent upstream.
   */
  interpretationLength?: InterpretationLength;
}

export const synastryTurnSchema = new EntitySchema<SynastryTurn, BaseEntity>({
  class: SynastryTurn,
  extends: baseEntitySchema,
  tableName: 'synastry_turns',
  indexes: [
    { properties: ['userId'], name: 'synastry_turns_user_id_index' },
    { properties: ['walletId'], name: 'synastry_turns_wallet_id_index' },
    { properties: ['paidLineageId'], name: 'synastry_turns_paid_lineage_id_index' },
    { properties: ['profileId'], name: 'synastry_turns_profile_id_index' },
    {
      properties: [
        'userId',
        'profileId',
        'relationshipIntent',
        'astrologyMode',
        'dashaWindowPreset',
        'status',
      ],
      name: 'synastry_turns_request_shape_index',
    },
  ],
  properties: {
    userId: { type: 'uuid', fieldName: 'user_id' },
    walletId: { type: 'uuid', fieldName: 'wallet_id' },
    profileId: { type: 'uuid', fieldName: 'profile_id' },
    compatibilityId: { type: 'text', fieldName: 'compatibility_id' },
    generationOwnerId: {
      type: 'uuid',
      nullable: true,
      fieldName: 'generation_owner_id',
    },
    generationLeaseExpiresAt: {
      type: 'Date',
      columnType: 'timestamptz',
      nullable: true,
      fieldName: 'generation_lease_expires_at',
    },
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
    progressPercent: {
      type: 'integer',
      default: 0,
      fieldName: 'progress_percent',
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
    envelopeOpenedAt: {
      type: 'Date',
      nullable: true,
      fieldName: 'envelope_opened_at',
    },
    contentLocked: {
      type: 'boolean',
      default: false,
      fieldName: 'content_locked',
    },
    paidLineageId: { type: 'uuid', nullable: true, fieldName: 'paid_lineage_id' },
    refundReconciliationRequired: { type: 'boolean', default: false, fieldName: 'refund_reconciliation_required' },
    paidTurn: {
      type: 'boolean',
      default: false,
      fieldName: 'paid_turn',
    },
    interpretationLength: {
      type: 'string',
      nullable: true,
      fieldName: 'interpretation_length',
    },
  },
});
