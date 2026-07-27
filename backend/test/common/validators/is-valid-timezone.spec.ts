// @ts-nocheck
import { IsValidTimezoneConstraint } from '@/common/validators';

describe('IsValidTimezoneConstraint', () => {
  const constraint = new IsValidTimezoneConstraint();

  it('accepts UTC', () => {
    expect(constraint.validate('UTC')).toBe(true);
  });

  it('accepts Asia/Ho_Chi_Minh (IANA alias)', () => {
    expect(constraint.validate('Asia/Ho_Chi_Minh')).toBe(true);
  });

  it('accepts America/New_York', () => {
    expect(constraint.validate('America/New_York')).toBe(true);
  });

  it('rejects Not/AZone', () => {
    expect(constraint.validate('Not/AZone')).toBe(false);
  });

  it('rejects garbage string', () => {
    expect(constraint.validate('garbage')).toBe(false);
  });

  it('rejects empty string', () => {
    expect(constraint.validate('')).toBe(false);
  });

  it('rejects non-string values', () => {
    expect(constraint.validate(123)).toBe(false);
    expect(constraint.validate(null)).toBe(false);
    expect(constraint.validate(undefined)).toBe(false);
  });
});
