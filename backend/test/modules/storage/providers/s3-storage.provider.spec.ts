// @ts-nocheck
import 'reflect-metadata';
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { PutObjectCommand } from '@aws-sdk/client-s3';
import {
  S3StorageProvider,
  S3_GET_SIGNED_URL,
} from '@/modules/storage/providers/s3-storage.provider';
import { AppException } from '@common/exceptions';
import { mockPinoLoggers } from '../../../config/logger-stub';

// ESM note: jest.mock hoisting is unavailable with --experimental-vm-modules +
// useESM:true (ReferenceError: jest is not defined at top-level). Instead we
// inject S3Client and getSignedUrl through DI tokens so the real SDK is never
// called in tests — this is consistent with backend-testing-conventions
// (override-provider rather than jest.mock deep libs). The S3Client is replaced
// on the provider instance after compilation to capture send() calls.

const mockConfig = {
  storage: {
    endpoint: 'http://localhost:9000',
    bucket: 'genie-media',
    forcePathStyle: true,
    presignTtlSec: 3600,
  },
  aws: {
    region: 'us-east-1',
    accessKey: 'minioadmin',
    secretKey: 'minioadmin',
  },
};

describe('S3StorageProvider', () => {
  let provider: S3StorageProvider;
  let mockSend: jest.Mock;
  let mockGetSignedUrl: jest.Mock;

  beforeEach(async () => {
    mockSend = jest.fn();
    mockGetSignedUrl = jest.fn();

    const moduleRef = await Test.createTestingModule({
      providers: [
        S3StorageProvider,
        { provide: 'APP_CONFIG', useValue: mockConfig },
        { provide: S3_GET_SIGNED_URL, useValue: mockGetSignedUrl },
        ...mockPinoLoggers('S3StorageProvider'),
      ],
    }).compile();

    provider = moduleRef.get(S3StorageProvider);

    // Replace the internal S3Client with a minimal mock after construction so
    // we capture send() calls without hitting the real SDK.

    (provider as any).client = { send: mockSend };
  });

  describe('putObject', () => {
    it('sends PutObjectCommand with bucket, key, body and contentType', async () => {
      mockSend.mockResolvedValueOnce({});

      const key = 'audio/story-1/voice-1.mp3';
      const body = Buffer.from('audio-data');
      const contentType = 'audio/mpeg';

      const result = await provider.putObject(key, body, contentType);

      expect(mockSend).toHaveBeenCalledTimes(1);
      const command = (mockSend.mock.calls[0] as [PutObjectCommand])[0];
      expect(command).toBeInstanceOf(PutObjectCommand);
      expect(command.input).toMatchObject({
        Bucket: mockConfig.storage.bucket,
        Key: key,
        Body: body,
        ContentType: contentType,
      });
      expect(result).toEqual({ key });
    });
  });

  describe('getPresignedUrl', () => {
    it('returns a signed URL using the default TTL from config', async () => {
      const signedUrl =
        'https://minio.local/genie-media/audio/story-1/voice-1.mp3?X-Amz-Signature=abc';
      mockGetSignedUrl.mockResolvedValueOnce(signedUrl);

      const key = 'audio/story-1/voice-1.mp3';
      const url = await provider.getPresignedUrl(key);

      expect(mockGetSignedUrl).toHaveBeenCalledTimes(1);
      const opts = (
        mockGetSignedUrl.mock.calls[0] as [
          unknown,
          unknown,
          { expiresIn: number },
        ]
      )[2];
      expect(opts.expiresIn).toBe(mockConfig.storage.presignTtlSec);
      expect(url).toBe(signedUrl);
    });

    it('uses the provided expiresInSec when supplied', async () => {
      mockGetSignedUrl.mockResolvedValueOnce('https://minio.local/presigned');

      await provider.getPresignedUrl('audio/story-1/voice-1.mp3', 600);

      const opts = (
        mockGetSignedUrl.mock.calls[0] as [
          unknown,
          unknown,
          { expiresIn: number },
        ]
      )[2];
      expect(opts.expiresIn).toBe(600);
    });
  });

  describe('error handling', () => {
    it('wraps an S3 send failure as AppException VB-005 (status 500)', async () => {
      mockSend.mockRejectedValueOnce(new Error('Connection refused'));

      let caught: unknown;
      try {
        await provider.putObject(
          'audio/story-1/voice-1.mp3',
          Buffer.from('x'),
          'audio/mpeg',
        );
      } catch (e) {
        caught = e;
      }

      expect(caught).toBeInstanceOf(AppException);
      expect((caught as AppException).code).toBe('VB-005');
      expect((caught as AppException).getStatus()).toBe(500);
    });

    it('wraps a presign failure as AppException VB-005 (status 500)', async () => {
      mockGetSignedUrl.mockRejectedValueOnce(new Error('Signing failed'));

      let caught: unknown;
      try {
        await provider.getPresignedUrl('audio/story-1/voice-1.mp3');
      } catch (e) {
        caught = e;
      }

      expect(caught).toBeInstanceOf(AppException);
      expect((caught as AppException).code).toBe('VB-005');
      expect((caught as AppException).getStatus()).toBe(500);
    });
  });
});
