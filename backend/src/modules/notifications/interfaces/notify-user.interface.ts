import type { NotificationType } from '@common/enums';

export interface NotifyUserPayload {
  userId: string;
  type: NotificationType;
  titleKey: string;
  bodyKey: string;
  args?: Record<string, unknown>;
  data?: Record<string, unknown>;
  /** Resolved recipient language. When the caller already loaded the User row
   *  (e.g. the reminder sweep), pass it here to skip a redundant User lookup. */
  lang?: string;
}
