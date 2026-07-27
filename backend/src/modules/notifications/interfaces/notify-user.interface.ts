import type { NotificationType } from '@common/enums';

export interface NotifyUserPayload {
  userId: string;
  type: NotificationType;
  titleKey: string;
  bodyKey: string;
  args?: Record<string, unknown>;
  data?: Record<string, unknown>;
}
