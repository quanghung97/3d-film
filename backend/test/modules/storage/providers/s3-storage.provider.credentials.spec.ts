// @ts-nocheck
import 'reflect-metadata';
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { mockPinoLoggers } from '../../../config/logger-stub';

// ESM note: jest.mock hoisting is unavailable with --experimental-vm-modules +
// useESM:true, so we mock @aws-sdk/client-s3 via jest.unstable_mockModule
// before dynamically importing S3StorageProvider — same convention as
// test/common/firebase/firebase.service.spec.ts. This lets us capture the
// exact options object passed to the S3Client constructor.

const mockS3ClientCtor = jest.fn();

jest.unstable_mockModule('@aws-sdk/client-s3', () => ({
  S3Client: mockS3ClientCtor,
  PutObjectCommand: jest.fn(),
  GetObjectCommand: jest.fn(),
}));

const { S3StorageProvider, S3_GET_SIGNED_URL } =
  (await import('@/modules/storage/providers/s3-storage.provider')) as typeof import('@/modules/storage/providers/s3-storage.provider');

describe('S3StorageProvider - credentials construction', () => {
  beforeEach(() => {
    mockS3ClientCtor.mockClear();
  });

  const baseConfig = {
    storage: {
      endpoint: 'http://localhost:9000',
      bucket: 'genie-media',
      forcePathStyle: true,
      presignTtlSec: 3600,
    },
  };

  it('passes credentials when both accessKey and secretKey are set (MinIO dev)', async () => {
    const moduleRef = await Test.createTestingModule({
      providers: [
        S3StorageProvider,
        {
          provide: 'APP_CONFIG',
          useValue: {
            storage: baseConfig.storage,
            aws: {
              region: 'us-east-1',
              accessKey: 'minioadmin',
              secretKey: 'minioadmin',
            },
          },
        },
        { provide: S3_GET_SIGNED_URL, useValue: jest.fn() },
        ...mockPinoLoggers('S3StorageProvider'),
      ],
    }).compile();

    moduleRef.get(S3StorageProvider);

    expect(mockS3ClientCtor).toHaveBeenCalledTimes(1);
    const options = mockS3ClientCtor.mock.calls[0][0];
    expect(options.credentials).toEqual({
      accessKeyId: 'minioadmin',
      secretAccessKey: 'minioadmin',
    });
  });

  it('omits credentials when accessKey/secretKey are unset (IAM role fallback)', async () => {
    const moduleRef = await Test.createTestingModule({
      providers: [
        S3StorageProvider,
        {
          provide: 'APP_CONFIG',
          useValue: {
            storage: baseConfig.storage,
            aws: {
              region: 'us-east-1',
              accessKey: undefined,
              secretKey: undefined,
            },
          },
        },
        { provide: S3_GET_SIGNED_URL, useValue: jest.fn() },
        ...mockPinoLoggers('S3StorageProvider'),
      ],
    }).compile();

    moduleRef.get(S3StorageProvider);

    expect(mockS3ClientCtor).toHaveBeenCalledTimes(1);
    const options = mockS3ClientCtor.mock.calls[0][0];
    expect(options).not.toHaveProperty('credentials');
  });
});
