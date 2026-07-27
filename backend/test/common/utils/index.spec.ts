// @ts-nocheck
import { generateId, isValidEmail } from '@/common/utils';

describe('common/utils', () => {
  it('generateId returns a string', () => {
    const id = generateId();
    expect(typeof id).toBe('string');
    expect(id.length).toBeGreaterThan(0);
  });

  it('isValidEmail returns true for valid emails', () => {
    expect(isValidEmail('test@example.com')).toBe(true);
  });

  it('isValidEmail returns false for invalid emails', () => {
    expect(isValidEmail('invalid')).toBe(false);
    expect(isValidEmail('')).toBe(false);
  });
});
