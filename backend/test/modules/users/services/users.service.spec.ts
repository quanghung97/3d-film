// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';

import { UsersService } from '@/modules/users/services/users.service';
import { AppException } from '@/common/exceptions';
import { UserProfile } from '@/modules/users/entities/user-profile.entity';
import { User } from '@/modules/users/entities/user.entity';
import type { OnboardingDto } from '@/modules/users/dto';
import { mockPinoLoggers } from '../../../config/logger-stub';

const USER_ID = '11111111-1111-1111-1111-111111111111';

/**
 * Build a fake transactional EntityManager.
 */
function buildEm(
  options: {
    findOneImpl?: (entity: unknown, where: unknown) => unknown;
    flushThrows?: boolean;
  } = {},
) {
  const persisted: unknown[] = [];
  const created: { entity: unknown; data: Record<string, unknown> }[] = [];
  const nativeDeletes: { entity: unknown; where: unknown }[] = [];

  const txEm = {
    findOne: jest.fn((entity: unknown, where: unknown) =>
      Promise.resolve(options.findOneImpl?.(entity, where) ?? null),
    ),
    create: jest.fn((entity: unknown, data: Record<string, unknown>) => {
      const instance: Record<string, unknown> = { ...data };
      if (!instance.id) instance.id = 'generated-id';
      created.push({ entity, data: instance });
      return instance;
    }),
    persist: jest.fn((e: unknown) => {
      if (Array.isArray(e)) persisted.push(...e);
      else persisted.push(e);
      return txEm;
    }),
    nativeDelete: jest.fn((entity: unknown, where: unknown) => {
      nativeDeletes.push({ entity, where });
      return Promise.resolve(0);
    }),
    flush: jest.fn(() => {
      if (options.flushThrows) {
        return Promise.reject(new Error('DB tx boom'));
      }
      return Promise.resolve();
    }),
  };

  const em = {
    transactional: jest.fn((cb: (tx: typeof txEm) => unknown) => cb(txEm)),
    findOne: jest.fn((entity: unknown, where: unknown) =>
      Promise.resolve(options.findOneImpl?.(entity, where) ?? null),
    ),
    flush: jest.fn(() => {
      if (options.flushThrows) {
        return Promise.reject(new Error('DB tx boom'));
      }
      return Promise.resolve();
    }),
  };

  return { em, txEm, persisted, created, nativeDeletes };
}

const validDescription = 'x'.repeat(60); // 50–500 ok

function buildService(em: unknown) {
  return Test.createTestingModule({
    providers: [
      UsersService,
      { provide: EntityManager, useValue: em },
      ...mockPinoLoggers('UsersService'),
    ],
  })
    .compile()
    .then((ref) => ref.get(UsersService));
}

describe('UsersService.onboarding', () => {
  it('throws VAL-004 when self_description is shorter than 50 chars', async () => {
    const { em } = buildEm();
    const service = await buildService(em);

    const dto: OnboardingDto = {
      self_description: 'too short',
    };

    await expect(service.onboarding(USER_ID, dto)).rejects.toMatchObject({
      code: 'VAL-004',
      status: 400,
    });
    await expect(service.onboarding(USER_ID, dto)).rejects.toBeInstanceOf(
      AppException,
    );
  });

  it('accepts a missing self_description when other answers are present (Skip path)', async () => {
    const { em } = buildEm();
    const service = await buildService(em);

    const dto = {} as OnboardingDto;

    const result = await service.onboarding(USER_ID, dto);
    expect(result).toMatchObject({ status: 'onboarding_saved' });
  });

  it('persists a USER_PROFILE for the user and returns onboarding_saved', async () => {
    const { em, persisted, created } = buildEm();
    const service = await buildService(em);

    const dto: OnboardingDto = {
      self_description: validDescription,
    };

    const result = await service.onboarding(USER_ID, dto);

    expect(result).toMatchObject({ status: 'onboarding_saved' });
    expect(typeof result.profile_id).toBe('string');

    const profileCreate = created.find((c) => c.entity === UserProfile);
    expect(profileCreate).toBeDefined();
    expect(profileCreate?.data.userId).toBe(USER_ID);
    expect(profileCreate?.data.selfDescription).toBe(validDescription);
    expect(persisted).toContain(profileCreate?.data);
  });

  it('accepts missing self_description (Skip path)', async () => {
    const { em, created } = buildEm();
    const service = await buildService(em);

    const dto = {} as OnboardingDto;

    const result = await service.onboarding(USER_ID, dto);

    expect(result).toMatchObject({ status: 'onboarding_saved' });
    const profileCreate = created.find((c) => c.entity === UserProfile);
    expect(profileCreate).toBeDefined();
    expect(profileCreate?.data.userId).toBe(USER_ID);
  });

  it('rejects self_description length 1-49 with VAL-004', async () => {
    const { em } = buildEm();
    const service = await buildService(em);

    const dto: OnboardingDto = {
      self_description: 'x'.repeat(20),
    };

    await expect(service.onboarding(USER_ID, dto)).rejects.toMatchObject({
      code: 'VAL-004',
      status: 400,
    });
  });

  it('deletes the existing UserProfile before creating on re-run (1:1 upsert)', async () => {
    const existing = { id: 'existing-profile-id', userId: USER_ID };
    const { em, nativeDeletes, created } = buildEm({
      findOneImpl: (entity) => (entity === UserProfile ? existing : null),
    });
    const service = await buildService(em);

    await service.onboarding(USER_ID, {
      self_description: validDescription,
    });

    const profileDelete = nativeDeletes.find((d) => d.entity === UserProfile);
    expect(profileDelete).toBeDefined();
    expect((profileDelete?.where as Record<string, unknown>).userId).toBe(
      USER_ID,
    );
    expect(created.find((c) => c.entity === UserProfile)).toBeDefined();
  });

  it('propagates SRV-001 when the transaction/flush fails (no partial save)', async () => {
    const { em } = buildEm({ flushThrows: true });
    const service = await buildService(em);

    const dto: OnboardingDto = {
      self_description: validDescription,
    };

    await expect(service.onboarding(USER_ID, dto)).rejects.toMatchObject({
      code: 'SRV-001',
      status: 500,
    });
  });
});

describe('UsersService.deleteAccount', () => {
  it('soft-deletes via the managed entity so the updatedAt audit hook fires', async () => {
    const user: { id: string; deletedAt?: Date } = { id: USER_ID };
    const { em } = buildEm({
      findOneImpl: (entity) => (entity === User ? user : null),
    });
    const service = await buildService(em);

    const result = await service.deleteAccount(USER_ID);

    expect(result).toEqual({ status: 'account_deleted' });
    expect(em.findOne).toHaveBeenCalledWith(User, { id: USER_ID });
    expect(user.deletedAt).toBeInstanceOf(Date);
  });

  it('is a no-op when the user is already gone (soft-delete filter hides it)', async () => {
    const { em } = buildEm();
    const service = await buildService(em);

    const result = await service.deleteAccount(USER_ID);

    expect(result).toEqual({ status: 'account_deleted' });
  });
});

describe('UsersService.getAppConfig', () => {
  it('returns the public bootstrap config shape', async () => {
    const { em } = buildEm();
    const service = await buildService(em);

    expect(service.getAppConfig()).toEqual({
      default_language: 'en',
      min_app_version: '1.0.0',
      feature_flags: {},
    });
  });
});
