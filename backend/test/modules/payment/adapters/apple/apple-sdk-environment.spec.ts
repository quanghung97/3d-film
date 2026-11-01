// @ts-nocheck
import { jest } from '@jest/globals';
import {
  Environment,
  SignedDataVerifier,
  VerificationStatus,
} from '@apple/app-store-server-library';

// Keep the real SDK identity/environment checks; replace only cryptographic
// transport with an already authenticated fixture. No network or purchases.
describe('Apple SDK notification identity ordering', () => {
  it.each([undefined, 999])(
    'validates Sandbox without production numeric ID %s',
    async (appAppleId) => {
      const payload = {
        data: {
          bundleId: 'com.example.test',
          appAppleId,
          environment: Environment.SANDBOX,
        },
      };
      const production = new SignedDataVerifier(
        [],
        false,
        Environment.PRODUCTION,
        'com.example.test',
        123,
      );
      const sandbox = new SignedDataVerifier(
        [],
        false,
        Environment.SANDBOX,
        'com.example.test',
      );
      jest.spyOn(production, 'verifyJWT').mockResolvedValue(payload);
      jest.spyOn(sandbox, 'verifyJWT').mockResolvedValue(payload);
      await expect(
        production.verifyAndDecodeNotification('fixture'),
      ).rejects.toMatchObject({
        status: VerificationStatus.INVALID_APP_IDENTIFIER,
      });
      await expect(
        sandbox.verifyAndDecodeNotification('fixture'),
      ).resolves.toBe(payload);
      payload.data.environment = Environment.PRODUCTION;
      await expect(
        sandbox.verifyAndDecodeNotification('fixture'),
      ).rejects.toMatchObject({
        status: VerificationStatus.INVALID_ENVIRONMENT,
      });
      await expect(
        production.verifyAndDecodeNotification('fixture'),
      ).rejects.toMatchObject({
        status: VerificationStatus.INVALID_APP_IDENTIFIER,
      });
      payload.data.bundleId = 'other.bundle';
      await expect(
        sandbox.verifyAndDecodeNotification('fixture'),
      ).rejects.toMatchObject({
        status: VerificationStatus.INVALID_APP_IDENTIFIER,
      });
    },
  );
});
