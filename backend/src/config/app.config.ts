import { ConfigService } from '@nestjs/config';

import { Language, PaymentEnvironment } from '@common/enums';

export interface AppConfig {
  nodeEnv: string;
  port: number;
  host: string;
  apiPrefix: string;
  appName: string;
  appVersion: string;
  /** Default UI language served by the public bootstrap config. */
  defaultLanguage: Language;
  /** Minimum client app version advertised by the bootstrap config. */
  minAppVersion: string;

  // Database
  database: {
    type: string;
    host: string;
    port: number;
    user: string;
    password: string;
    name: string;
    synchronize: boolean;
    logging: boolean;
    poolMin: number;
    poolMax: number;
  };

  // Notification planning and calendar preparation
  notifications: {
    planMaxPerTick: number;
    calendarRefreshIntervalSeconds: number;
  };

  // JWT
  jwt: {
    secret: string;
    refreshSecret: string;
    expiresIn: number;
    refreshTokenTtl: string;
  };

  // Auth session enforcement (permanent account deletion, Task 2)
  auth: {
    /** Legacy access-token grace — see api-contract reference §2. */
    legacyTokenGraceEnabled: boolean;
    /** End of the one-time legacy refresh-token bridge window — §3. `undefined` = bridge closed. */
    legacyBridgeUntil: Date | undefined;
  };

  // Rate limiting
  rateLimit: {
    windowS: number;
    maxRequests: number;
    authMax: number;
  };

  // Logging
  logging: {
    level: string;
  };

  // Encryption
  encryption: {
    key: string;
  };

  // Quota subject identity (permanent account deletion, Task 3/3c)
  quota: {
    aliasHmacSecret: string;
    mergeLedgerDays: number;
  };

  // Permanent account deletion
  accountDeletion: {
    /** Recovery window in seconds; exactly 15 opts into immediate erasure. */
    gracePeriodInSeconds: number;
    /** Master switch for the DESTRUCTIVE purge. Off until Task 3a is reviewed. */
    purgeEnabled: boolean;
    /** Rollback lever for server-side session enforcement. */
    sessionEnforcementEnabled: boolean;
  };

  // Apple (OAuth + IAP)
  apple: {
    clientId: string;
    privateKeyBase64: string | undefined;
    /** Team/key ids + decoded .p8, used to sign the Sign in with Apple
     * client_secret for authorization-code exchange and token revocation. */
    teamId: string | undefined;
    keyId: string | undefined;
    signInPrivateKey: string | undefined;
    appAppleId: number | undefined;
    bundleId: string;
    allowSandboxInProd: boolean;
  };

  // Google (OAuth + Play Billing)
  google: {
    clientId: string;
    packageName: string;
    serviceAccountJsonBase64: string | undefined;
    rtdnOidcAudience: string | undefined;
  };

  // Facebook
  facebook: {
    appId: string;
    appSecret: string;
  };

  // Stripe
  stripe: {
    secretKey: string | undefined;
    webhookSecret: string | undefined;
    successUrl: string;
    cancelUrl: string;
  };

  // Firebase Admin (base64-encoded JSON credentials)
  firebase: {
    credentialsBase64: string;
  };

  // AWS (shared credentials/region for SQS + Storage)
  aws: {
    region: string;
    accessKey: string | undefined;
    secretKey: string | undefined;
  };

  // Storage (S3/MinIO) — credentials/region come from `aws` above
  storage: {
    endpoint: string;
    bucket: string;
    forcePathStyle: boolean;
    presignTtlSec: number;
  };

  // Payment
  payment: {
    environment: PaymentEnvironment;
    gracePeriodDays: number;
  };

  // Entitlement ticket (ES256 offline verification)
  entitlement: {
    signingKeys: Record<string, string>;
    activeKid: string;
    ticketTtlDays: number;
  };

  // Vedic partner client (core-vedic/backend)
  vedic: {
    grpcHost: string;
    grpcPort: number;
    grpcUseTls: boolean;
    partnerApiKey: string;
    restBaseUrl: string;
    // HIGH-25: explicit timeouts for every synchronous core-vedic call
    // (report2.md §5.11) — REST/unary are fast non-generation calls (hard
    // deadline); streaming is LLM generation, so it gets an IDLE timeout
    // (resets per received event) instead of a total-duration cap.
    restTimeoutMs: number;
    grpcUnaryTimeoutMs: number;
    grpcStreamIdleTimeoutMs: number;
  };
}

const getEnvVar = <T = unknown>(
  configService: ConfigService<Record<string, unknown>>,
  key: string,
  defaultValue: T,
): T => {
  return configService.get<T>(key) ?? defaultValue;
};

