// @ts-nocheck
import {
  Conversation,
  conversationSchema,
} from '@/modules/conversation/entities/conversation.entity';
import {
  Message,
  messageSchema,
} from '@/modules/conversation/entities/message.entity';
import {
  StreamEvent,
  streamEventSchema,
} from '@/modules/conversation/entities/stream-event.entity';
import {
  MessageReport,
  messageReportSchema,
} from '@/modules/conversation/entities/message-report.entity';
import {
  MessageStatus,
  ConversationMode,
  ConversationPersonaId,
} from '@/modules/conversation/enums';
import { User, userSchema } from '@/modules/users/entities/user.entity';
import { EncryptedType } from '@/common/database/encrypted.type';

describe('Conversation realtime entities', () => {
  it('uses replacement table names and BaseEntity-backed UUID metadata', () => {
    expect(conversationSchema.meta.tableName).toBe('conversations');
    expect(messageSchema.meta.tableName).toBe('messages');
    expect(streamEventSchema.meta.tableName).toBe('stream_events');
    expect(messageReportSchema.meta.tableName).toBe('message_reports');

    // BaseEntity contributes the UUID id after MikroORM metadata discovery;
    // each concrete schema must retain that inheritance link.
    for (const schema of [
      conversationSchema,
      messageSchema,
      streamEventSchema,
      messageReportSchema,
    ]) {
      expect(schema.meta.extends).toBeDefined();
    }
  });

  it('models conversation snapshots, optional first-turn location, and cursors', () => {
    const conversation = new Conversation();
    expect(conversation.nextOrdinal).toBe(1);
    expect(conversation.mode).toBeUndefined();
    expect(conversationSchemaProperty('mode')).toMatchObject({
      fieldName: 'mode',
      type: 'string',
    });
    expect(conversationSchema.meta.properties.currentLatitude).toMatchObject({
      fieldName: 'current_latitude',
      type: 'float',
      nullable: true,
    });
    expect(conversationSchema.meta.properties.currentLongitude).toMatchObject({
      fieldName: 'current_longitude',
      type: 'float',
      nullable: true,
    });
    expect(conversationSchema.meta.properties.engineSessionId.nullable).toBe(
      true,
    );
    expect(conversationSchema.meta.properties.lastReadAt.nullable).toBe(true);
    // Editorial transit snapshot, stored as given and not encrypted.
    expect(conversationSchema.meta.properties.transitContext).toMatchObject({
      fieldName: 'transit_context',
      type: 'jsonb',
      nullable: true,
    });

    expect(
      conversationSchema.meta.uniques.find(
        (candidate) =>
          candidate.name ===
          'conversations_user_id_initial_client_message_id_unique',
      ),
    ).toBeDefined();
    expect(
      conversationSchema.meta.indexes.find(
        (candidate) =>
          candidate.name === 'conversations_user_id_last_message_at_id_index',
      ),
    ).toBeDefined();
  });

  it('models ordered messages, partial idempotency uniqueness, and generation state', () => {
    const message = new Message();
    expect(message.status).toBe(MessageStatus.QUEUED);
    expect(message.attemptCount).toBe(0);
    expect(message.dispatchAttempts).toBe(0);
    expect(message.latestEventSequence).toBe(0);

    expect(messageSchema.meta.properties.conversationId.type).toBe('uuid');
    expect(messageSchema.meta.properties.replyToMessageId.nullable).toBe(true);
    expect(messageSchema.meta.properties.failureCode.nullable).toBe(true);
    expect(
      messageSchema.meta.uniques.find(
        (candidate) =>
          candidate.name === 'messages_conversation_id_ordinal_unique',
      ),
    ).toBeDefined();
    const idempotency = messageSchema.meta.uniques.find(
      (candidate) =>
        candidate.name === 'messages_conversation_id_client_message_id_unique',
    );
    expect(idempotency).toBeDefined();
    expect(idempotency.where).toContain('client_message_id');
    expect(idempotency.where).toContain('not null');
    const activeGeneration = messageSchema.meta.uniques.find(
      (candidate) =>
        candidate.name === 'messages_conversation_id_active_assistant_unique',
    );
    expect(activeGeneration?.where).toContain("'assistant'");
    expect(activeGeneration?.where).toContain("'generating'");
  });

  it('encrypts all persisted user and generated Conversation text', () => {
    expect(conversationSchema.meta.properties.title.type).toBe(EncryptedType);
    expect(messageSchema.meta.properties.content.type).toBe(EncryptedType);
    expect(messageSchema.meta.properties.content.default).toBeUndefined();
    expect(messageSchema.meta.properties.quote).toMatchObject({
      type: EncryptedType,
      columnType: 'text',
      nullable: true,
      fieldName: 'quote',
    });
    expect(messageReportSchema.meta.properties.reason.type).toBe(EncryptedType);
    expect(streamEventSchema.meta.properties.content).toMatchObject({
      type: EncryptedType,
      nullable: true,
      fieldName: 'content',
    });
  });

  it('uses typed event kinds and report ownership key', () => {
    expect(new StreamEvent().sequence).toBeUndefined();
    expect(streamEventSchema.meta.properties.assistantMessageId).toMatchObject({
      fieldName: 'assistant_message_id',
      type: 'uuid',
    });
    expect(streamEventSchema.meta.properties.payload.type).toBe('jsonb');
    expect(
      streamEventSchema.meta.uniques.find(
        (candidate) =>
          candidate.name ===
          'stream_events_assistant_message_id_sequence_unique',
      ),
    ).toBeDefined();
    expect(
      messageReportSchema.meta.properties.assistantMessageId,
    ).toMatchObject({
      fieldName: 'assistant_message_id',
      type: 'uuid',
    });
  });

  it('defaults stored user Conversation preferences to Western and digital soulmate', () => {
    const user = new User();
    expect(user.conversationMode).toBe(ConversationMode.WESTERN);
    expect(user.conversationPersonaId).toBe(
      ConversationPersonaId.DIGITAL_SOULMATE,
    );
    expect(userSchema.meta.properties.conversationMode).toMatchObject({
      fieldName: 'conversation_mode',
      default: 'western',
    });
    expect(userSchema.meta.properties.conversationPersonaId).toMatchObject({
      fieldName: 'conversation_persona_id',
      default: 'digital-soulmate',
    });
  });
});

function conversationSchemaProperty(name: string) {
  return conversationSchema.meta.properties[name];
}
