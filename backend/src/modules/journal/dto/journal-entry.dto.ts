/** Response DTO for a journal entry. `body` is already decrypted on read. */
export class JournalEntryDto {
  id!: string;
  calendarDayId!: string;
  body!: string;
  entryTimestamp!: Date;
  createdAt!: Date;
  updatedAt!: Date;
}
