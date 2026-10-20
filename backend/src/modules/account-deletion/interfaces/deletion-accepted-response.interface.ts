import { UserActionStatus } from '@/modules/users/enums';

/** Keeps the published deletion status; new requests add their UTC deadline. */
export interface DeletionAcceptedResponse extends Record<string, unknown> {
  status: UserActionStatus.ACCOUNT_DELETED;
  deletionRequestId: string;
  scheduledDeletionAt?: string;
}
