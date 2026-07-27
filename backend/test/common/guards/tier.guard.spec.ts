// @ts-nocheck
import 'reflect-metadata';
import { jest } from '@jest/globals';
import { Reflector } from '@nestjs/core';
import type { ExecutionContext } from '@nestjs/common';
import { TierGuard } from '@/common/security/guards/tier.guard';
import type { EntitlementReader } from '@common/security/entitlement-reader';

// Build a fake ExecutionContext whose switchToHttp().getRequest() returns { user }.
const ctxWithUser = (user: unknown): ExecutionContext =>
  ({
    switchToHttp: () => ({ getRequest: () => ({ user }) }),
    getHandler: () => () => undefined,
    getClass: () => class {},
  }) as unknown as ExecutionContext;

describe('TierGuard', () => {
  let guard: TierGuard;
  let reflector: { getAllAndOverride: jest.Mock };
  let entitlement: jest.Mocked<EntitlementReader>;

  beforeEach(() => {
    reflector = { getAllAndOverride: jest.fn() };
    entitlement = {
      isPremium: jest.fn().mockResolvedValue(false),
      invalidate: jest.fn(),
    };
    guard = new TierGuard(reflector as unknown as Reflector, entitlement);
  });

  it('returns true when no @RequiresTier metadata is present (permissive)', async () => {
    reflector.getAllAndOverride.mockReturnValue(undefined);

    await expect(
      guard.canActivate(ctxWithUser({ userId: 'u1' })),
    ).resolves.toBe(true);
  });

  it('throws PREMIUM_REQUIRED (403) for a Free user on a premium route', async () => {
    reflector.getAllAndOverride.mockReturnValue('premium');
    entitlement.isPremium.mockResolvedValue(false);

    await expect(
      guard.canActivate(ctxWithUser({ userId: 'u1' })),
    ).rejects.toMatchObject({ code: 'PREMIUM_REQUIRED' });
  });

  it('returns true for a Premium user', async () => {
    reflector.getAllAndOverride.mockReturnValue('premium');
    entitlement.isPremium.mockResolvedValue(true);

    await expect(
      guard.canActivate(ctxWithUser({ userId: 'u1' })),
    ).resolves.toBe(true);
  });

  it('calls isPremium on the entitlement reader', async () => {
    reflector.getAllAndOverride.mockReturnValue('premium');
    entitlement.isPremium.mockResolvedValue(true);

    await guard.canActivate(ctxWithUser({ userId: 'u1' }));

    // eslint-disable-next-line @typescript-eslint/unbound-method
    expect(entitlement.isPremium).toHaveBeenCalledWith('u1');
  });

  it('throws PREMIUM_REQUIRED when user has no userId', async () => {
    reflector.getAllAndOverride.mockReturnValue('premium');

    await expect(guard.canActivate(ctxWithUser({}))).rejects.toMatchObject({
      code: 'PREMIUM_REQUIRED',
    });
  });
});
