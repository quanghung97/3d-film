import { EntitySchema } from '@mikro-orm/core';
import type { PersonaId } from 'public-vedic-sdk';
import { BaseEntity, baseEntitySchema } from '@common/entities';
import { AskTurnStatus } from '../enums';

/**
 * ASK_TURN — one question within an ASK_SESSION. Created `pending` and answered
 * asynchronously by the `ask-reply` SQS job (status → `answered`); on failure
 * the job refunds quota and sets `refunded`/`failed`. `answer` stays hidden
 * from the client until `envelope_opened_at` is set (the "open envelope" UX).
 * No DB-level FK — `session_id` is a uuid column with an index only.
 */
export class AskTurn extends BaseEntity {
  sessionId!: string;
  question!: string;
  answer?: string;
  status: AskTurnStatus = AskTurnStatus.PENDING;
  crisisSafeMode: boolean = false;
  // Astrology system used for the answer (`vedic` | `western`), defaulting to
  // `vedic` when the client omits it. Mirrors core-vedic's ChatRequest `mode`.
  mode: 'vedic' | 'western' = 'vedic';
  envelopeOpenedAt?: Date;
  answeredAt?: Date;
  // Subject's CURRENT location at ask time, supplied by the mobile device.
  // Passed to core-vedic's Chat (required on the first turn). Nullable: the
  // job falls back to birth coordinates when the client omits them.
  currentLatitude?: number;
  currentLongitude?: number;
  // Personal-agent voice for the answer. Nullable: the reply job falls back to
  // 'digital-soulmate' when the client omits it. Validated against the catalog
  // (PERSONA_IDS) at the DTO boundary before persistence.
  personaId?: PersonaId;
  // Optional response language for the answer. Nullable: the reply job falls back
  // to `user.language` when the client omits it. Validated against LLM_LANGUAGE_CODES
  // at the DTO boundary before persistence.
  language?: string;
}

export const askTurnSchema = new EntitySchema<AskTurn, BaseEntity>({
  class: AskTurn,
  extends: baseEntitySchema,
  tableName: 'ask_turns',
  indexes: [{ properties: ['sessionId'], name: 'ask_turns_session_id_index' }],
  properties: {
    sessionId: { type: 'uuid', fieldName: 'session_id' },
    question: { type: 'text' },
    answer: { type: 'text', nullable: true },
    status: { type: 'string', default: AskTurnStatus.PENDING },
    crisisSafeMode: {
      type: 'boolean',
      default: false,
      fieldName: 'crisis_safe_mode',
    },
    mode: {
      type: 'string',
      default: 'vedic',
      fieldName: 'mode',
    },
    envelopeOpenedAt: {
      type: 'Date',
      nullable: true,
      fieldName: 'envelope_opened_at',
    },
    answeredAt: {
      type: 'Date',
      nullable: true,
      fieldName: 'answered_at',
    },
    currentLatitude: {
      type: 'float',
      nullable: true,
      fieldName: 'current_latitude',
    },
    currentLongitude: {
      type: 'float',
      nullable: true,
      fieldName: 'current_longitude',
    },
    personaId: {
      type: 'string',
      nullable: true,
      fieldName: 'persona_id',
    },
    language: {
      type: 'string',
      nullable: true,
      fieldName: 'language',
    },
  },
});
