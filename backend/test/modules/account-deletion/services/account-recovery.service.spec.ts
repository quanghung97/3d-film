// @ts-nocheck
import { jest } from '@jest/globals';
import { AccountRecoveryService } from '@/modules/account-deletion/services/account-recovery.service';
import { AccountDeletionRequest } from '@/modules/account-deletion/entities/account-deletion-request.entity';
import { AllExceptionsFilter } from '@/common/filters';
import { pinoLoggerStub } from '../../../config/logger-stub';
import {
  AccountDeletionState,
  DeletionRequestState,
} from '@/modules/account-deletion/enums';

describe('AccountRecoveryService', () => {
  const now = new Date('2026-10-20T10:00:00Z');
  function setup(overrides = {}, gracePeriodInSeconds = 2592000) {
    const request = {
      id: 'request-1',
      userId: 'user-1',
      state: DeletionRequestState.PENDING,
      restoreUntil: new Date('2026-11-19T10:00:00Z'),
      ...overrides,
    };
    const user = {
      id: 'user-1',
      deletionState: AccountDeletionState.DELETION_PENDING,
      deletedAt: now,
      deletionRequestedAt: now,
    };
    const tx = {
      refresh: jest.fn(async () => {}),
      findOne: jest.fn(async (entity) =>
        entity === AccountDeletionRequest ? request : null,
      ),
      flush: jest.fn(async () => {}),
    };
    return {
      request,
      user,
      tx,
      service: new AccountRecoveryService({
        accountDeletion: { gracePeriodInSeconds },
      }),
    };
  }

  it('requires confirmation before changing a recoverable account or request', async () => {
    const { service, tx, user, request } = setup();
    await expect(
      service.confirmRecovery(tx, user, false, now),
    ).rejects.toMatchObject({
      code: 'AUTH-015',
    });
    expect(user.deletedAt).toBe(now);
    expect(request.state).toBe(DeletionRequestState.PENDING);
    expect(tx.flush).not.toHaveBeenCalled();
  });

  it.each([15, 16, 2592000])(
    'includes the effective configured grace period %i in the AUTH-015 HTTP response',
    async (gracePeriodInSeconds) => {
      const { service, tx, user } = setup({}, gracePeriodInSeconds);
      const json = jest.fn();
      const status = jest.fn().mockReturnValue({ json });
      const host = {
        switchToHttp: () => ({
          getResponse: () => ({ status }),
          getRequest: () => ({ method: 'POST', url: '/auth/social' }),
        }),
      };
      const filter = new AllExceptionsFilter(pinoLoggerStub(), {
        translate: jest.fn(() => 'Confirm reactivation'),
      });
      const exception = await service
        .confirmRecovery(tx, user, false, now)
        .catch((error) => error);

      filter.catch(exception, host);

      expect(status).toHaveBeenCalledWith(409);
      expect(json).toHaveBeenCalledWith({
        success: false,
        message: 'Confirm reactivation',
        data: null,
        error: {
          code: 'AUTH-015',
          fields: {},
          meta: {
            ACCOUNT_DELETION_GRACE_PERIOD_IN_SECONDS: gracePeriodInSeconds,
          },
        },
      });
      expect(tx.flush).not.toHaveBeenCalled();
    },
  );

  it('reactivates only after consent and cancels the original deletion request', async () => {
    const { service, tx, user, request } = setup();
    await service.confirmRecovery(tx, user, true, now);
    expect(user.deletionState).toBe(AccountDeletionState.ACTIVE);
    expect(user.deletedAt).toBeUndefined();
    expect(user.deletionRequestedAt).toBeUndefined();
    expect(request.state).toBe(DeletionRequestState.CANCELLED);
    expect(request.userId).toBeNull();
    expect(request.responseBody).toBeNull();
    expect(request.completedAt).toEqual(now);
  });

  it.each([
    { restoreUntil: now },
    { restoreUntil: null },
    { state: DeletionRequestState.PURGING },
    { state: DeletionRequestState.FAILED },
  ])(
    'does not restore an expired or irreversible request: %p',
    async (overrides) => {
      const { service, tx, user } = setup(overrides);
      await expect(
        service.confirmRecovery(tx, user, true, now),
      ).rejects.toMatchObject({ code: 'AUTH-011' });
      expect(user.deletionState).toBe(AccountDeletionState.DELETION_PENDING);
    },
  );
});
