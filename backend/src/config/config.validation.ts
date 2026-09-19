import { plainToInstance } from 'class-transformer';
import {
  IsEnum,
  IsNotEmpty,
  IsNumber,
  IsString,
  IsOptional,
  IsBoolean,
  Length,
  validateSync,
} from 'class-validator';

import { Environment, PaymentEnvironment } from '@common/enums';

export class EnvironmentVariables {
  // App
  @IsEnum(Environment)
  @IsOptional()
  NODE_ENV: Environment = Environment.DEVELOPMENT;

  @IsNumber()
  @IsOptional()
  APP_PORT: number = 3000;

  @IsString()
  @IsOptional()
  APP_HOST: string = '0.0.0.0';

  @IsString()
  @IsOptional()
  API_PREFIX: string = '/api/v1';

  @IsString()
  @IsOptional()
  APP_NAME: string = 'life-light';

  @IsString()
  @IsOptional()
  APP_VERSION: string = '1.5.0';

  // Database
  @IsString()
  @IsOptional()
  DATABASE_TYPE: string = 'postgres';

  @IsString()
  @IsOptional()
  DATABASE_HOST: string = 'localhost';

  @IsNumber()
  @IsOptional()
  DATABASE_PORT: number = 5432;

  @IsString()
  @IsOptional()
  DATABASE_USER: string = 'postgres';

  @IsString()
  @IsOptional()
  DATABASE_PASSWORD: string = 'postgres';

  @IsString()
  @IsOptional()
  DATABASE_NAME: string = 'life_light';

  @IsBoolean()
  @IsOptional()
  DATABASE_SYNCHRONIZE: boolean = false;

  @IsBoolean()
  @IsOptional()
  DATABASE_LOGGING: boolean = false;

  @IsNumber()
  @IsOptional()
  DATABASE_POOL_MIN: number = 2;

  @IsNumber()
  @IsOptional()
  DATABASE_POOL_MAX: number = 10;

  // AWS / SQS
  @IsString()
  @IsOptional()
  AWS_REGION: string = '';

  @IsString()
  @IsOptional()
  AWS_ACCESS_KEY_ID: string = '';

  @IsString()
  @IsOptional()
  AWS_SECRET_ACCESS_KEY: string = '';

  /** Priority lane QUEUE NAMES — every job type shares these 3 lanes (producer
   * picks the lane). Names only; URLs resolve via GetQueueUrl + SQS_ENDPOINT. */
  @IsString()
  @IsOptional()
  SQS_JOBS_HIGH_QUEUE_NAME?: string;

  @IsString()
  @IsOptional()
  SQS_JOBS_NORMAL_QUEUE_NAME?: string;

  @IsString()
  @IsOptional()
  SQS_JOBS_LOW_QUEUE_NAME?: string;

  @IsString()
  @IsOptional()
  SQS_JOBS_DLQ_QUEUE_NAME?: string;

  /** LocalStack endpoint — omit in production (real SQS) */
  @IsString()
  @IsOptional()
  SQS_ENDPOINT?: string;

  /**
   * Infra RedrivePolicy.maxReceiveCount (see infra/localstack/init-sqs.sh).
   * SqsBootstrap warns when a job's @SqsJob.tries exceeds this, since SQS routes
   * to the DLQ at maxReceiveCount and extra app-level tries never run.
   */
  @IsNumber()
  @IsOptional()
  SQS_MAX_RECEIVE_COUNT: number = 3;

  // JWT (Required — fail-fast)
  @IsString()
  @IsNotEmpty()
  JWT_SECRET: string = '';

  @IsString()
  @IsNotEmpty()
  JWT_REFRESH_SECRET: string = '';

  @IsNumber()
  @IsOptional()
  JWT_ACCESS_EXPIRATION: number = 3600;

  @IsString()
  @IsOptional()
  JWT_REFRESH_TOKEN_TTL: string = '30d';

  // ── Auth session enforcement (permanent account deletion, Task 2) ────
  /**
   * Accept an access token with no `sid` claim (minted before session
   * enforcement shipped) for `JWT_ACCESS_EXPIRATION` after deploy, falling
   * back to a direct `users.deletion_state` lookup. Off by default — flip on
   * for the deploy window, then off once every live access token necessarily
   * carries a `sid` (api-contract reference §2).
   */
  @IsBoolean()
  @IsOptional()
  AUTH_LEGACY_TOKEN_GRACE_ENABLED: boolean = false;

