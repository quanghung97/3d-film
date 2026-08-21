import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';

/**
 * ASK_REPORT — a user-filed report against an ASK_TURN (REQ-ASK-004). One row
 * per report; the turn may accumulate several. No DB-level FK — `ask_turn_id`
 * is a uuid column with an index only.
 */
export class AskReport extends BaseEntity {
  askTurnId!: string;
  reason!: string;
}

export const askReportSchema = new EntitySchema<AskReport, BaseEntity>({
  class: AskReport,
  extends: baseEntitySchema,
  tableName: 'ask_reports',
  indexes: [
    { properties: ['askTurnId'], name: 'ask_reports_ask_turn_id_index' },
  ],
  properties: {
    askTurnId: { type: 'uuid', fieldName: 'ask_turn_id' },
    reason: { type: 'text' },
  },
});
