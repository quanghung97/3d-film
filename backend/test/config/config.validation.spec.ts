// @ts-nocheck
import 'reflect-metadata';
import { validate } from '@/config/config.validation';

const fullValidFixture = {
  ENCRYPTION_KEY: 'a'.repeat(64), // 64 hex chars = 32 bytes
  JWT_SECRET: 'my-super-secret-jwt-key-minimum-32-chars',
  JWT_REFRESH_SECRET: 'my-super-refresh-secret-jwt-key-minimum-32-chars',
  STORAGE_ENDPOINT: 'http://localhost:9000',
  STORAGE_BUCKET: 'genie-media',
  FIREBASE_CREDENTIALS_BASE64: 'eyJ0ZXN0IjoidmFsdWUifQ==',
  GRPC_TARGET_HOST: 'grpc.vedic.example.com',
  PARTNER_API_KEY: 'test-partner-api-key',
  REST_TARGET_BASE_URL: 'https://rest.vedic.example.com',
};

type FixtureKey = keyof typeof fullValidFixture;

const fixtureWithout = (...keys: FixtureKey[]): Record<string, unknown> => {
  const fixture: Record<string, unknown> = { ...fullValidFixture };
  for (const key of keys) {
    delete fixture[key];
  }
  return fixture;
};

describe('config.validation - validate()', () => {
  it('throws when ENCRYPTION_KEY is missing', () => {
    expect(() => validate(fixtureWithout('ENCRYPTION_KEY'))).toThrow();
  });

  it('throws when JWT_SECRET is missing', () => {
    expect(() => validate(fixtureWithout('JWT_SECRET'))).toThrow();
  });

  it('does not throw with a full valid fixture', () => {
    expect(() => validate({ ...fullValidFixture })).not.toThrow();
  });

  it('coerces APP_PORT string to number', () => {
    const result = validate({ ...fullValidFixture, APP_PORT: '4000' });
    expect(typeof result.APP_PORT).toBe('number');
    expect(result.APP_PORT).toBe(4000);
  });

  it('throws when ENCRYPTION_KEY is too short (not 64 hex chars)', () => {
    expect(() =>
      validate({ ...fullValidFixture, ENCRYPTION_KEY: 'tooshort' }),
    ).toThrow();
  });
});

describe('config.validation - FIREBASE_CREDENTIALS_BASE64 (optional)', () => {
  it('passes when FIREBASE_CREDENTIALS_BASE64 is absent (optional, Firebase gracefully skips)', () => {
    expect(() =>
      validate(fixtureWithout('FIREBASE_CREDENTIALS_BASE64')),
    ).not.toThrow();
  });

  it('accepts empty string FIREBASE_CREDENTIALS_BASE64', () => {
    expect(() =>
      validate({ ...fullValidFixture, FIREBASE_CREDENTIALS_BASE64: '' }),
    ).not.toThrow();
  });
});

describe('config.validation - Apple App Store Server API credentials', () => {
  it('keeps Apple Server API credentials optional at boot for lazy Store claims', () => {
    expect(() => validate({ ...fullValidFixture })).not.toThrow();
  });

  it('accepts all three separately named Apple Server API credentials', () => {
    expect(() =>
      validate({
        ...fullValidFixture,
        APPLE_APP_STORE_ISSUER_ID: 'issuer-id',
        APPLE_APP_STORE_KEY_ID: 'key-id',
        APPLE_APP_STORE_PRIVATE_KEY_BASE64: 'server-api-key',
      }),
    ).not.toThrow();
  });

  it('accepts a numeric Apple app identifier and rejects a non-numeric value', () => {
    expect(() =>
      validate({ ...fullValidFixture, APPLE_APP_STORE_APPLE_ID: '123456789' }),
    ).not.toThrow();
    expect(() =>
      validate({ ...fullValidFixture, APPLE_APP_STORE_APPLE_ID: 'not-a-number' }),
    ).toThrow();
  });
});

describe('config.validation - STORAGE_* fields', () => {
  it('validates successfully with all STORAGE_* vars present', () => {
    expect(() => validate({ ...fullValidFixture })).not.toThrow();
  });

  it('throws when STORAGE_ENDPOINT is missing', () => {
    expect(() => validate(fixtureWithout('STORAGE_ENDPOINT'))).toThrow();
  });

  it('throws when STORAGE_BUCKET is missing', () => {
    expect(() => validate(fixtureWithout('STORAGE_BUCKET'))).toThrow();
  });

  it('passes with defaults when STORAGE_* optional fields are absent', () => {
    const result = validate(
      fixtureWithout('STORAGE_FORCE_PATH_STYLE', 'STORAGE_PRESIGN_TTL_SEC'),
    );
    expect(result.STORAGE_FORCE_PATH_STYLE).toBe(true);
    expect(result.STORAGE_PRESIGN_TTL_SEC).toBe(3600);
  });

  it('coerces STORAGE_FORCE_PATH_STYLE boolean false correctly', () => {
    const result = validate({
      ...fullValidFixture,
      STORAGE_FORCE_PATH_STYLE: false,
    });
    expect(typeof result.STORAGE_FORCE_PATH_STYLE).toBe('boolean');
    expect(result.STORAGE_FORCE_PATH_STYLE).toBe(false);
  });

  it('coerces STORAGE_PRESIGN_TTL_SEC string to number', () => {
    const result = validate({
      ...fullValidFixture,
      STORAGE_PRESIGN_TTL_SEC: '7200',
    });
    expect(typeof result.STORAGE_PRESIGN_TTL_SEC).toBe('number');
    expect(result.STORAGE_PRESIGN_TTL_SEC).toBe(7200);
  });
});
