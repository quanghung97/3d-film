import { ApiProperty } from '@nestjs/swagger';
import { AskTurnStatus } from '../enums';

/**
 * Full representation returned after opening an ASK_TURN envelope.
 */
export class AskTurnDto {
  @ApiProperty() id!: string;
  @ApiProperty() sessionId!: string;
  @ApiProperty() question!: string;
  @ApiProperty({ required: false }) answer?: string;
  @ApiProperty({ enum: AskTurnStatus }) status!: AskTurnStatus;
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
    mode: 'vedic' | 'western';
    envelopeOpenedAt?: Date;
    answeredAt?: Date;
    createdAt: Date;
  }): AskTurnDto {
    return {
      id: turn.id,
      sessionId: turn.sessionId,
      question: turn.question,
      answer: turn.answer,
      status: turn.status,
      mode: turn.mode,
      envelopeOpenedAt: turn.envelopeOpenedAt,
      answeredAt: turn.answeredAt,
      createdAt: turn.createdAt,
    };
  }
}
