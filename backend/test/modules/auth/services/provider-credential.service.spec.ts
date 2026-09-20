// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { generateKeyPairSync } from 'crypto';

import { ProviderCredentialService } from '@/modules/auth/services/provider-credential.service';
import { mockPinoLoggers } from '../../../config/logger-stub';

/**
 * Exchanging a provider authorization code for a provider REFRESH TOKEN.
 *
 * This is the capture half of Sign in with Apple revocation (App Store Review
 * Guideline 5.1.1(v)). An `id_token` is an identity assertion and cannot be
 * exchanged for a refresh token, so an authorization code is the only input
 * that yields one — which is why this service exists at all.
 *
 * Hard rule: capture must NEVER break sign-in. Every failure mode degrades to
 * `null` (we lose future revocability for that identity) rather than throwing
 * into the auth path.
 *
 * Follows the house pattern in social-verifier.service.ts: global `fetch`,
 * `@Inject('APP_CONFIG')`, no injected HTTP client.
 */
describe('ProviderCredentialService.exchange', () => {
  let fetchSpy: jest.SpiedFunction<typeof globalThis.fetch>;

  // Apple's client_secret is a real ES256 JWT, so the Apple path only exercises
  // anything with a genuinely signable P-256 key. Generated per run — never a
  // committed key, and never a real credential.
  const { privateKey: appleSignInKey } = generateKeyPairSync('ec', {
    namedCurve: 'P-256',
    privateKeyEncoding: { type: 'pkcs8', format: 'pem' },
    publicKeyEncoding: { type: 'spki', format: 'pem' },
  });

  const fullConfig = {
    apple: {
      clientId: 'com.example.app',
      teamId: 'TEAM123456',
      keyId: 'KEY1234567',
      signInPrivateKey: appleSignInKey,
    },
    google: {
      clientId: 'google-client-id.apps.googleusercontent.com',
      clientSecret: 'google-client-secret',
    },
  };

  const buildService = async (config = fullConfig) => {
    const moduleRef = await Test.createTestingModule({
      providers: [
        ProviderCredentialService,
        { provide: 'APP_CONFIG', useValue: config },
        ...mockPinoLoggers('ProviderCredentialService'),
      ],
    }).compile();
    return moduleRef.get(ProviderCredentialService);
  };

  /** Minimal Response stand-in matching what the service reads. */
  const jsonResponse = (body: unknown, ok = true) =>
    ({
      ok,
      status: ok ? 200 : 400,
      json: async () => body,
    }) as unknown as Response;

  beforeEach(() => {
    fetchSpy = jest.spyOn(globalThis, 'fetch');
  });

  afterEach(() => {
    fetchSpy.mockRestore();
  });

  it('never reaches a token endpoint for google', async () => {
    // Only Apple is in scope: App Store Review Guideline 5.1.1(v) REQUIRES
    // revoking a Sign in with Apple grant on deletion, and Google carries no
    // equivalent obligation. Exchanging a Google code would hand us a live
    // credential we have no revoke path for — a secret stored for nothing.
    const service = await buildService();

    await expect(service.exchange('google', 'code')).resolves.toBeNull();
    expect(fetchSpy).not.toHaveBeenCalled();
  });

  it('returns the refresh token when Apple accepts the authorization code', async () => {
    fetchSpy.mockResolvedValue(
      jsonResponse({ refresh_token: 'apple-refresh-xyz' }),
    );
    const service = await buildService();

    await expect(service.exchange('apple', 'auth-code-456')).resolves.toEqual({
      refreshToken: 'apple-refresh-xyz',
    });
  });

  it('returns null instead of throwing when the provider rejects the code', async () => {
    // Capture failure must never break sign-in.
    fetchSpy.mockResolvedValue(jsonResponse({ error: 'invalid_grant' }, false));
    const service = await buildService();

    await expect(service.exchange('apple', 'stale-code')).resolves.toBeNull();
  });

  it('returns null instead of throwing when the provider call itself fails', async () => {
    fetchSpy.mockRejectedValue(new Error('network down'));
    const service = await buildService();

    await expect(service.exchange('apple', 'code')).resolves.toBeNull();
  });

  it('returns null when the provider omits a refresh token', async () => {
    // Apple returns only an access token when the code was already redeemed.
    fetchSpy.mockResolvedValue(jsonResponse({ access_token: 'only-access' }));
    const service = await buildService();

    await expect(service.exchange('apple', 'used-code')).resolves.toBeNull();
  });

  it('is inert without calling the provider when Apple config is incomplete', async () => {
    // APPLE_TEAM_ID / APPLE_KEY_ID are new OPTIONAL env vars. Until they are
    // set the exchange must be a no-op — not a boot failure, not a 500.
    const service = await buildService({
      ...fullConfig,
      apple: { ...fullConfig.apple, teamId: undefined },
    });

    await expect(service.exchange('apple', 'code')).resolves.toBeNull();
    expect(fetchSpy).not.toHaveBeenCalled();
  });

  it('never reaches a token endpoint for facebook', async () => {
    // Facebook is a supported sign-in provider but out of scope for revocation.
    const service = await buildService();

    await expect(service.exchange('facebook', 'code')).resolves.toBeNull();
    expect(fetchSpy).not.toHaveBeenCalled();
  });

  it('does not leak the raw authorization code into the returned value', async () => {
    fetchSpy.mockResolvedValue(jsonResponse({ refresh_token: 'r' }));
    const service = await buildService();

    const result = await service.exchange('apple', 'secret-code');

    expect(JSON.stringify(result)).not.toContain('secret-code');
  });
});
