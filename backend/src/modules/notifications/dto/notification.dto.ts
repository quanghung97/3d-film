import { NotificationType } from '@common/enums';

/** Response DTO for in-app feed. Plain class — no validation decorators. */
export class NotificationDto {
  id!: string;
  type!: NotificationType;
  title!: string;
  body!: string;
  data?: Record<string, unknown>;
  /** snake_case wire names for API contract */
  read_at!: Date | null;
  sent_at!: Date | null;
  created_at!: Date;
}
