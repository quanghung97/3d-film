/** Outbound representation of a report filed against an assistant message. */
export class AskReportDto {
  id!: string;
  assistantMessageId!: string;
  reason!: string;
  createdAt!: Date;
}

export class AskReportResponseDto extends AskReportDto {}
