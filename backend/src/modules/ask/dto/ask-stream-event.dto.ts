import type { AskStreamEvent } from '../entities/ask-stream-event.entity';
import { AskMessageStatus, AskStreamEventKind } from '../enums';

/** Public SSE data shape. Engine session ids and reasoning are excluded. */
export class AskStreamEventDto {
  sequence!: number;
  kind!: AskStreamEventKind;
  assistantMessageId!: string;
  content?: string;
  status?: AskMessageStatus;
  completedAt?: Date;
  code?: string;
  partial?: boolean;
  refunded?: boolean;

  static fromEntity(event: AskStreamEvent): AskStreamEventDto {
    const dto = new AskStreamEventDto();
    const payload = event.payload ?? {};
    dto.sequence = event.sequence;
    dto.kind = event.kind;
    dto.assistantMessageId = event.assistantMessageId;
    if (typeof payload.content === 'string') dto.content = payload.content;
    if (typeof payload.status === 'string') {
      dto.status = payload.status as AskMessageStatus;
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

export class AskEventDto extends AskStreamEventDto {}
