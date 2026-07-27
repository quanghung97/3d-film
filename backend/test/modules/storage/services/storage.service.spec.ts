// @ts-nocheck
import 'reflect-metadata';
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { StorageService } from '@/modules/storage/services/storage.service';
import { STORAGE_PROVIDER } from '@/modules/storage/interfaces/storage-provider.interface';

describe('StorageService', () => {
  let service: StorageService;
  let provider: { putObject: jest.Mock; getPresignedUrl: jest.Mock };

  beforeEach(async () => {
    provider = {
      putObject: jest.fn(),
      getPresignedUrl: jest.fn(),
    };

    const moduleRef = await Test.createTestingModule({
      providers: [
        StorageService,
        { provide: STORAGE_PROVIDER, useValue: provider },
      ],
    }).compile();

    service = moduleRef.get(StorageService);
  });

  it('putObject delegates to provider', async () => {
    const expected = { key: 'audio/story-1.mp3' };
    provider.putObject.mockResolvedValue(expected);

    const result = await service.putObject(
      'audio/story-1.mp3',
      Buffer.from('data'),
      'audio/mpeg',
    );

    expect(provider.putObject).toHaveBeenCalledWith(
      'audio/story-1.mp3',
      Buffer.from('data'),
      'audio/mpeg',
    );
    expect(result).toBe(expected);
  });

  it('getPresignedUrl delegates to provider', async () => {
    const url = 'https://s3.example.com/audio/story-1.mp3?signature=abc';
    provider.getPresignedUrl.mockResolvedValue(url);

    const result = await service.getPresignedUrl('audio/story-1.mp3', 300);

    expect(provider.getPresignedUrl).toHaveBeenCalledWith(
      'audio/story-1.mp3',
      300,
    );
    expect(result).toBe(url);
  });

  it('getPresignedUrl delegates to provider without expiresInSec', async () => {
    const url = 'https://s3.example.com/audio/story-1.mp3?signature=xyz';
    provider.getPresignedUrl.mockResolvedValue(url);

    const result = await service.getPresignedUrl('audio/story-1.mp3');

    expect(provider.getPresignedUrl).toHaveBeenCalledWith(
      'audio/story-1.mp3',
      undefined,
    );
    expect(result).toBe(url);
  });
});
