import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';
import { EncryptedType } from '@common/database/encrypted.type';

/**
 * CONVERSATION_REPORT — a user-filed report against an assistant message. UUID fields
 * intentionally have no database FK, matching the repository convention.
 */
export class MessageReport extends BaseEntity {
  assistantMessageId!: string;
  reason!: string;
}

export const messageReportSchema = new EntitySchema<MessageReport, BaseEntity>({
  class: MessageReport,
  extends: baseEntitySchema,
  tableName: 'message_reports',
  indexes: [
    {
      properties: ['assistantMessageId'],
      name: 'message_reports_assistant_message_id_index',
    },
  ],
  properties: {
    assistantMessageId: {
      type: 'uuid',
      fieldName: 'assistant_message_id',
    },
    reason: { type: EncryptedType, columnType: 'text' },
  },
});
