// @ts-nocheck
import {
  AppException,
  AuthException,
  QuotaException,
} from '@/common/exceptions';

describe('AppException', () => {
  it('creates exception with code and status', () => {
    const ex = new AppException('PAY-001', 400);

    expect(ex.getStatus()).toBe(400);
    expect(ex.code).toBe('PAY-001');
  });

  it('creates exception with different status code', () => {
    const ex = new AppException('PAY-001', 500);

    expect(ex.getStatus()).toBe(500);
  });

  it('stores optional args', () => {
    const ex = new AppException('VAL-001', 400, { field: 'email' });
    expect(ex.args).toEqual({ field: 'email' });
  });
});

describe('AuthException', () => {
  it('defaults to 401 when no status given', () => {
    const ex = new AuthException('AUTH-005');
    expect(ex.getStatus()).toBe(401);
    expect(ex.code).toBe('AUTH-005');
  });
});

describe('QuotaException', () => {
  it('defaults to 429 when no status given', () => {
    const ex = new QuotaException('QUOTA-001');
    expect(ex.getStatus()).toBe(429);
    expect(ex.code).toBe('QUOTA-001');
  });
});
