// @ts-nocheck
import { randomBytes } from 'crypto';

import { EncryptedType } from '@/common/database/encrypted.type';

const VALID_KEY = '0'.repeat(64); // 32 bytes of zeros, 64 hex chars

describe('EncryptedType', () => {
  const originalEncryptionKey = process.env.ENCRYPTION_KEY;
  let type: EncryptedType;

  beforeAll(() => {
    process.env.ENCRYPTION_KEY = VALID_KEY;
  });

  beforeEach(() => {
    process.env.ENCRYPTION_KEY = VALID_KEY;
    type = new EncryptedType();
  });

  afterEach(() => {
    process.env.ENCRYPTION_KEY = VALID_KEY;
  });

  afterAll(() => {
    if (originalEncryptionKey === undefined) {
      delete process.env.ENCRYPTION_KEY;
    } else {
      process.env.ENCRYPTION_KEY = originalEncryptionKey;
    }
  });

  it('encrypts plaintext into a versioned ciphertext distinct from the input', () => {
    const cipher = type.convertToDatabaseValue('hello');
    expect(typeof cipher).toBe('string');
    expect(cipher).not.toBe('hello');
    expect(cipher).toMatch(/^v1:/);
  });

  it('round-trips ciphertext back to the original plaintext', () => {
    const cipher = type.convertToDatabaseValue('hello');
    const plain = type.convertToJSValue(cipher);
    expect(plain).toBe('hello');
  });

  it.each([
    ['empty', ''],
    ['unicode', 'Tử vi 🌙 — こんにちは'],
    ['large', 'conversation-content-'.repeat(32_768)],
  ])('round-trips %s plaintext', (_name, plaintext) => {
    const cipher = type.convertToDatabaseValue(plaintext);

    expect(type.convertToJSValue(cipher)).toBe(plaintext);
  });

  it('uses a fresh nonce for repeated encryption of the same plaintext', () => {
    const first = type.convertToDatabaseValue('same content');
    const second = type.convertToDatabaseValue('same content');

    expect(first).not.toBe(second);
    expect(type.convertToJSValue(first)).toBe('same content');
    expect(type.convertToJSValue(second)).toBe('same content');
  });

  it('still decrypts the unversioned legacy envelope', () => {
    const versioned = type.convertToDatabaseValue('legacy content');
    const legacy = versioned.replace(/^v1:/, '');

    expect(type.convertToJSValue(legacy)).toBe('legacy content');
    expect(type.isEncryptedDatabaseValue(legacy)).toBe(true);
  });

  it('distinguishes plaintext from authenticated encrypted storage', () => {
    const cipher = type.convertToDatabaseValue('hello');

    expect(type.isEncryptedDatabaseValue(cipher)).toBe(true);
    expect(type.isEncryptedDatabaseValue('hello')).toBe(false);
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

  it('throws when ciphertext or its authentication tag is tampered with', () => {
    const cipher = type.convertToDatabaseValue('hello');
    const parts = cipher.split(':');
    parts[3] = Buffer.from('tampered').toString('base64');

    expect(() => type.convertToJSValue(parts.join(':'))).toThrow();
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
