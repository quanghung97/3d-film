// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';

import { UsersController } from '@/modules/users/controllers/users.controller';
import { UsersService } from '@/modules/users/services/users.service';
import { AccountDeletionService } from '@/modules/account-deletion/services/account-deletion.service';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';

/**
 * `DELETE /users/me` must route to the PERMANENT deletion lifecycle.
 *
 * This is the seam where the whole feature becomes reachable: every guarantee
 * built behind it — irreversibility, session revocation, quota-subject
 * derivation, lineage detachment, the purge — is inert if this endpoint still
 * calls the old soft delete. That was the state of the code before this spec.
 */
describe('UsersController — DELETE /users/me', () => {
  const USER_ID = 'user-uuid-1';
  const KEY = 'a'.repeat(43);

  let deletion: { requestDeletion: jest.Mock };
  let users: Record<string, jest.Mock>;
  let controller: UsersController;

  beforeEach(async () => {
    deletion = {
      requestDeletion: jest.fn(() =>
        Promise.resolve({
          status: 'ACCOUNT_DELETED',
          deletionRequestId: 'request-1',
        }),
      ),
    };
    users = { deleteAccount: jest.fn() };

    const moduleRef = await Test.createTestingModule({
      controllers: [UsersController],
      providers: [
        { provide: UsersService, useValue: users },
        { provide: AccountDeletionService, useValue: deletion },
      ],
    })
      .overrideGuard(JwtAuthGuard)
      .useValue({ canActivate: () => true })
      .compile();

    controller = moduleRef.get(UsersController);
  });

  it('delegates to the permanent deletion lifecycle, not the legacy soft delete', async () => {
    await controller.deleteAccount(USER_ID, KEY);

    expect(deletion.requestDeletion).toHaveBeenCalledWith(
      USER_ID,
      KEY,
      expect.any(Date),
      false,
    );
    expect(users.deleteAccount).not.toHaveBeenCalled();
  });

  it('returns the lifecycle response including the deletion request id', async () => {
    const result = await controller.deleteAccount(USER_ID, KEY);

    expect(result).toEqual({
      status: 'ACCOUNT_DELETED',
      deletionRequestId: 'request-1',
    });
  });

  it('still deletes for an older client that sends no Idempotency-Key', async () => {
    // BACKWARD COMPATIBILITY. Every already-shipped app version calls this
    // endpoint with no such header. Rejecting them would remove the ability to
    // delete an account from every user who has not yet updated — and account
    // deletion is precisely the operation that must not become unreachable.
    //
    // The server mints a key instead. Such a caller gets no
    // retry-after-revocation guarantee (it has nothing to resend), but the
    // deletion itself succeeds, which is what those clients already expect.
    await controller.deleteAccount(USER_ID, undefined);

    expect(deletion.requestDeletion).toHaveBeenCalledTimes(1);
    const [, key] = deletion.requestDeletion.mock.calls[0];
    expect(typeof key).toBe('string');
    expect((key as string).length).toBeGreaterThanOrEqual(22);
  });

  it('mints a distinct key per call when the client sends none', async () => {
    // A server-minted key must never repeat: two different deletions sharing
    // one key would collide on idempotency_key_hash, and the second would
    // silently replay the first one's result instead of deleting.
    await controller.deleteAccount(USER_ID, undefined);
    await controller.deleteAccount('user-uuid-2', undefined);

    const [, first] = deletion.requestDeletion.mock.calls[0];
    const [, second] = deletion.requestDeletion.mock.calls[1];
    expect(first).not.toBe(second);
  });

  it('rejects a client-supplied key too weak to act as a capability', () => {
    // A SUPPLIED key is honoured for retries, so it must carry real entropy:
    // after the first call every session is revoked, making that key the only
    // handle on the deletion. A guessable one would let someone else resolve
    // another user's request.
    expect(() => controller.deleteAccount(USER_ID, 'short')).toThrow();
    expect(deletion.requestDeletion).not.toHaveBeenCalled();
  });

  describe('dev API host', () => {
    const request = (host?: string) => ({ headers: { host } });

    it.each([
      'api-astara-dev.geniport.com',
      'API-ASTARA-DEV.geniport.com:443',
      'api-dev',
    ])('asks for immediate erasure on %s', async (host) => {
      await controller.deleteAccount(USER_ID, KEY, request(host));

      expect(deletion.requestDeletion).toHaveBeenCalledWith(
        USER_ID,
        KEY,
        expect.any(Date),
        true,
      );
    });

    it.each([
      'api-astara.geniport.com',
      'api-astara-development.geniport.com',
      'device.geniport.com',
      undefined,
    ])('keeps the recovery window on %s', async (host) => {
      await controller.deleteAccount(USER_ID, KEY, request(host));

      const [, , , eraseNow] = deletion.requestDeletion.mock.calls[0];
      expect(eraseNow).toBe(false);
    });

    it('applies to clients that send no Idempotency-Key', async () => {
      await controller.deleteAccount(
        USER_ID,
        undefined,
        request('api-astara-dev.geniport.com'),
      );

      const [, , , eraseNow] = deletion.requestDeletion.mock.calls[0];
      expect(eraseNow).toBe(true);
    });
  });
});
