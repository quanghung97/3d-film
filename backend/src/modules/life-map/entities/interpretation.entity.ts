import { EntitySchema } from '@mikro-orm/core';
import type { PersonaId } from 'public-vedic-sdk';
import { BaseEntity, baseEntitySchema } from '@common/entities';
import { EncryptedType } from '@common/database/encrypted.type';
import { InterpretationDomain, TimeScope, LifeMapMode } from '../enums';
import {
  InterpretationLength,
  InterpretationStyle,
} from '@/modules/onboarding/enums';

/**
 * INTERPRETATION — a cached life-map deep-dive (F05, REQ-INTP-003). One row per
 * (user, domain, time_scope, scope_date, style, length, mode, persona, language).
 * All-time lookups reuse the latest stored row per user/domain across preferences.
 * `mode` is the astrology-system
 * axis (vedic|western) the engine ran under. `content` is encrypted at rest
 * (PRIN-006). `source_cycle` snapshots the Dasha/cycle context the engine used.
 *
 * Free-tier callers are gated by `LifeMapService` (only `summary` +
 * their `selected_interest`); this table stores whatever was generated.
 */
export class Interpretation extends BaseEntity {
  userId!: string;
  domain!: InterpretationDomain;
  timeScope!: TimeScope;
  /** The local day/period the interpretation applies to (the cache key axis). */
  scopeDate!: Date;
  /** Astrology-system axis the engine ran under (vedic|western). */
  mode!: LifeMapMode;
  /** Persona voice the deep-dive ran under (default digital-soulmate). A cache
   *  axis for scoped readings; all-time topics retain their original voice. */
  personaId?: PersonaId;
  /** LLM response language the deep-dive ran under (defaults to the user profile
   *  language). A cache axis except for all-time topics, which retain their
   *  original content across language changes. */
  language?: string;
  /** Mirror of the user's preferred style at generation time (denormalized). */
  interpretationStyle!: InterpretationStyle;
  /** Mirror of the user's preferred length at generation time. */
  interpretationLength!: InterpretationLength;
  /** Encrypted at rest via EncryptedType (PRIN-006); never returned as plaintext. */
  content!: string;
  /** Snapshot of the cycle/period context the engine drew from. */
  sourceCycle?: Record<string, unknown> | null;
  /** When the engine produced this interpretation. */
  generatedAt!: Date;
  /** Engine session id, if the deep-dive established one (optional). */
  engineSessionId?: string;
}

export const interpretationSchema = new EntitySchema<
  Interpretation,
  BaseEntity
>({
  class: Interpretation,
  extends: baseEntitySchema,
  tableName: 'interpretations',
  indexes: [
    {
      name: 'interpretations_user_id_domain_scope_date_index',
      properties: ['userId', 'domain', 'scopeDate'],
    },
  ],
  uniques: [
    {
      name: 'interpretations_unique_cache_key',
      properties: [
        'userId',
        'domain',
        'timeScope',
        'scopeDate',
        'mode',
        'interpretationStyle',
        'interpretationLength',
        'personaId',
        'language',
      ],
    },
  ],
  properties: {
    userId: { type: 'uuid', fieldName: 'user_id' },
    domain: { type: 'string', fieldName: 'domain' },
    timeScope: { type: 'string', fieldName: 'time_scope' },
    scopeDate: { type: 'Date', fieldName: 'scope_date' },
    mode: { type: 'string', fieldName: 'mode' },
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
    interpretationStyle: {
      type: 'text',
      fieldName: 'interpretation_style',
    },
    interpretationLength: {
      type: 'text',
      fieldName: 'interpretation_length',
    },
    content: { type: EncryptedType, columnType: 'text', fieldName: 'content' },
    sourceCycle: {
      type: 'jsonb',
      fieldName: 'source_cycle',
      nullable: true,
    },
    generatedAt: { type: 'Date', fieldName: 'generated_at' },
    engineSessionId: {
      type: 'string',
      fieldName: 'engine_session_id',
      nullable: true,
    },
  },
});
