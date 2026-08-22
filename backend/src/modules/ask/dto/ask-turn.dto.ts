import { ApiProperty } from '@nestjs/swagger';
import { AskTurnStatus } from '../enums';

/**
 * Public representation of an ASK_TURN. `answer` is omitted until the envelope
 * has been opened (envelopeOpenedAt set) — the client only sees `question`,
 * status and ids while pending.
 */
export class AskTurnDto {
  @ApiProperty() id!: string;
  @ApiProperty() sessionId!: string;
  @ApiProperty() question!: string;
  @ApiProperty({ required: false }) answer?: string;
  @ApiProperty({ enum: AskTurnStatus }) status!: AskTurnStatus;
  @ApiProperty() crisisSafeMode!: boolean;
  @ApiProperty({ enum: ['vedic', 'western'] }) mode!: 'vedic' | 'western';
  @ApiProperty({ required: false }) envelopeOpenedAt?: Date;
  @ApiProperty({ required: false }) answeredAt?: Date;
  @ApiProperty() createdAt!: Date;

  static fromEntity(turn: {
    id: string;
    sessionId: string;
    question: string;
    answer?: string;
    status: AskTurnStatus;
    crisisSafeMode: boolean;
    mode: 'vedic' | 'western';
    envelopeOpenedAt?: Date;
    answeredAt?: Date;
    createdAt: Date;
  }): AskTurnDto {
    const opened = !!turn.envelopeOpenedAt;
    return {
      id: turn.id,
      sessionId: turn.sessionId,
      question: turn.question,
      answer: opened ? turn.answer : undefined,
      status: turn.status,
      crisisSafeMode: turn.crisisSafeMode,
      mode: turn.mode,
      envelopeOpenedAt: turn.envelopeOpenedAt,
      answeredAt: turn.answeredAt,
      createdAt: turn.createdAt,
    };
  }
}
