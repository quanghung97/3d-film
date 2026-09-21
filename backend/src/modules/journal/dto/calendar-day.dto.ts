/** Response DTO for one day marker in the calendar month view. */
export class CalendarDayDto {
  /** Date-only, YYYY-MM-DD. */
  day!: string;
  hasJournal!: boolean;
}
