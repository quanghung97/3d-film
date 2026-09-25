import type { SynastryStreamEvent } from '../entities/synastry-stream-event.entity';
import { SynastryStreamEventKind } from '../enums';

/**
 * Public SSE data shape for one narrative frame. Mirrors the conversation
 * `StreamEventDto` so the mobile SSE parser reads the same `id:`/`data:`
 * framing, with `sequence` doubling as the resume cursor.
 */
export class SynastryStreamEventDto {
  sequence!: number;
  kind!: SynastryStreamEventKind;
  turnId!: string;
  /** The narrative chunk, present only on a `text_delta`. */
  content?: string;
  /** Error code on an `error` frame. Never reading content. */
  code?: string;

  static fromEntity(event: SynastryStreamEvent): SynastryStreamEventDto {
    const dto = new SynastryStreamEventDto();
    const payload = event.payload ?? {};
    dto.sequence = event.sequence;
    dto.kind = event.kind;
    dto.turnId = event.turnId;
    if (typeof event.content === 'string') dto.content = event.content;
    if (typeof payload.code === 'string') dto.code = payload.code;
    return dto;
  }
}
