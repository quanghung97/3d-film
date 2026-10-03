import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';
import { EncryptedType } from '@common/database/encrypted.type';
import { MessageRole, MessageStatus, MessageQuotaState } from '../enums';

/**
 * One ordered user message or assistant generation within a conversation.
 * User rows carry the quota/idempotency state; assistant rows carry generation
 * lease, dispatch, and durable stream progress state.
 */
export class Message extends BaseEntity {
  conversationId!: string;
  role!: MessageRole;
  ordinal!: number;
  content: string = '';
  /** Passage the first user message quotes. Part of the question, so encrypted. */
  quote?: string;
  status: MessageStatus = MessageStatus.QUEUED;
  replyToMessageId?: string;
  clientMessageId?: string;
  quotaState?: MessageQuotaState;
  quotaKey?: string;
  leaseUntil?: Date;
  attemptCount: number = 0;
  dispatchAttempts: number = 0;
  nextDispatchAt?: Date;
  lastDispatchError?: string;
  failureCode?: string;
  latestEventSequence: number = 0;
  completedAt?: Date;
  failedAt?: Date;
}

export const messageSchema = new EntitySchema<Message, BaseEntity>({
  class: Message,
  extends: baseEntitySchema,
  tableName: 'messages',
  indexes: [
    {
      name: 'messages_conversation_id_ordinal_index',
      properties: ['conversationId', 'ordinal'],
    },
    {
      name: 'messages_status_lease_until_index',
      properties: ['status', 'leaseUntil'],
    },
    {
      name: 'messages_status_next_dispatch_at_id_index',
      properties: ['status', 'nextDispatchAt', 'id'],
    },
  ],
  uniques: [
    {
      name: 'messages_conversation_id_ordinal_unique',
      properties: ['conversationId', 'ordinal'],
    },
    {
      name: 'messages_conversation_id_client_message_id_unique',
      properties: ['conversationId', 'clientMessageId'],
      where: '"client_message_id" is not null',
    },
    {
      // The service also takes a transaction lock, but this is the final
      // database guard against two active assistant generations per thread.
      name: 'messages_conversation_id_active_assistant_unique',
      properties: ['conversationId'],
      where:
        "\"role\" = 'assistant' and \"status\" in ('queued', 'generating')",
    },
  ],
  properties: {
    conversationId: { type: 'uuid', fieldName: 'conversation_id' },
    role: { type: 'string', fieldName: 'role' },
    ordinal: { type: 'integer', fieldName: 'ordinal' },
    content: {
      type: EncryptedType,
      columnType: 'text',
      fieldName: 'content',
    },
    quote: {
      type: EncryptedType,
      columnType: 'text',
      nullable: true,
      fieldName: 'quote',
    },
    status: {
      type: 'string',
      fieldName: 'status',
      default: MessageStatus.QUEUED,
    },
    replyToMessageId: {
      type: 'uuid',
      fieldName: 'reply_to_message_id',
      nullable: true,
    },
    clientMessageId: {
      type: 'uuid',
      fieldName: 'client_message_id',
      nullable: true,
    },
    quotaState: {
      type: 'string',
      fieldName: 'quota_state',
      nullable: true,
    },
    quotaKey: {
      type: 'text',
      fieldName: 'quota_key',
      nullable: true,
    },
    leaseUntil: {
      type: 'Date',
      fieldName: 'lease_until',
      nullable: true,
    },
    attemptCount: {
      type: 'integer',
      fieldName: 'attempt_count',
      default: 0,
    },
    dispatchAttempts: {
      type: 'integer',
      fieldName: 'dispatch_attempts',
      default: 0,
    },
    nextDispatchAt: {
      type: 'Date',
      fieldName: 'next_dispatch_at',
      nullable: true,
    },
    lastDispatchError: {
      type: 'text',
      fieldName: 'last_dispatch_error',
      nullable: true,
    },
    failureCode: {
      type: 'text',
      fieldName: 'failure_code',
      nullable: true,
    },
    latestEventSequence: {
      type: 'integer',
      fieldName: 'latest_event_sequence',
      default: 0,
    },
    completedAt: {
      type: 'Date',
      fieldName: 'completed_at',
      nullable: true,
    },
    failedAt: {
      type: 'Date',
      fieldName: 'failed_at',
      nullable: true,
    },
  },
});
