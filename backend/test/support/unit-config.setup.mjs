import { jest } from '@jest/globals';
import { ConfigModule } from '@nestjs/config';

// Structural boot specs import the real Nest modules without starting services.
// Give them valid, local-only configuration without reading a developer's .env.
Object.assign(process.env, {
  NODE_ENV: 'test',
  AWS_REGION: 'us-east-1',
  JWT_SECRET: 'unit-test-access-secret',
  JWT_REFRESH_SECRET: 'unit-test-refresh-secret',
  ENCRYPTION_KEY: 'a'.repeat(64),
  QUOTA_ALIAS_HMAC_SECRET: 'b'.repeat(64),
  STORAGE_ENDPOINT: 'http://127.0.0.1:9000',
  STORAGE_BUCKET: 'unit-test',
  GRPC_TARGET_HOST: '127.0.0.1',
  PARTNER_API_KEY: 'unit-test-partner-key',
  REST_TARGET_BASE_URL: 'http://127.0.0.1:1',
  APPLE_BUNDLE_ID: '',
  GOOGLE_SERVICE_ACCOUNT_JSON_BASE64: '',
  GOOGLE_RTDN_OIDC_AUDIENCE: '',
});

const forRoot = ConfigModule.forRoot.bind(ConfigModule);
jest
  .spyOn(ConfigModule, 'forRoot')
  .mockImplementation((options) =>
    forRoot({ ...options, ignoreEnvFile: true }),
  );
