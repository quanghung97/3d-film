// @ts-nocheck
import { jest } from '@jest/globals';
import { AppException } from '@/common/exceptions';
import type { AppConfig } from '@/config/app.config';
import { pinoLoggerStub } from '../../../config/logger-stub';

type GoogleTicket = {
  getPayload: () => { sub?: string; email?: string };
};

type SigningKey = {
  getPublicKey: () => string;
};

type DecodedJwt = { header: { kid?: string } } | null | undefined;
type JwtPayload = { sub?: string; email?: string };

type JsonResponse = Pick<Response, 'ok' | 'json'>;

const verifyIdToken =
  jest.fn<
    (input: { idToken: string; audience: string }) => Promise<GoogleTicket>
  >();
const getSigningKey = jest.fn<(kid: string) => Promise<SigningKey>>();
const jwtDecode = jest.fn<(token: string, options?: unknown) => DecodedJwt>();
const jwtVerify =
  jest.fn<(token: string, key: string, options?: unknown) => JwtPayload>();

const fetchInputToString = (input: Parameters<typeof fetch>[0]): string => {
  if (typeof input === 'string') return input;
  if (input instanceof URL) return input.toString();
  return input.url;
};

// Mock the provider SDKs so no real network/crypto runs.
jest.unstable_mockModule('google-auth-library', () => ({
  OAuth2Client: class {
    verifyIdToken = verifyIdToken;
  },
}));
jest.unstable_mockModule('jwks-rsa', () => ({
  JwksClient: class {
    getSigningKey = getSigningKey;
  },
}));
jest.unstable_mockModule('jsonwebtoken', () => ({
  decode: jwtDecode,
  verify: jwtVerify,
}));

// Dynamic import is required so the unstable_mockModule calls above are applied
// before SocialVerifierService loads provider SDK modules.

const socialVerifierModule: typeof import('@/modules/auth/services/social-verifier.service') =
  await import('@/modules/auth/services/social-verifier.service');
const { SocialVerifierService } = socialVerifierModule;

const config = {
  apple: { clientId: 'apple.client' },
  google: { clientId: 'google.client' },
  facebook: { appId: 'fb.app', appSecret: 'fb.secret' },
} as AppConfig;

