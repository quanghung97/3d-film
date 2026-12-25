import type { NotificationType } from '@common/enums';
import type { ConversationMode } from '@/modules/conversation/enums/conversation-mode.enum';

export interface EngagementCandidate {
  userId: string;
  type: NotificationType;
  lang: string;
  mode: ConversationMode;
}
