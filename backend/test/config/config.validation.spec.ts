// @ts-nocheck
import 'reflect-metadata';
import { validate } from '@/config/config.validation';

const fullValidFixture = {
  ENCRYPTION_KEY: 'a'.repeat(64), // 64 hex chars = 32 bytes
  JWT_SECRET: 'my-super-secret-jwt-key-minimum-32-chars',
  JWT_REFRESH_SECRET: 'my-super-refresh-secret-jwt-key-minimum-32-chars',
  STORAGE_ENDPOINT: 'http://localhost:9000',
  STORAGE_REGION: 'us-east-1',
  STORAGE_ACCESS_KEY: 'minioadmin',
  STORAGE_SECRET_KEY: 'minioadmin',
  STORAGE_BUCKET: 'genie-media',
  FIREBASE_CREDENTIALS_BASE64: 'eyJ0ZXN0IjoidmFsdWUifQ==',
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

describe('config.validation - STORAGE_* fields', () => {
  it('validates successfully with all STORAGE_* vars present', () => {
    expect(() => validate({ ...fullValidFixture })).not.toThrow();
  });

  it('throws when STORAGE_ENDPOINT is missing', () => {
    expect(() => validate(fixtureWithout('STORAGE_ENDPOINT'))).toThrow();
  });

  it('passes when STORAGE_ACCESS_KEY is absent (optional, IAM role fallback)', () => {
    expect(() => validate(fixtureWithout('STORAGE_ACCESS_KEY'))).not.toThrow();
  });

  it('passes when STORAGE_SECRET_KEY is absent (optional, IAM role fallback)', () => {
    expect(() => validate(fixtureWithout('STORAGE_SECRET_KEY'))).not.toThrow();
  });

  it('throws when STORAGE_BUCKET is missing', () => {
    expect(() => validate(fixtureWithout('STORAGE_BUCKET'))).toThrow();
  });

  it('passes when STORAGE_REGION is absent (optional, uses default)', () => {
    const result = validate(fixtureWithout('STORAGE_REGION'));
    expect(result.STORAGE_REGION).toBe('us-east-1');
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