  /**
   * End of the one-time legacy refresh-token bridge window (ISO 8601). A
   * pre-session refresh token presented before this instant is exchanged once
   * into a real `auth_sessions` row; after it, legacy exchange is refused
   * (api-contract reference §3). Empty = bridge closed.
   */
  @IsString()
  @IsOptional()
  AUTH_LEGACY_BRIDGE_UNTIL: string = '';

  // Rate limiting
  @IsNumber()
  @IsOptional()
  RATE_LIMIT_WINDOW_S: number = 60;

  @IsNumber()
  @IsOptional()
  RATE_LIMIT_MAX_REQUESTS: number = 100;

  @IsNumber()
  @IsOptional()
  RATE_LIMIT_AUTH_MAX: number = 5;

  // Logging
  @IsString()
  @IsOptional()
  LOG_LEVEL: string = 'info';

  // Encryption (Required — 64 hex chars = 32-byte AES-256 key)
  @IsString()
  @IsNotEmpty()
  @Length(64, 64)
  ENCRYPTION_KEY: string = '';

  // ── Quota subject identity (permanent account deletion, Task 3/3c) ───
  /**
   * HMAC key for `QuotaIdentityService`'s alias hash
   * (`HMAC-SHA256(secret, provider + ':' + providerSubject)`). Required — no
   * default. Rotating this secret silently resets every user's quota
   * carryover: every alias re-hashes to a different value, so re-registering
   * through a previously linked provider no longer resolves to the same
   * quota subject.
   */
  @IsString()
  @IsNotEmpty()
  QUOTA_ALIAS_HMAC_SECRET: string = '';

  /**
   * Master switch for the DESTRUCTIVE account purge. Defaults to false and must
   * stay false until the Task 3a production targetability discovery has been
   * run and every UNRESOLVABLE infrastructure shape triaged — otherwise a purge
   * could report success while leaving attributable rows nobody has examined.
   * The residue checker enforces the same gate independently.
   */
  @IsBoolean()
  @IsOptional()
  ACCOUNT_PURGE_ENABLED: boolean = false;

  /**
   * Rollback lever for server-side session enforcement. When false the guard
   * skips the auth_sessions lookup and falls back to payload passthrough —
   * BUT still refuses a user whose account is being deleted, so turning it off
   * never re-opens access to a deleted account.
   *
   * Sessions keep being written while it is off, so re-enabling does not
   * invalidate anything issued in between. Defaults true: the safe state is
   * enforcement on.
   */
  @IsBoolean()
  @IsOptional()
  AUTH_SESSION_ENFORCEMENT_ENABLED: boolean = true;

  /**
   * Gate for the `quota:{quotaSubjectId}:...` key format (database
   * reference, migration M2: expand → dual-read → copy → contract). Off
   * until the identity backfill has run — flipping it is the migration's
   * rollback lever.
   */
  @IsBoolean()
  @IsOptional()
  QUOTA_SUBJECT_KEYS_ENABLED: boolean = false;

  /**
   * `quota_subject_merges` retention, in days. Default = longest monthly
   * quota window (31) + the outbox/DLQ redelivery margin (database
   * reference, "Merge ledger lifecycle").
   */
  @IsNumber()
  @IsOptional()
  QUOTA_MERGE_LEDGER_DAYS: number = 35;

  // ── Apple ──────────────────────────────────────────────────────────
  @IsString()
  @IsOptional()
  APPLE_CLIENT_ID?: string;
  /** Apple .p8 private key base64-encoded (file → b64) */
  @IsString()
  @IsOptional()
  APPLE_PRIVATE_KEY_BASE64?: string;
  /**
   * Apple Developer Team ID + Sign in with Apple Key ID. Required to sign the
   * ES256 `client_secret` JWT that Apple's token/revoke endpoints demand.
   * Optional so the app still boots without them — provider credential capture
   * is simply inert until all three (team, key id, key) are set.
   */
  @IsString()
  @IsOptional()
  APPLE_TEAM_ID?: string;
  @IsString()
  @IsOptional()
  APPLE_KEY_ID?: string;
  /** App Store Server API issuer, key, and signing key; checked lazily by IAP. */
  @IsString()
  @IsOptional()
  APPLE_APP_STORE_ISSUER_ID?: string;
  @IsString()
  @IsOptional()
  APPLE_APP_STORE_KEY_ID?: string;
  @IsString()
  @IsOptional()
  APPLE_APP_STORE_PRIVATE_KEY_BASE64?: string;
  /** Numeric App Store Connect app identifier required for production JWS checks. */
  @IsNumber()
  @IsOptional()
  APPLE_APP_STORE_APPLE_ID?: number;
  @IsString()
  @IsOptional()
  APPLE_BUNDLE_ID?: string;
  @IsBoolean()
  @IsOptional()
  APPLE_ALLOW_SANDBOX_IN_PROD: boolean = false;

