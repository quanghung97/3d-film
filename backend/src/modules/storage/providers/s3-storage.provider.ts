import { Inject, Injectable } from '@nestjs/common';
import {
  S3Client,
  PutObjectCommand,
  GetObjectCommand,
} from '@aws-sdk/client-s3';
import type { getSignedUrl } from '@aws-sdk/s3-request-presigner';
import type { AppConfig } from '../../../config/app.config';
import { AppException } from '@common/exceptions';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import type { StorageProvider } from '../interfaces/storage-provider.interface';

/** DI token for the injected getSignedUrl function (enables unit testing). */
export const S3_GET_SIGNED_URL = Symbol('S3_GET_SIGNED_URL');

/** Type alias matching the @aws-sdk/s3-request-presigner getSignedUrl signature. */
export type GetSignedUrlFn = typeof getSignedUrl;

@Injectable()
export class S3StorageProvider implements StorageProvider {
  private readonly client: S3Client;

  constructor(
    @InjectPinoLogger(S3StorageProvider.name)
    private readonly logger: PinoLogger,
    @Inject('APP_CONFIG') private readonly config: AppConfig,
    @Inject(S3_GET_SIGNED_URL) private readonly getSignedUrl: GetSignedUrlFn,
  ) {
    // Static credentials present → MinIO/path-style (dev). Otherwise → real S3
    // with ambient AWS credentials (IAM role) — no endpoint or path-style needed.
    if (config.aws.accessKey && config.aws.secretKey) {
      this.client = new S3Client({
        endpoint: config.storage.endpoint,
        region: config.aws.region,
        credentials: {
          accessKeyId: config.aws.accessKey,
          secretAccessKey: config.aws.secretKey,
        },
        forcePathStyle: true,
      });
    } else {
      this.client = new S3Client({
        region: config.aws.region,
      });
    }
  }

  /**
   * SEC-4 (defensive) — reject keys that could escape the intended object
   * namespace: path traversal (`..` segments) or an absolute/leading `/`.
   * StorageService is currently unwired, but validate every key before it builds
   * a command so callers can't inject cross-bucket/relative paths.
   */
  private validateKey(key: string): void {
    if (
      !key ||
      key.startsWith('/') ||
      key.split('/').some((segment) => segment === '..')
    ) {
      throw new AppException('VAL-001', 400);
    }
  }

  async putObject(
    key: string,
    body: Buffer,
    contentType: string,
  ): Promise<{ key: string }> {
    this.validateKey(key);
    try {
      await this.client.send(
        new PutObjectCommand({
          Bucket: this.config.storage.bucket,
          Key: key,
          Body: body,
          ContentType: contentType,
        }),
      );
      return { key };
    } catch (error) {
      this.logger.error(
        `Failed to put object to S3 bucket="${this.config.storage.bucket}"`,
        error,
      );
      throw new AppException('VB-005', 500);
    }
  }

  async getPresignedUrl(key: string, expiresInSec?: number): Promise<string> {
    this.validateKey(key);
    try {
      const command = new GetObjectCommand({
        Bucket: this.config.storage.bucket,
        Key: key,
      });
      return await this.getSignedUrl(this.client, command, {
        expiresIn: expiresInSec ?? this.config.storage.presignTtlSec,
      });
    } catch (error) {
      this.logger.error(`Failed to generate presigned URL for S3"`, error);
      throw new AppException('VB-005', 500);
    }
  }
}
