// Provider-agnostic storage contract. The storage module only knows
// "key + body → stored" and "key → presigned URL"; it never touches
// bucket config or SDK details. This interface is the seam that keeps
// the S3/MinIO impl swappable without touching callers.

export interface StorageProvider {
  putObject(
    key: string,
    body: Buffer,
    contentType: string,
  ): Promise<{ key: string }>;
  getPresignedUrl(key: string, expiresInSec?: number): Promise<string>;
}

// DI token — the concrete provider (S3StorageProvider) is bound in StorageModule.
export const STORAGE_PROVIDER = Symbol('STORAGE_PROVIDER');