  // ── Google ─────────────────────────────────────────────────────────
  @IsString()
  @IsOptional()
  GOOGLE_CLIENT_ID?: string;
  @IsString()
  @IsOptional()
  GOOGLE_PACKAGE_NAME?: string;
  /** Google service-account JSON base64-encoded (.json → b64). Its `client_email`
   * is used to verify the Pub/Sub RTDN OIDC push token. */
  @IsString()
  @IsOptional()
  GOOGLE_SERVICE_ACCOUNT_JSON_BASE64?: string;
  /** Fixed Pub/Sub push audience. Never derive this from the request URL. */
  @IsString()
  @IsOptional()
  GOOGLE_RTDN_OIDC_AUDIENCE?: string;

  // ── Facebook ───────────────────────────────────────────────────────
  @IsString()
  @IsOptional()
  FACEBOOK_APP_ID?: string;
  @IsString()
  @IsOptional()
  FACEBOOK_APP_SECRET?: string;

  // ── Stripe ─────────────────────────────────────────────────────────
  @IsString()
  @IsOptional()
  STRIPE_SECRET_KEY?: string;
  @IsString()
  @IsOptional()
  STRIPE_WEBHOOK_SECRET?: string;
  @IsString()
  @IsOptional()
  STRIPE_SUCCESS_URL: string = 'https://example.com/success';
  @IsString()
  @IsOptional()
  STRIPE_CANCEL_URL: string = 'https://example.com/cancel';

  // ── Firebase Admin (.json → b64) ───────────────────────────────────
  // Optional — if unset, FirebaseService logs a warning and skips init
  @IsString()
  @IsOptional()
  FIREBASE_CREDENTIALS_BASE64: string = '';

  // ── Storage (S3/MinIO) ─────────────────────────────────────────────
  // Credentials/region are shared with SQS via AWS_* above — omit when the
  // runtime has an IAM role (S3StorageProvider then lets the AWS SDK fall
  // back to its default credential provider chain).
  @IsString()
  @IsNotEmpty()
  STORAGE_ENDPOINT: string = '';
  @IsString()
  @IsNotEmpty()
  STORAGE_BUCKET: string = '';
  @IsBoolean()
  @IsOptional()
  STORAGE_FORCE_PATH_STYLE: boolean = true;
  @IsNumber()
  @IsOptional()
  STORAGE_PRESIGN_TTL_SEC: number = 3600;

  // ── Payment ────────────────────────────────────────────────────────
  /** Unified store environment for all providers (Apple/Google/Stripe) */
  @IsEnum(PaymentEnvironment)
  @IsOptional()
  PAYMENT_ENVIRONMENT: PaymentEnvironment = PaymentEnvironment.SANDBOX;
  @IsNumber()
  @IsOptional()
  PAYMENT_GRACE_PERIOD_DAYS: number = 16;

  // ── Vedic partner client (core-vedic/backend) ─────────────────────────
  /** gRPC InterpretationChatService target host (public-vedic-sdk JyotishClient) */
  @IsString()
  @IsNotEmpty()
  GRPC_TARGET_HOST: string = '';
  @IsNumber()
  @IsOptional()
  GRPC_TARGET_PORT: number = 443;
  @IsBoolean()
  @IsOptional()
  GRPC_USE_TLS: boolean = true;
  /** Shared secret for both gRPC and REST /api/v1/partner/* */
  @IsString()
  @IsNotEmpty()
  PARTNER_API_KEY: string = '';
  @IsString()
  @IsNotEmpty()
  REST_TARGET_BASE_URL: string = '';
  // HIGH-25: explicit per-call timeouts for synchronous core-vedic calls
  // (report2.md §5.11) — REST/unary are fast non-generation calls; streaming
  // gets an IDLE timeout (reset per event) since it's LLM generation and can
  // legitimately run far longer than a flat deadline would allow.
  @IsNumber()
  @IsOptional()
  VEDIC_REST_TIMEOUT_MS: number = 30000;
  @IsNumber()
  @IsOptional()
  VEDIC_GRPC_UNARY_TIMEOUT_MS: number = 30000;
  @IsNumber()
  @IsOptional()
  VEDIC_GRPC_STREAM_IDLE_TIMEOUT_MS: number = 120000;
}

