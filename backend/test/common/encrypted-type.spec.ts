// @ts-nocheck
import { randomBytes } from 'crypto';

import { EncryptedType } from '@/common/database/encrypted.type';

const VALID_KEY = '0'.repeat(64); // 32 bytes of zeros, 64 hex chars

describe('EncryptedType', () => {
  let type: EncryptedType;

  beforeAll(() => {
    process.env.ENCRYPTION_KEY = VALID_KEY;
  });

  beforeEach(() => {
    process.env.ENCRYPTION_KEY = VALID_KEY;
    type = new EncryptedType();
  });

  it('encrypts a plaintext into a ciphertext string distinct from the input', () => {
    const cipher = type.convertToDatabaseValue('hello');
    expect(typeof cipher).toBe('string');
    expect(cipher).not.toBe('hello');
  });

  it('round-trips ciphertext back to the original plaintext', () => {
    const cipher = type.convertToDatabaseValue('hello');
    const plain = type.convertToJSValue(cipher);
    expect(plain).toBe('hello');
  });

  it('returns null for null on both directions (nullable column safe)', () => {
    expect(type.convertToDatabaseValue(null)).toBeNull();
    expect(type.convertToJSValue(null)).toBeNull();
  });

  it('throws when decrypting a ciphertext produced with a different key', () => {
    const cipher = type.convertToDatabaseValue('hello');

    // Swap to a different valid key and attempt to decrypt.
    process.env.ENCRYPTION_KEY = randomBytes(32).toString('hex');
    const otherType = new EncryptedType();

    expect(() => otherType.convertToJSValue(cipher)).toThrow();
  });

  it('throws when ENCRYPTION_KEY is missing', () => {
    delete process.env.ENCRYPTION_KEY;
    expect(() => type.convertToDatabaseValue('hello')).toThrow();
  });

  it('throws when ENCRYPTION_KEY is not 64 hex chars (wrong byte length)', () => {
    process.env.ENCRYPTION_KEY = 'zz'.repeat(32); // 64 chars but not hex
    expect(() => type.convertToDatabaseValue('hello')).toThrow();
  });

  it('throws a clear error when decrypting a malformed ciphertext (wrong segment count)', () => {
    expect(() => type.convertToJSValue('not-valid')).toThrow(
      'EncryptedType: malformed ciphertext',
    );
    expect(() => type.convertToJSValue('a:b')).toThrow(
      'EncryptedType: malformed ciphertext',
    );
  });

  it('getColumnType returns text', () => {
    expect(type.getColumnType()).toBe('text');
  });
});
