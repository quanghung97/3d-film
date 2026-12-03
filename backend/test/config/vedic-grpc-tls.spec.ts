// @ts-nocheck
import 'reflect-metadata';
import { validate } from '@/config/config.validation';

const REQUIRED = {
  AWS_REGION: 'us-east-1',
  JWT_SECRET: 'local-access-secret',
  JWT_REFRESH_SECRET: 'local-refresh-secret',
  ENCRYPTION_KEY: 'a'.repeat(64),
  QUOTA_ALIAS_HMAC_SECRET: 'local-quota-secret',
  STORAGE_ENDPOINT: 'http://127.0.0.1:9000',
  STORAGE_BUCKET: 'local-test-bucket',
  GRPC_TARGET_HOST: '127.0.0.1',
  PARTNER_API_KEY: 'local-test-key',
  REST_TARGET_BASE_URL: 'http://127.0.0.1:3000',
};

it.each([
  ['false', false],
  ['true', true],
  [undefined, true],
])('interprets GRPC_USE_TLS=%s as %s', (input, expected) => {
  const config = validate({
    ...REQUIRED,
    ...(input === undefined ? {} : { GRPC_USE_TLS: input }),
  });
  expect(config.GRPC_USE_TLS).toBe(expected);
});
