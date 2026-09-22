/** Response DTO for one day marker in the calendar month view. */
export class CalendarDayDto {
  /** Date-only, YYYY-MM-DD. */
  day!: string;
  hasJournal!: boolean;
  /**
   * UC-JOUR-S-02: journal and life events share one axis, so a day is returned
   * when it carries either marker.
   *
   * KNOWN DEBT — always `false` today: nothing writes `calendar_days.has_event`
   * and `life_events.calendar_day_id` is never populated. Populating it means
   * upserting a CalendarDay from the rectification module, which is out of
   * scope for F04.
   *
   * `hasAlert` is intentionally absent: F09 Alerts is Phase 2.
   */
  hasEvent!: boolean;
}
