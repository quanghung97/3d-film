// @ts-nocheck
import 'reflect-metadata';
import { validate } from '@/config/config.validation';
import { Language } from '@common/enums';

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
  QUOTA_ALIAS_HMAC_SECRET: 'b'.repeat(64),
  AWS_REGION: 'ap-southeast-1',
};

type FixtureKey = keyof typeof fullValidFixture;

const fixtureWithout = (...keys: FixtureKey[]): Record<string, unknown> => {
  const fixture: Record<string, unknown> = { ...fullValidFixture };
  for (const key of keys) {
    delete fixture[key];
  }
  return fixture;
};

describe('notification scheduler budget', () => {
  it('parses per-environment limits', () => {
    const config = validate({
      ...fullValidFixture,
      NOTIFICATION_PLAN_MAX_PER_TICK: '10',
      CALENDAR_CACHE_REFRESH_INTERVAL_SECONDS: '30',
    });
    expect(config.NOTIFICATION_PLAN_MAX_PER_TICK).toBe(10);
    expect(config.CALENDAR_CACHE_REFRESH_INTERVAL_SECONDS).toBe(30);
  });
  it.each([
    ['NOTIFICATION_PLAN_MAX_PER_TICK', '0'],
    ['NOTIFICATION_PLAN_MAX_PER_TICK', '101'],
    ['CALENDAR_CACHE_REFRESH_INTERVAL_SECONDS', '2'],
    ['CALENDAR_CACHE_REFRESH_INTERVAL_SECONDS', '301'],
  ])('rejects invalid %s=%s', (key, value) => {
    expect(() => validate({ ...fullValidFixture, [key]: value })).toThrow(key);
  });
});

describe('config.validation - public bootstrap configuration', () => {
  it('preserves the existing bootstrap defaults when the optional env vars are absent', () => {
    const result = validate({ ...fullValidFixture });

    expect(result.DEFAULT_LANGUAGE).toBe('en');
    expect(result.MIN_APP_VERSION).toBe('1.0.0');
  });

  it.each(Object.values(Language))(
    'accepts the supported bootstrap language %s',
    (language) => {
      const result = validate({
        ...fullValidFixture,
        DEFAULT_LANGUAGE: language,
        MIN_APP_VERSION: '2.3.0',
      });

      expect(result.DEFAULT_LANGUAGE).toBe(language);
      expect(result.MIN_APP_VERSION).toBe('2.3.0');
    },
  );

  it.each(['', 'sv'])(
    'rejects the unsupported bootstrap language %j',
    (language) => {
      expect(() =>
        validate({ ...fullValidFixture, DEFAULT_LANGUAGE: language }),
      ).toThrow(/DEFAULT_LANGUAGE/);
    },
  );

  it('rejects an empty minimum app version', () => {
    expect(() =>
      validate({ ...fullValidFixture, MIN_APP_VERSION: '' }),
    ).toThrow(/MIN_APP_VERSION/);
  });
});

describe('config.validation - Apple Sandbox isolation', () => {
  it.each([
    ['false', false],
    ['true', true],
    [false, false],
    [true, true],
  ])('strictly parses %j as %j', (value, expected) => {
    expect(
      validate({ ...fullValidFixture, APPLE_ALLOW_SANDBOX_IN_PROD: value })
        .APPLE_ALLOW_SANDBOX_IN_PROD,
    ).toBe(expected);
  });

  it.each(['0', '1', 'yes', '', 'FALSE'])(
    'rejects ambiguous opt-in %j',
    (value) => {
      expect(() =>
        validate({ ...fullValidFixture, APPLE_ALLOW_SANDBOX_IN_PROD: value }),
      ).toThrow(/APPLE_ALLOW_SANDBOX_IN_PROD/);
    },
  );
});