export const appConfigFactory = (
  configService: ConfigService<Record<string, unknown>>,
): AppConfig => {
  return {
    nodeEnv: getEnvVar(configService, 'NODE_ENV', 'development'),
    port: getEnvVar(configService, 'APP_PORT', 3000),
    host: getEnvVar(configService, 'APP_HOST', '0.0.0.0'),
    apiPrefix: getEnvVar(configService, 'API_PREFIX', '/api/v1'),
    appName: getEnvVar(configService, 'APP_NAME', 'astara'),
    appVersion: getEnvVar(configService, 'APP_VERSION', '1.5.0'),
    defaultLanguage: getEnvVar(configService, 'DEFAULT_LANGUAGE', Language.EN),
    minAppVersion: getEnvVar(configService, 'MIN_APP_VERSION', '1.0.0'),

    database: {
      type: getEnvVar(configService, 'DATABASE_TYPE', 'postgres'),
      host: getEnvVar(configService, 'DATABASE_HOST', 'localhost'),
      port: getEnvVar(configService, 'DATABASE_PORT', 5432),
      user: getEnvVar(configService, 'DATABASE_USER', 'postgres'),
      password: getEnvVar(configService, 'DATABASE_PASSWORD', 'postgres'),
      name: getEnvVar(configService, 'DATABASE_NAME', 'astara'),
      synchronize: getEnvVar(configService, 'DATABASE_SYNCHRONIZE', false),
      logging: getEnvVar(configService, 'DATABASE_LOGGING', false),
      poolMin: getEnvVar(configService, 'DATABASE_POOL_MIN', 2),
      poolMax: getEnvVar(configService, 'DATABASE_POOL_MAX', 10),
    },

    notifications: {
      planMaxPerTick: getEnvVar(
        configService,
        'NOTIFICATION_PLAN_MAX_PER_TICK',
        10,
      ),
      calendarRefreshIntervalSeconds: getEnvVar(
        configService,
        'CALENDAR_CACHE_REFRESH_INTERVAL_SECONDS',
        30,
      ),
    },

    jwt: {
      secret: getEnvVar(configService, 'JWT_SECRET', ''),
      refreshSecret: getEnvVar(configService, 'JWT_REFRESH_SECRET', ''),
      expiresIn: getEnvVar(configService, 'JWT_ACCESS_EXPIRATION', 3600),
      refreshTokenTtl: getEnvVar(configService, 'JWT_REFRESH_TOKEN_TTL', '30d'),
    },

    auth: {
      legacyTokenGraceEnabled: getEnvVar(
        configService,
        'AUTH_LEGACY_TOKEN_GRACE_ENABLED',
        false,
      ),
      legacyBridgeUntil: (() => {
        const raw = getEnvVar<string>(
          configService,
          'AUTH_LEGACY_BRIDGE_UNTIL',
          '',
        );
        return raw ? new Date(raw) : undefined;
      })(),
    },

    rateLimit: {
      windowS: getEnvVar(configService, 'RATE_LIMIT_WINDOW_S', 60),
      maxRequests: getEnvVar(configService, 'RATE_LIMIT_MAX_REQUESTS', 100),
      authMax: getEnvVar(configService, 'RATE_LIMIT_AUTH_MAX', 5),
    },

    logging: {
      level: getEnvVar(configService, 'LOG_LEVEL', 'info'),
    },

    encryption: {
      key: getEnvVar(configService, 'ENCRYPTION_KEY', ''),
    },

    quota: {
      aliasHmacSecret: getEnvVar(configService, 'QUOTA_ALIAS_HMAC_SECRET', ''),
      mergeLedgerDays: getEnvVar(configService, 'QUOTA_MERGE_LEDGER_DAYS', 35),
    },

    accountDeletion: {
      gracePeriodInSeconds: getEnvVar(
        configService,
        'ACCOUNT_DELETION_GRACE_PERIOD_IN_SECONDS',
        30 * 24 * 60 * 60,
      ),
      // Defaults false. Stays false until the Task 3a production discovery has
      // been reviewed and every UNRESOLVABLE infrastructure shape triaged.
      purgeEnabled: getEnvVar(configService, 'ACCOUNT_PURGE_ENABLED', false),
      sessionEnforcementEnabled: getEnvVar(
        configService,
        'AUTH_SESSION_ENFORCEMENT_ENABLED',
        true,
      ),
    },

    apple: {
      clientId: getEnvVar(configService, 'APPLE_CLIENT_ID', ''),
      privateKeyBase64: getEnvVar<string | undefined>(
        configService,
        'APPLE_PRIVATE_KEY_BASE64',
        undefined,
      ),
      teamId: getEnvVar<string | undefined>(
        configService,
        'APPLE_TEAM_ID',
        undefined,
      ),
      keyId: getEnvVar<string | undefined>(
        configService,
        'APPLE_KEY_ID',
        undefined,
      ),
      // APPLE_PRIVATE_KEY_BASE64 was previously loaded but never read by any
      // service. Decode it once here so the Sign in with Apple flows consume a
      // PEM.
      signInPrivateKey: (() => {
        const encoded = getEnvVar<string | undefined>(
          configService,
          'APPLE_PRIVATE_KEY_BASE64',
          undefined,
        );
        return encoded
          ? Buffer.from(encoded, 'base64').toString('utf-8')
          : undefined;
      })(),
      appAppleId: getEnvVar<number | undefined>(
        configService,
        'APPLE_APP_STORE_APPLE_ID',
        undefined,
      ),
      bundleId: getEnvVar(configService, 'APPLE_BUNDLE_ID', ''),
      allowSandboxInProd: getEnvVar(
        configService,
        'APPLE_ALLOW_SANDBOX_IN_PROD',
        false,
      ),
    },

    google: {
      clientId: getEnvVar(configService, 'GOOGLE_CLIENT_ID', ''),
      packageName: getEnvVar(configService, 'GOOGLE_PACKAGE_NAME', ''),
      serviceAccountJsonBase64: getEnvVar<string | undefined>(
        configService,
        'GOOGLE_SERVICE_ACCOUNT_JSON_BASE64',
        undefined,
      ),
      rtdnOidcAudience: getEnvVar<string | undefined>(
        configService,
        'GOOGLE_RTDN_OIDC_AUDIENCE',
        undefined,
      ),
    },

    facebook: {
      appId: getEnvVar(configService, 'FACEBOOK_APP_ID', ''),
      appSecret: getEnvVar(configService, 'FACEBOOK_APP_SECRET', ''),
    },

    stripe: {
      secretKey: getEnvVar<string | undefined>(
        configService,
        'STRIPE_SECRET_KEY',
        undefined,
      ),
      webhookSecret: getEnvVar<string | undefined>(
        configService,
        'STRIPE_WEBHOOK_SECRET',
        undefined,
      ),
      successUrl: getEnvVar(
        configService,
        'STRIPE_SUCCESS_URL',
        'https://example.com/success',
      ),
      cancelUrl: getEnvVar(
        configService,
        'STRIPE_CANCEL_URL',
        'https://example.com/cancel',
      ),
    },

    firebase: {
      credentialsBase64: getEnvVar(
        configService,
        'FIREBASE_CREDENTIALS_BASE64',
        '',
      ),
    },

    aws: {
      region: getEnvVar(configService, 'AWS_REGION', ''),
      accessKey: getEnvVar<string | undefined>(
        configService,
        'AWS_ACCESS_KEY_ID',
        undefined,
      ),
      secretKey: getEnvVar<string | undefined>(
        configService,
        'AWS_SECRET_ACCESS_KEY',
        undefined,
      ),
    },

    storage: {
      endpoint: getEnvVar(configService, 'STORAGE_ENDPOINT', ''),
      bucket: getEnvVar(configService, 'STORAGE_BUCKET', ''),
      forcePathStyle: getEnvVar(
        configService,
        'STORAGE_FORCE_PATH_STYLE',
        true,
      ),
      presignTtlSec: getEnvVar(configService, 'STORAGE_PRESIGN_TTL_SEC', 3600),
    },

    payment: {
      environment: getEnvVar(
        configService,
        'PAYMENT_ENVIRONMENT',
        PaymentEnvironment.SANDBOX,
      ),
      gracePeriodDays: getEnvVar(
        configService,
        'PAYMENT_GRACE_PERIOD_DAYS',
        16,
      ),
    },

    entitlement: {
      signingKeys: (() => {
        const raw = getEnvVar<string | undefined>(
          configService,
          'ENTITLEMENT_SIGNING_KEYS',
          undefined,
        );
        if (!raw) return {};
        return JSON.parse(
          Buffer.from(raw, 'base64').toString('utf8'),
        ) as Record<string, string>;
      })(),
      activeKid: getEnvVar(configService, 'ENTITLEMENT_ACTIVE_KID', ''),
      ticketTtlDays: getEnvVar(configService, 'ENTITLEMENT_TICKET_TTL_DAYS', 7),
    },

    vedic: {
      grpcHost: getEnvVar(configService, 'GRPC_TARGET_HOST', ''),
      grpcPort: getEnvVar(configService, 'GRPC_TARGET_PORT', 443),
      grpcUseTls: getEnvVar(configService, 'GRPC_USE_TLS', true),
      partnerApiKey: getEnvVar(configService, 'PARTNER_API_KEY', ''),
      restBaseUrl: getEnvVar(configService, 'REST_TARGET_BASE_URL', ''),
      restTimeoutMs: getEnvVar(configService, 'VEDIC_REST_TIMEOUT_MS', 30000),
      grpcUnaryTimeoutMs: getEnvVar(
        configService,
        'VEDIC_GRPC_UNARY_TIMEOUT_MS',
        30000,
      ),
      grpcStreamIdleTimeoutMs: getEnvVar(
        configService,
        'VEDIC_GRPC_STREAM_IDLE_TIMEOUT_MS',
        120000,
      ),
    },
  };
};
