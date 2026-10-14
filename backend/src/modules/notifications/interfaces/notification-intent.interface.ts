import type { NotifyUserPayload } from './notify-user.interface';

/** A durable notification snapshot recorded in the caller's transaction. */
export interface NotificationIntentInput {
  dedupKey: string;
  dueAt: Date;
  expiresAt?: Date;
  payload: NotifyUserPayload;
}

/** Context captured before a planner waits for partner responses. */
export interface NotificationScheduleContext {
  chartId: string | null;
  timezone: string;
  mode: 'vedic' | 'western';
  language: string;
  planningVersion?: number;
}
