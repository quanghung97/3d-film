import type { StreamEvent } from '../entities/stream-event.entity';
import { MessageStatus, StreamEventKind } from '../enums';

/** Public SSE data shape. Engine session ids and reasoning are excluded. */
export class StreamEventDto {
  sequence!: number;
  kind!: StreamEventKind;
  assistantMessageId!: string;
  content?: string;
  status?: MessageStatus;
  completedAt?: Date;
  code?: string;
  partial?: boolean;
  refunded?: boolean;

  static fromEntity(event: StreamEvent): StreamEventDto {
    const dto = new StreamEventDto();
    const payload = event.payload ?? {};
    dto.sequence = event.sequence;
    dto.kind = event.kind;
    dto.assistantMessageId = event.assistantMessageId;
    if (typeof payload.content === 'string') dto.content = payload.content;
    if (typeof payload.status === 'string') {
      dto.status = payload.status as MessageStatus;
    }
    if (payload.completedAt instanceof Date) {
      dto.completedAt = payload.completedAt;
    } else if (typeof payload.completedAt === 'string') {
      dto.completedAt = new Date(payload.completedAt);
    }
    if (typeof payload.code === 'string') dto.code = payload.code;
    if (typeof payload.partial === 'boolean') dto.partial = payload.partial;
    if (typeof payload.refunded === 'boolean') dto.refunded = payload.refunded;
    return dto;
  }
}
