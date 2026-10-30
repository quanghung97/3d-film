/** Owned chart snapshot and display inputs that determine a cached month. */
export interface CalendarCacheContext {
  userId: string;
  customerId: string;
  chartId: string;
  mode: 'vedic' | 'western';
  language: string;
  timezone: string;
  sourceRevision?: string | null;
}
