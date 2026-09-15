// @ts-nocheck
import {
  AskConversation,
  askConversationSchema,
} from '@/modules/ask/entities/ask-conversation.entity';
import {
  AskMessage,
  askMessageSchema,
} from '@/modules/ask/entities/ask-message.entity';
import {
  AskStreamEvent,
  askStreamEventSchema,
} from '@/modules/ask/entities/ask-stream-event.entity';
import {
  AskReport,
  askReportSchema,
} from '@/modules/ask/entities/ask-report.entity';
import { AskMessageStatus, AskMode, AskPersonaId } from '@/modules/ask/enums';
import { User, userSchema } from '@/modules/users/entities/user.entity';

describe('Ask realtime entities', () => {
  it('uses replacement table names and BaseEntity-backed UUID metadata', () => {
    expect(askConversationSchema.meta.tableName).toBe('ask_conversations');
    expect(askMessageSchema.meta.tableName).toBe('ask_messages');
    expect(askStreamEventSchema.meta.tableName).toBe('ask_stream_events');
    expect(askReportSchema.meta.tableName).toBe('ask_reports');

    // BaseEntity contributes the UUID id after MikroORM metadata discovery;
    // each concrete schema must retain that inheritance link.
    for (const schema of [
      askConversationSchema,
      askMessageSchema,
      askStreamEventSchema,
      askReportSchema,
    ]) {
      expect(schema.meta.extends).toBeDefined();
    }
  });

  it('models conversation snapshots, required first-turn context, and cursors', () => {
    const conversation = new AskConversation();
    expect(conversation.nextOrdinal).toBe(1);
    expect(conversation.mode).toBeUndefined();
    expect(conversationSchemaProperty('mode')).toMatchObject({
      fieldName: 'mode',
      type: 'string',
    });
    expect(askConversationSchema.meta.properties.currentLatitude).toMatchObject(
      {
        fieldName: 'current_latitude',
        type: 'float',
      },
    );
    expect(
      askConversationSchema.meta.properties.currentLongitude,
    ).toMatchObject({
      fieldName: 'current_longitude',
      type: 'float',
    });
    expect(askConversationSchema.meta.properties.engineSessionId.nullable).toBe(
      true,
    );
    expect(askConversationSchema.meta.properties.lastReadAt.nullable).toBe(
      true,
    );

    expect(
      askConversationSchema.meta.uniques.find(
        (candidate) =>
          candidate.name ===
          'ask_conversations_user_id_initial_client_message_id_unique',
      ),
    ).toBeDefined();
    expect(
      askConversationSchema.meta.indexes.find(
        (candidate) =>
          candidate.name ===
          'ask_conversations_user_id_last_message_at_id_index',
      ),
    ).toBeDefined();
  });

  it('models ordered messages, partial idempotency uniqueness, and generation state', () => {
    const message = new AskMessage();
    expect(message.status).toBe(AskMessageStatus.QUEUED);
    expect(message.attemptCount).toBe(0);
    expect(message.dispatchAttempts).toBe(0);
    expect(message.latestEventSequence).toBe(0);

    expect(askMessageSchema.meta.properties.conversationId.type).toBe('uuid');
    expect(askMessageSchema.meta.properties.replyToMessageId.nullable).toBe(
      true,
    );
    expect(askMessageSchema.meta.properties.failureCode.nullable).toBe(true);
    expect(
      askMessageSchema.meta.uniques.find(
        (candidate) =>
          candidate.name === 'ask_messages_conversation_id_ordinal_unique',
      ),
    ).toBeDefined();
    const idempotency = askMessageSchema.meta.uniques.find(
      (candidate) =>
        candidate.name ===
        'ask_messages_conversation_id_client_message_id_unique',
    );
    expect(idempotency).toBeDefined();
    expect(idempotency.where).toContain('client_message_id');
    expect(idempotency.where).toContain('not null');
    const activeGeneration = askMessageSchema.meta.uniques.find(
      (candidate) =>
        candidate.name ===
        'ask_messages_conversation_id_active_assistant_unique',
    );
    expect(activeGeneration?.where).toContain("'assistant'");
    expect(activeGeneration?.where).toContain("'generating'");
  });

  it('uses typed event kinds and report ownership key', () => {
    expect(new AskStreamEvent().sequence).toBeUndefined();
    expect(
      askStreamEventSchema.meta.properties.assistantMessageId,
    ).toMatchObject({
      fieldName: 'assistant_message_id',
      type: 'uuid',
    });
    expect(askStreamEventSchema.meta.properties.payload.type).toBe('jsonb');
    expect(
      askStreamEventSchema.meta.uniques.find(
        (candidate) =>
          candidate.name ===
          'ask_stream_events_assistant_message_id_sequence_unique',
      ),
    ).toBeDefined();
    expect(askReportSchema.meta.properties.assistantMessageId).toMatchObject({
      fieldName: 'assistant_message_id',
      type: 'uuid',
    });
  });

  it('defaults stored user Ask preferences to Western and digital soulmate', () => {
    const user = new User();
    expect(user.askMode).toBe(AskMode.WESTERN);
    expect(user.askPersonaId).toBe(AskPersonaId.DIGITAL_SOULMATE);
    expect(userSchema.meta.properties.askMode).toMatchObject({
      fieldName: 'ask_mode',
      default: 'western',
    });
    expect(userSchema.meta.properties.askPersonaId).toMatchObject({
      fieldName: 'ask_persona_id',
      default: 'digital-soulmate',
    });
  });
});

function conversationSchemaProperty(name: string) {
  return askConversationSchema.meta.properties[name];
}
