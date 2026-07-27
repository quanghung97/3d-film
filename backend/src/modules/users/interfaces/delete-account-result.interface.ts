import { UserActionStatus } from '../enums';

export interface DeleteAccountResult {
  status: UserActionStatus.ACCOUNT_DELETED;
}
