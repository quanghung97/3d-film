import type { RectificationEvent as GrpcRectificationEvent } from 'public-vedic-sdk';
import type { RectificationSession } from '../entities/rectification-session.entity';

/** Return shape of `RectificationService.startOrContinueTurn` — the
 *  controller writes `X-Rectification-Session-Id` from `session.id` before
 *  streaming `stream` as SSE frames. */
export interface StartTurnResult {
  session: RectificationSession;
  stream: AsyncIterable<GrpcRectificationEvent>;
}
