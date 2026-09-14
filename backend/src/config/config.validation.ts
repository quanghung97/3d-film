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

  @IsNumber()
  @IsOptional()
  JWT_REFRESH_EXPIRATION: number = 604800;

  @IsString()
  @IsOptional()
  JWT_REFRESH_TOKEN_TTL: string = '30d';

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

  // ── Apple ──────────────────────────────────────────────────────────
  @IsString()
  @IsOptional()
  APPLE_CLIENT_ID?: string;
  /** Apple .p8 private key base64-encoded (file → b64) */
  @IsString()
  @IsOptional()
  APPLE_PRIVATE_KEY_BASE64?: string;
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