describe('SocialVerifierService', () => {
  let service: InstanceType<typeof SocialVerifierService>;

  beforeEach(() => {
    jest.clearAllMocks();
    // clearAllMocks keeps return values, so default decode to "not a JWT"
    // (the classic-token case) and let JWT tests override per-case.
    jwtDecode.mockReturnValue(undefined);
    service = new SocialVerifierService(pinoLoggerStub(), config);
  });

  it('google → extracts sub + email from a verified ticket', async () => {
    verifyIdToken.mockResolvedValue({
      getPayload: () => ({ sub: 'g-sub', email: 'g@example.com' }),
    });

    const identity = await service.verify('google', 'tok');

    expect(identity).toEqual({
      providerUserId: 'g-sub',
      email: 'g@example.com',
    });
    expect(verifyIdToken).toHaveBeenCalledWith({
      idToken: 'tok',
      audience: 'google.client',
    });
  });

  it('google → AUTH-005 when the ticket has no sub', async () => {
    verifyIdToken.mockResolvedValue({ getPayload: () => ({}) });
    await expect(service.verify('google', 'tok')).rejects.toMatchObject({
      code: 'AUTH-005',
    });
  });

  it('apple → verifies JWT against JWKS and returns sub + email', async () => {
    jwtDecode.mockReturnValue({ header: { kid: 'kid-1' } });
    getSigningKey.mockResolvedValue({
      getPublicKey: () => 'PUBLIC_KEY',
    });
    jwtVerify.mockReturnValue({
      sub: 'a-sub',
      email: 'a@example.com',
    });

    const identity = await service.verify('apple', 'apple-jwt');

    expect(identity).toEqual({
      providerUserId: 'a-sub',
      email: 'a@example.com',
    });
    expect(getSigningKey).toHaveBeenCalledWith('kid-1');
  });

  it('apple → AUTH-005 when the token header has no kid', async () => {
    jwtDecode.mockReturnValue(null);
    await expect(service.verify('apple', 'bad')).rejects.toMatchObject({
      code: 'AUTH-005',
    });
  });

  it('facebook → Limited Login JWT is verified against JWKS (no Graph call)', async () => {
    // A JWT token (has a kid header) is iOS Limited Login → JWKS path, never
    // the classic debug_token/Graph fetch.
    jwtDecode.mockReturnValue({ header: { kid: 'fb-kid' } });
    getSigningKey.mockResolvedValue({
      getPublicKey: () => 'FB_PUBLIC_KEY',
    });
    jwtVerify.mockReturnValue({ sub: 'fb-sub', email: 'f@example.com' });
    const fetchSpy = jest.spyOn(globalThis, 'fetch');

    const identity = await service.verify('facebook', 'header.payload.sig');

    expect(identity).toEqual({
      providerUserId: 'fb-sub',
      email: 'f@example.com',
    });
    expect(getSigningKey).toHaveBeenCalledWith('fb-kid');
    // Enforces audience = our app id and Facebook issuer.
    expect(jwtVerify).toHaveBeenCalledWith(
      'header.payload.sig',
      'FB_PUBLIC_KEY',
      {
        algorithms: ['RS256'],
        audience: 'fb.app',
        issuer: 'https://www.facebook.com',
      },
    );
    expect(fetchSpy).not.toHaveBeenCalled();
    fetchSpy.mockRestore();
  });

  it('facebook → Limited Login JWT may return no email', async () => {
    jwtDecode.mockReturnValue({ header: { kid: 'fb-kid' } });
    getSigningKey.mockResolvedValue({
      getPublicKey: () => 'FB_PUBLIC_KEY',
    });
    jwtVerify.mockReturnValue({ sub: 'fb-sub' });

    const identity = await service.verify('facebook', 'header.payload.sig');

    expect(identity).toEqual({ providerUserId: 'fb-sub', email: undefined });
  });

  it('facebook → classic access token (no kid) still uses debug_token then /me', async () => {
    // First call: debug_token → token is valid AND issued for OUR app.
    // Second call: /me → id + email.
    const fetchSpy = jest
      .spyOn(globalThis, 'fetch')
      .mockResolvedValueOnce({
        ok: true,
        json: async () => ({ data: { is_valid: true, app_id: 'fb.app' } }),
      } as JsonResponse)
      .mockResolvedValueOnce({
        ok: true,
        json: async () => ({ id: 'fb-id', email: 'f@example.com' }),
      } as JsonResponse);

    const identity = await service.verify('facebook', 'fb-token');

    expect(identity).toEqual({
      providerUserId: 'fb-id',
      email: 'f@example.com',
    });
    const debugUrl = fetchInputToString(fetchSpy.mock.calls[0][0]);
    expect(debugUrl).toContain('debug_token');
    expect(debugUrl).toContain('input_token=');
    const meUrl = fetchInputToString(fetchSpy.mock.calls[1][0]);
    expect(meUrl).toContain('appsecret_proof=');
    fetchSpy.mockRestore();
  });

  it('facebook → classic access token may return no email', async () => {
    const fetchSpy = jest
      .spyOn(globalThis, 'fetch')
      .mockResolvedValueOnce({
        ok: true,
        json: async () => ({ data: { is_valid: true, app_id: 'fb.app' } }),
      } as JsonResponse)
      .mockResolvedValueOnce({
        ok: true,
        json: async () => ({ id: 'fb-id' }),
      } as JsonResponse);

    const identity = await service.verify('facebook', 'fb-token');

    expect(identity).toEqual({ providerUserId: 'fb-id', email: undefined });
    fetchSpy.mockRestore();
  });

  it('facebook → AUTH-005 when debug_token app_id is a DIFFERENT app (token spoofing)', async () => {
    const fetchSpy = jest.spyOn(globalThis, 'fetch').mockResolvedValueOnce({
      ok: true,
      json: async () => ({
        data: { is_valid: true, app_id: 'someone-elses-app' },
      }),
    } as JsonResponse);

    await expect(service.verify('facebook', 'fb-token')).rejects.toMatchObject({
      code: 'AUTH-005',
    });
    // Must reject BEFORE ever calling /me.
    expect(fetchSpy).toHaveBeenCalledTimes(1);
    fetchSpy.mockRestore();
  });

  it('facebook → AUTH-005 when debug_token says is_valid=false', async () => {
    const fetchSpy = jest.spyOn(globalThis, 'fetch').mockResolvedValueOnce({
      ok: true,
      json: async () => ({ data: { is_valid: false, app_id: 'fb.app' } }),
    } as JsonResponse);

    await expect(service.verify('facebook', 'fb-token')).rejects.toMatchObject({
      code: 'AUTH-005',
    });
    fetchSpy.mockRestore();
  });

  it('facebook → AUTH-005 when /me responds non-ok', async () => {
    const fetchSpy = jest
      .spyOn(globalThis, 'fetch')
      .mockResolvedValueOnce({
        ok: true,
        json: async () => ({ data: { is_valid: true, app_id: 'fb.app' } }),
      } as JsonResponse)
      .mockResolvedValueOnce({ ok: false } as JsonResponse);

    await expect(service.verify('facebook', 'fb-token')).rejects.toMatchObject({
      code: 'AUTH-005',
    });
    fetchSpy.mockRestore();
  });

  it('unknown provider → AUTH-005 (exhaustive switch, fail-loud)', async () => {
    await expect(service.verify('myspace', 'tok')).rejects.toMatchObject({
      code: 'AUTH-005',
    });
  });

  it('wraps an unexpected provider error as AUTH-005', async () => {
    verifyIdToken.mockRejectedValue(new Error('network blip'));
    await expect(service.verify('google', 'tok')).rejects.toBeInstanceOf(
      AppException,
    );
    await expect(service.verify('google', 'tok')).rejects.toMatchObject({
      code: 'AUTH-005',
    });
  });
});
