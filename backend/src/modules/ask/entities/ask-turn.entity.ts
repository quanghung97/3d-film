import { EntitySchema } from '@mikro-orm/core';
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
  envelopeOpenedAt?: Date;
  answeredAt?: Date;
}

export const askTurnSchema = new EntitySchema<AskTurn, BaseEntity>({
  class: AskTurn,
  extends: baseEntitySchema,
  tableName: 'ask_turns',
  indexes: [
    { properties: ['sessionId'], name: 'ask_turns_session_id_index' },
  ],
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
  },
});