describe('config.validation - validate()', () => {
  it('rejects missing or empty AWS_REGION', () => {
    expect(() => validate(fixtureWithout('AWS_REGION'))).toThrow(/AWS_REGION/);
    expect(() => validate({ ...fullValidFixture, AWS_REGION: '' })).toThrow(
      /AWS_REGION/,
    );
  });

  it('throws when ENCRYPTION_KEY is missing', () => {
    expect(() => validate(fixtureWithout('ENCRYPTION_KEY'))).toThrow();
  });

  it('throws when JWT_SECRET is missing', () => {
    expect(() => validate(fixtureWithout('JWT_SECRET'))).toThrow();
  });

  it('throws when QUOTA_ALIAS_HMAC_SECRET is missing', () => {
    expect(() => validate(fixtureWithout('QUOTA_ALIAS_HMAC_SECRET'))).toThrow();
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

describe('config.validation - account deletion grace period', () => {
  it('defaults to 30 days in seconds when omitted', () => {
    const result = validate({ ...fullValidFixture });

    expect(result.ACCOUNT_DELETION_GRACE_PERIOD_IN_SECONDS).toBe(2592000);
  });

  it.each(['15', '1296000'])(
    'converts the configured seconds %s to a number',
    (seconds) => {
      const result = validate({
        ...fullValidFixture,
        ACCOUNT_DELETION_GRACE_PERIOD_IN_SECONDS: seconds,
      });

      expect(result.ACCOUNT_DELETION_GRACE_PERIOD_IN_SECONDS).toBe(
        Number(seconds),
      );
    },
  );

  it.each(['', 'abc', '0', '-1', '1.5', 'Infinity'])(
    'rejects invalid duration %j at startup',
    (seconds) => {
      expect(() =>
        validate({
          ...fullValidFixture,
          ACCOUNT_DELETION_GRACE_PERIOD_IN_SECONDS: seconds,
        }),
      ).toThrow(/ACCOUNT_DELETION_GRACE_PERIOD_IN_SECONDS/);
    },
  );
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

describe('config.validation - Apple Store configuration', () => {
  it('keeps Apple Store config absent at boot while bundle/package configuration remains valid', () => {
    expect(() =>
      validate({
        ...fullValidFixture,
        APPLE_BUNDLE_ID: 'com.example.astara',
        GOOGLE_PACKAGE_NAME: 'com.example.astara',
      }),
    ).not.toThrow();
  });

  it('accepts just APPLE_BUNDLE_ID in sandbox, without an app ID', () => {
    expect(() =>
      validate({
        ...fullValidFixture,
        APPLE_BUNDLE_ID: 'com.example.astara',
      }),
    ).not.toThrow();
  });

  it('requires APPLE_APP_STORE_APPLE_ID in production once APPLE_BUNDLE_ID is set', () => {
    expect(() =>
      validate({
        ...fullValidFixture,
        APPLE_BUNDLE_ID: 'com.example.astara',
        PAYMENT_ENVIRONMENT: 'production',
      }),
    ).toThrow(/APPLE_APP_STORE_APPLE_ID/);
    expect(() =>
      validate({
        ...fullValidFixture,
        APPLE_BUNDLE_ID: 'com.example.astara',
        PAYMENT_ENVIRONMENT: 'production',
        APPLE_APP_STORE_APPLE_ID: '123456789',
      }),
    ).not.toThrow();
  });

  it('does not require an app ID in production when APPLE_BUNDLE_ID is unset', () => {
    expect(() =>
      validate({
        ...fullValidFixture,
        PAYMENT_ENVIRONMENT: 'production',
      }),
    ).not.toThrow();
  });

  it('rejects malformed configured Google service-account credentials without exposing them', () => {
    const secret = 'not-a-service-account-secret';

    expect(() =>
      validate({
        ...fullValidFixture,
        GOOGLE_PACKAGE_NAME: 'com.example.astara',
        GOOGLE_SERVICE_ACCOUNT_JSON_BASE64: secret,
        GOOGLE_RTDN_OIDC_AUDIENCE: 'https://example.com/webhooks/google',
      }),
    ).toThrow(/GOOGLE_SERVICE_ACCOUNT_JSON_BASE64/);
    expect(() =>
      validate({
        ...fullValidFixture,
        GOOGLE_PACKAGE_NAME: 'com.example.astara',
        GOOGLE_SERVICE_ACCOUNT_JSON_BASE64: secret,
        GOOGLE_RTDN_OIDC_AUDIENCE: 'https://example.com/webhooks/google',
      }),
    ).not.toThrow(secret);
  });

  it('accepts complete Google Store credentials', () => {
    expect(() =>
      validate({
        ...fullValidFixture,
        GOOGLE_PACKAGE_NAME: 'com.example.astara',
        GOOGLE_SERVICE_ACCOUNT_JSON_BASE64: Buffer.from(
          JSON.stringify({
            client_email: 'store@example.iam.gserviceaccount.com',
            private_key: 'private-key',
          }),
        ).toString('base64'),
        GOOGLE_RTDN_OIDC_AUDIENCE: 'https://example.com/webhooks/google',
      }),
    ).not.toThrow();
  });
});

describe('config.validation - Auth session enforcement (Task 2)', () => {
  it('defaults AUTH_LEGACY_TOKEN_GRACE_ENABLED to false and AUTH_LEGACY_BRIDGE_UNTIL to empty', () => {
    const result = validate({ ...fullValidFixture });
    expect(result.AUTH_LEGACY_TOKEN_GRACE_ENABLED).toBe(false);
    expect(result.AUTH_LEGACY_BRIDGE_UNTIL).toBe('');
  });

  it('coerces AUTH_LEGACY_TOKEN_GRACE_ENABLED string to boolean', () => {
    const result = validate({
      ...fullValidFixture,
      AUTH_LEGACY_TOKEN_GRACE_ENABLED: 'true',
    });
    expect(typeof result.AUTH_LEGACY_TOKEN_GRACE_ENABLED).toBe('boolean');
    expect(result.AUTH_LEGACY_TOKEN_GRACE_ENABLED).toBe(true);
  });

  it('does not throw when JWT_REFRESH_EXPIRATION is absent (removed — dead config)', () => {
    expect(() => validate({ ...fullValidFixture })).not.toThrow();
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