const configured = (value: unknown) =>
  typeof value === 'string' ? value.trim().length > 0 : value !== undefined;

const decodeBase64 = (value: string, key: string) => {
  const normalized = value.trim();
  const decoded = Buffer.from(normalized, 'base64');
  if (
    !normalized ||
    !decoded.length ||
    decoded.toString('base64').replace(/=+$/, '') !==
      normalized.replace(/=+$/, '')
  ) {
    throw new Error(`Config validation error: ${key} must be valid base64`);
  }
  return decoded.toString('utf8');
};

const validateStoreConfiguration = (config: EnvironmentVariables) => {
  const appleKeys = [
    'APPLE_APP_STORE_ISSUER_ID',
    'APPLE_APP_STORE_KEY_ID',
    'APPLE_APP_STORE_PRIVATE_KEY_BASE64',
    'APPLE_BUNDLE_ID',
  ] as const;
  // Bundle/package names may be present for OAuth/mobile configuration even when
  // Store payments are intentionally disabled. Server Store credentials opt in.
  const appleConfigured = [
    config.APPLE_APP_STORE_ISSUER_ID,
    config.APPLE_APP_STORE_KEY_ID,
    config.APPLE_APP_STORE_PRIVATE_KEY_BASE64,
    config.APPLE_APP_STORE_APPLE_ID,
  ].some(configured);

  if (appleConfigured) {
    for (const key of appleKeys) {
      if (!configured(config[key])) {
        throw new Error(
          `Config validation error: ${key} is required when Apple Store is configured`,
        );
      }
    }
    const privateKey = decodeBase64(
      config.APPLE_APP_STORE_PRIVATE_KEY_BASE64!,
      'APPLE_APP_STORE_PRIVATE_KEY_BASE64',
    );
    if (!/-----BEGIN (?:EC )?PRIVATE KEY-----/.test(privateKey)) {
      throw new Error(
        'Config validation error: APPLE_APP_STORE_PRIVATE_KEY_BASE64 must decode to a private key PEM',
      );
    }
    if (
      config.PAYMENT_ENVIRONMENT === PaymentEnvironment.PRODUCTION &&
      (!Number.isInteger(config.APPLE_APP_STORE_APPLE_ID) ||
        config.APPLE_APP_STORE_APPLE_ID! <= 0)
    ) {
      throw new Error(
        'Config validation error: APPLE_APP_STORE_APPLE_ID must be a positive integer in production',
      );
    }
  }

  const googleKeys = [
    'GOOGLE_PACKAGE_NAME',
    'GOOGLE_SERVICE_ACCOUNT_JSON_BASE64',
    'GOOGLE_RTDN_OIDC_AUDIENCE',
  ] as const;
  const googleConfigured = [
    config.GOOGLE_SERVICE_ACCOUNT_JSON_BASE64,
    config.GOOGLE_RTDN_OIDC_AUDIENCE,
  ].some(configured);

  if (googleConfigured) {
    for (const key of googleKeys) {
      if (!configured(config[key])) {
        throw new Error(
          `Config validation error: ${key} is required when Google Store is configured`,
        );
      }
    }
    let serviceAccount: Record<string, unknown>;
    try {
      serviceAccount = JSON.parse(
        decodeBase64(
          config.GOOGLE_SERVICE_ACCOUNT_JSON_BASE64!,
          'GOOGLE_SERVICE_ACCOUNT_JSON_BASE64',
        ),
      );
    } catch {
      throw new Error(
        'Config validation error: GOOGLE_SERVICE_ACCOUNT_JSON_BASE64 must decode to service-account JSON',
      );
    }
    if (
      !configured(serviceAccount.client_email) ||
      !configured(serviceAccount.private_key)
    ) {
      throw new Error(
        'Config validation error: GOOGLE_SERVICE_ACCOUNT_JSON_BASE64 must include client_email and private_key',
      );
    }
  }
};

export function validate(
  config: Record<string, unknown>,
): EnvironmentVariables {
  const validatedConfig = plainToInstance(EnvironmentVariables, config, {
    enableImplicitConversion: true,
  });

  const errors = validateSync(validatedConfig, {
    skipMissingProperties: false,
  }) as Array<Record<string, any>>;

  if (errors.length > 0) {
    const errorMessage = errors
      .map((e) => Object.values(e.constraints || {}).join(', '))
      .join('; ');
    throw new Error(`Config validation error: ${errorMessage}`);
  }

  validateStoreConfiguration(validatedConfig);
  return validatedConfig;
}
