/** Response DTO for a journal entry. `body`/`title` are decrypted on read. */
export class JournalEntryDto {
  id!: string;
  calendarDayId!: string;
  body!: string;
  /** `null` for entries created before titles existed, or saved without one. */
  title!: string | null;
  entryTimestamp!: Date;
  createdAt!: Date;
  updatedAt!: Date;
}
