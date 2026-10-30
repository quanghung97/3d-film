import type { PersonalizedCalendarRequest } from 'public-vedic-sdk';
import type { CalendarCacheContext } from './calendar-cache-context.interface';

/** Durable work item; a scheduler restart can reconstruct the Core call. */
export interface CalendarMonthRequest {
  context: CalendarCacheContext;
  month: string;
  input: PersonalizedCalendarRequest;
}
