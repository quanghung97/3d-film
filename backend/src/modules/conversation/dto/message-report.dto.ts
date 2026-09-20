/** Outbound representation of a report filed against an assistant message. */
export class MessageReportDto {
  id!: string;
  assistantMessageId!: string;
  reason!: string;
  createdAt!: Date;
}

export class MessageReportResponseDto extends MessageReportDto {}
