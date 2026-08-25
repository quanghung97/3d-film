import { Global, Module } from '@nestjs/common';
import { getSignedUrl } from '@aws-sdk/s3-request-presigner';
import { StorageService } from './services/storage.service';
import { STORAGE_PROVIDER } from './interfaces/storage-provider.interface';
import {
  S3StorageProvider,
  S3_GET_SIGNED_URL,
} from './providers/s3-storage.provider';

// @Global so StorageService is available app-wide once imported in AppModule.
// S3_GET_SIGNED_URL is bound here so S3StorageProvider can be unit-tested by
// swapping the function via the DI token. S3StorageProvider resolves APP_CONFIG
// from the @Global GlobalConfigModule (no explicit import needed).
@Global()
@Module({
  providers: [
    StorageService,
    { provide: STORAGE_PROVIDER, useClass: S3StorageProvider },
    { provide: S3_GET_SIGNED_URL, useValue: getSignedUrl },
  ],
  exports: [StorageService],
})
export class StorageModule {}
