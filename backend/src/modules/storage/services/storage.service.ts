import { Inject, Injectable } from '@nestjs/common';
import {
  STORAGE_PROVIDER,
  type StorageProvider,
} from '../interfaces/storage-provider.interface';

@Injectable()
export class StorageService {
  constructor(
    @Inject(STORAGE_PROVIDER) private readonly provider: StorageProvider,
  ) {}

  putObject(
    key: string,
    body: Buffer,
    contentType: string,
  ): Promise<{ key: string }> {
    return this.provider.putObject(key, body, contentType);
  }

  getPresignedUrl(key: string, expiresInSec?: number): Promise<string> {
    return this.provider.getPresignedUrl(key, expiresInSec);
  }
}
