// @ts-nocheck
import { jest } from '@jest/globals';
import { UnauthorizedException, ForbiddenException } from '@nestjs/common';
import type { ExecutionContext } from '@nestjs/common';

import {
  AdminGuard,
  EmployeeGuard,
} from '@/common/security/guards/jwt-auth.guard';

const ctxWithUser = (user: unknown): ExecutionContext =>
  ({
    switchToHttp: () => ({
      getRequest: () => ({ user }),
    }),
  }) as unknown as ExecutionContext;

describe('AdminGuard', () => {
  let guard: AdminGuard;

  beforeEach(() => {
    guard = new AdminGuard();
  });

  it('returns true for admin users', () => {
    expect(guard.canActivate(ctxWithUser({ type: 'admin' }))).toBe(true);
  });

  it('throws UnauthorizedException when there is no user', () => {
    expect(() => guard.canActivate(ctxWithUser(null))).toThrow(
      UnauthorizedException,
    );
  });

  it('throws ForbiddenException for non-admin users', () => {
    expect(() => guard.canActivate(ctxWithUser({ type: 'employee' }))).toThrow(
      ForbiddenException,
    );
  });
});

describe('EmployeeGuard', () => {
  let guard: EmployeeGuard;

  beforeEach(() => {
    guard = new EmployeeGuard();
  });

  it('returns true for employee users', () => {
    expect(guard.canActivate(ctxWithUser({ type: 'employee' }))).toBe(true);
  });

  it('throws UnauthorizedException when there is no user', () => {
    expect(() => guard.canActivate(ctxWithUser(null))).toThrow(
      UnauthorizedException,
    );
  });

  it('throws ForbiddenException for non-employee users', () => {
    expect(() => guard.canActivate(ctxWithUser({ type: 'admin' }))).toThrow(
      ForbiddenException,
    );
  });
});
