import type { NotificationType } from '@common/enums';

export interface EngagementCandidate {
  userId: string;
  type: NotificationType;
  scheduledLocalDate: string;
  time: string;
  timezone: string;
  lang: string;
}
