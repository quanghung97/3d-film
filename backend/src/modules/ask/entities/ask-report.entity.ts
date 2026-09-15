import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';

/**
 * ASK_REPORT — a user-filed report against an assistant message. UUID fields
 * intentionally have no database FK, matching the repository convention.
 */
export class AskReport extends BaseEntity {
  assistantMessageId!: string;
  reason!: string;
}

export const askReportSchema = new EntitySchema<AskReport, BaseEntity>({
  class: AskReport,
  extends: baseEntitySchema,
  tableName: 'ask_reports',
  indexes: [
    {
      properties: ['assistantMessageId'],
      name: 'ask_reports_assistant_message_id_index',
    },
  ],
  properties: {
    assistantMessageId: {
      type: 'uuid',
      fieldName: 'assistant_message_id',
    },
    reason: { type: 'text' },
  },
});
