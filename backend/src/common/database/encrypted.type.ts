import { createCipheriv, createDecipheriv, randomBytes } from 'crypto';
import { Type } from '@mikro-orm/core';

const ALGORITHM = 'aes-256-gcm';
const IV_LENGTH = 12; // 96-bit IV recommended for GCM
const ENVELOPE_VERSION = 'v1';

/**
 * MikroORM column type that transparently encrypts string values at rest using
 * AES-256-GCM. The stored value is `v1:iv:authTag:ciphertext`, with binary
 * segments encoded as base64. The decoder also accepts the legacy unversioned
 * three-segment envelope written before explicit versioning was introduced.
 *
 * The encryption key is read lazily from `process.env.ENCRYPTION_KEY` (64 hex
 * chars => 32 bytes) inside the convert methods, so it is available after env
 * load and remains swappable for testing.
 */
export class EncryptedType extends Type<string | null, string | null> {
  private getKey(): Buffer {
    const raw = process.env.ENCRYPTION_KEY;
    if (!raw) {
      throw new Error('ENCRYPTION_KEY is not set');
    }
    const key = Buffer.from(raw, 'hex');
    if (key.byteLength !== 32) {
      throw new Error('ENCRYPTION_KEY must be 64 hex characters (32 bytes)');
    }
    return key;
  }

  convertToDatabaseValue(value: string | null): string | null {
    if (value == null) {
      return null;
    }

    const iv = randomBytes(IV_LENGTH);
    const cipher = createCipheriv(ALGORITHM, this.getKey(), iv);
    const ciphertext = Buffer.concat([
      cipher.update(value, 'utf8'),
      cipher.final(),
    ]);
    const authTag = cipher.getAuthTag();

    return [
      ENVELOPE_VERSION,
      iv.toString('base64'),
      authTag.toString('base64'),
      ciphertext.toString('base64'),
    ].join(':');
  }

  convertToJSValue(value: string | null): string | null {
    if (value == null) {
      return null;
    }

    const segments = value.split(':');
    const encryptedParts =
      segments.length === 4 && segments[0] === ENVELOPE_VERSION
        ? segments.slice(1)
        : segments;
    if (encryptedParts.length !== 3) {
      throw new Error('EncryptedType: malformed ciphertext');
    }

    const [ivPart, authTagPart, ciphertextPart] = encryptedParts;
    const iv = Buffer.from(ivPart, 'base64');
    const authTag = Buffer.from(authTagPart, 'base64');
    const ciphertext = Buffer.from(ciphertextPart, 'base64');

    const decipher = createDecipheriv(ALGORITHM, this.getKey(), iv);
    decipher.setAuthTag(authTag);

    const plaintext = Buffer.concat([
      decipher.update(ciphertext),
      decipher.final(), // throws on auth-tag mismatch (wrong key / tampered)
    ]);

    return plaintext.toString('utf8');
  }

  /** True only when the value is an authenticated envelope for the active key. */
  isEncryptedDatabaseValue(value: string): boolean {
    try {
      this.convertToJSValue(value);
      return true;
    } catch {
      return false;
    }
  }

  getColumnType(): string {
    return 'text';
  }
}
