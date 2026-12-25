// @ts-nocheck
import { appConfigFactory } from '@/config/app.config';
import type { ConfigService } from '@nestjs/config';

describe('appConfigFactory', () => {
  const makeConfig = (values: Record<string, unknown>) =>
    ({ get: (key: string) => values[key] }) as unknown as ConfigService;

  it('uses the same conservative scheduler budget by default and supports overrides', () => {
    expect(appConfigFactory(makeConfig({})).notifications).toEqual({
      planMaxPerTick: 10,
      calendarRefreshIntervalSeconds: 30,
    });
    expect(
      appConfigFactory(
        makeConfig({
          NOTIFICATION_PLAN_MAX_PER_TICK: 10,
          CALENDAR_CACHE_REFRESH_INTERVAL_SECONDS: 30,
        }),
      ).notifications,
    ).toEqual({
      planMaxPerTick: 10,
      calendarRefreshIntervalSeconds: 30,
    });
  });

  it('returns defaults when no env vars are set', () => {
    const config = appConfigFactory(makeConfig({}));

    expect(config.nodeEnv).toBe('development');
    expect(config.port).toBe(3000);
    expect(config.host).toBe('0.0.0.0');
    expect(config.apiPrefix).toBe('/api/v1');
    expect(config.appName).toBe('astara');
    expect(config.appVersion).toBe('1.5.0');
    expect(config.defaultLanguage).toBe('en');
    expect(config.minAppVersion).toBe('1.0.0');
    expect(config.database.host).toBe('localhost');
    expect(config.database.port).toBe(5432);
    expect(config.database.name).toBe('astara');
    expect(config.jwt.expiresIn).toBe(3600);
    expect(config.jwt.refreshTokenTtl).toBe('30d');
    expect(config.jwt.refreshExpiresIn).toBeUndefined(); // removed — dead config (Task 2)
    expect(config.auth.legacyTokenGraceEnabled).toBe(false);
    expect(config.auth.legacyBridgeUntil).toBeUndefined();
    expect(config.rateLimit.windowS).toBe(60);
    expect(config.rateLimit.maxRequests).toBe(100);
    expect(config.encryption.key).toBe('');
    expect(config.aws.region).toBe('');
    expect(config.storage.forcePathStyle).toBe(true);
    expect(config.storage.presignTtlSec).toBe(3600);
    expect(config.payment.environment).toBe('sandbox');
    expect(config.payment.gracePeriodDays).toBe(16);
    expect(config.apple.allowSandboxInProd).toBe(false);
    expect(config.stripe.successUrl).toBe('https://example.com/success');
    expect(config.stripe.cancelUrl).toBe('https://example.com/cancel');
  });

  it('defaults the account deletion grace period to 30 days in seconds', () => {
    const config = appConfigFactory(makeConfig({}));

    expect(config.accountDeletion.gracePeriodInSeconds).toBe(2592000);
  });

  it.each([15, 1296000])(
    'uses the configured account deletion grace period of %i seconds',
    (seconds) => {
      const config = appConfigFactory(
        makeConfig({ ACCOUNT_DELETION_GRACE_PERIOD_IN_SECONDS: seconds }),
      );

      expect(config.accountDeletion.gracePeriodInSeconds).toBe(seconds);
    },
  );

  it('returns env values when set', () => {
    const config = appConfigFactory(
      makeConfig({
        NODE_ENV: 'production',
        APP_PORT: 4000,
        DEFAULT_LANGUAGE: 'vi',
        MIN_APP_VERSION: '2.3.0',
        DATABASE_HOST: 'db.example.com',
        JWT_SECRET: 'my-secret',
        AWS_REGION: 'ap-southeast-1',
        PAYMENT_ENVIRONMENT: 'production',
        PAYMENT_GRACE_PERIOD_DAYS: 5,
      }),
    );

    expect(config.nodeEnv).toBe('production');
    expect(config.port).toBe(4000);
    expect(config.defaultLanguage).toBe('vi');
    expect(config.minAppVersion).toBe('2.3.0');
    expect(config.database.host).toBe('db.example.com');
    expect(config.aws.region).toBe('ap-southeast-1');
    expect(config.payment.environment).toBe('production');
    expect(config.payment.gracePeriodDays).toBe(5);
  });

  it('handles undefined optional values (APPLE_PRIVATE_KEY_BASE64)', () => {
    const config = appConfigFactory(makeConfig({}));

    expect(config.apple.privateKeyBase64).toBeUndefined();
    expect(config.apple.appAppleId).toBeUndefined();
    expect(config.google.serviceAccountJsonBase64).toBeUndefined();
    expect(config.stripe.secretKey).toBeUndefined();
    expect(config.stripe.webhookSecret).toBeUndefined();
    expect(config.aws.accessKey).toBeUndefined();
    expect(config.aws.secretKey).toBeUndefined();
  });

  it('reads the numeric App Store Connect app identifier used for IAP verification', () => {
    const config = appConfigFactory(
      makeConfig({
        APPLE_PRIVATE_KEY_BASE64: 'oauth-key',
        APPLE_APP_STORE_APPLE_ID: 123456789,
      }),
    );

    expect(config.apple.privateKeyBase64).toBe('oauth-key');
    expect(config.apple.appAppleId).toBe(123456789);
  });

  it('reads the fixed Google RTDN OIDC audience from configuration', () => {
    const config = appConfigFactory(
      makeConfig({
        GOOGLE_RTDN_OIDC_AUDIENCE:
          'https://hooks.example.com/api/v1/payments/webhooks/google',
      }),
    );

    expect(config.google.rtdnOidcAudience).toBe(
      'https://hooks.example.com/api/v1/payments/webhooks/google',
    );
  });

  it('parses AUTH_LEGACY_BRIDGE_UNTIL to a Date and passes through the grace flag', () => {
    const config = appConfigFactory(
      makeConfig({
        AUTH_LEGACY_TOKEN_GRACE_ENABLED: true,
        AUTH_LEGACY_BRIDGE_UNTIL: '2026-10-15T00:00:00Z',
      }),
    );

    expect(config.auth.legacyTokenGraceEnabled).toBe(true);
    expect(config.auth.legacyBridgeUntil).toEqual(
      new Date('2026-10-15T00:00:00Z'),
    );
  });

  it('coerces boolean config values', () => {
    const config = appConfigFactory(
      makeConfig({
        DATABASE_SYNCHRONIZE: true,
        DATABASE_LOGGING: false,
        STORAGE_FORCE_PATH_STYLE: false,
        APPLE_ALLOW_SANDBOX_IN_PROD: true,
      }),
    );

    expect(config.database.synchronize).toBe(true);
    expect(config.database.logging).toBe(false);
    expect(config.storage.forcePathStyle).toBe(false);
    expect(config.apple.allowSandboxInProd).toBe(true);
  });
});
