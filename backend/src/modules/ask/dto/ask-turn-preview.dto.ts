import { ApiProperty } from '@nestjs/swagger';
import { AskTurnStatus } from '../enums';

const ASK_TURN_PREVIEW_MAX_LENGTH = 280;

/**
 * Compact representation returned by the Ask-turn list. Full Markdown answer
 * content is available only from the envelope-open endpoint.
 */
export class AskTurnPreviewDto {
  @ApiProperty() id!: string;
  @ApiProperty() sessionId!: string;
  @ApiProperty() question!: string;
  @ApiProperty({ required: false }) answerPreview?: string;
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
  }): AskTurnPreviewDto {
    return {
      id: turn.id,
      sessionId: turn.sessionId,
      question: turn.question,
      answerPreview: turn.envelopeOpenedAt
        ? toPreview(turn.answer)
        : undefined,
      status: turn.status,
      mode: turn.mode,
      envelopeOpenedAt: turn.envelopeOpenedAt,
      answeredAt: turn.answeredAt,
      createdAt: turn.createdAt,
    };
  }
}

function toPreview(answer?: string): string | undefined {
  if (!answer) return undefined;
  if (answer.length <= ASK_TURN_PREVIEW_MAX_LENGTH) return answer;
  return `${answer.slice(0, ASK_TURN_PREVIEW_MAX_LENGTH)}…`;
}
