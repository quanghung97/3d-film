import { NotificationType } from '@common/enums';

/** Response DTO for in-app feed. Plain class — no validation decorators. */
export class NotificationDto {
  id!: string;
  type!: NotificationType;
  title!: string;
  body!: string;
  /** Client extras; synastry-answered notices add the current owner-scoped turn status. */
  data?: Record<string, unknown>;
  /** snake_case wire names for API contract */
  read_at!: Date | null;
  sent_at!: Date | null;
  created_at!: Date;
}
