import { UserActionStatus } from '@/modules/users/enums';

/** Keeps the published status; only deferred deletions include a UTC deadline. */
export interface DeletionAcceptedResponse extends Record<string, unknown> {
  status: UserActionStatus.ACCOUNT_DELETED;
  deletionRequestId: string;
  scheduledDeletionAt?: string;
}
