// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { NotFoundException, UnauthorizedException } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';

import { UsersService } from '@/modules/users/services/users.service';
import { User } from '@/modules/users/entities/user.entity';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { Interest } from '@/modules/onboarding/entities/interest.entity';
import { Consent } from '@/modules/onboarding/entities/consent.entity';
import { ENTITLEMENT_READER } from '@common/security/entitlement-reader';
import { mockPinoLoggers } from '../../../config/logger-stub';

const USER_ID = '11111111-1111-1111-1111-111111111111';

/**
 * Build a fake EntityManager.
 */
function buildEm(
  options: {
    findOneImpl?: (entity: unknown, where: unknown) => unknown;
    findImpl?: (entity: unknown, where: unknown) => unknown[];
  } = {},
) {
  const em = {
    findOne: jest.fn((entity: unknown, where: unknown) =>
      Promise.resolve(options.findOneImpl?.(entity, where) ?? null),
    ),
    find: jest.fn((entity: unknown, where: unknown) =>
      Promise.resolve(options.findImpl?.(entity, where) ?? []),
    ),
    flush: jest.fn(() => Promise.resolve()),
  };

  return { em };
}

function buildService(
  em: unknown,
  entitlement = { isPremium: jest.fn().mockResolvedValue(false) },
) {
  return Test.createTestingModule({
    providers: [
      UsersService,
      { provide: EntityManager, useValue: em },
      { provide: ENTITLEMENT_READER, useValue: entitlement },
      ...mockPinoLoggers('UsersService'),
    ],
  })
    .compile()
    .then((ref) => ref.get(UsersService));
}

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

  it('throws NotFoundException when the user does not exist', async () => {
    const { em } = buildEm();
    const service = await buildService(em);

    await expect(service.deleteAccount(USER_ID)).rejects.toThrow(
      NotFoundException,
    );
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

describe('UsersService.getMe', () => {
  it('returns a complete mobile-compatible snapshot', async () => {
    const user = {
      id: USER_ID,
      language: 'vi',
      name: 'Nguyen Van A',
      avatarUrl: null,
      accessMode: 'journal',
      gender: 'male',
      sexualOrientation: 'heterosexuality',
      onboardingCompleted: true,
      preferredInterpretationStyle: 'beginner_friendly',
      preferredInterpretationLength: 'brief',
    };
    const birthData = {
      ownerUserId: USER_ID,
      birthDate: '1990-01-01',
      birthTime: '08:30:00',
    };
    const interests = [{ userId: USER_ID, interestKey: 'career' }];
    const consents = [
      { userId: USER_ID, consentType: 'tos', granted: true },
      {
        userId: USER_ID,
        consentType: 'finance_disclaimer',
        granted: true,
      },
    ];
    const entitlement = { isPremium: jest.fn().mockResolvedValue(true) };
    const { em } = buildEm({
      findOneImpl: (entity) => {
        if (entity === User) return user;
        if (entity === BirthData) return birthData;
        return null;
      },
      findImpl: (entity) => {
        if (entity === Interest) return interests;
        if (entity === Consent) return consents;
        return [];
      },
    });
    const service = await buildService(em, entitlement);

    await expect(service.getMe(USER_ID)).resolves.toEqual({
      success: true,
      message: 'User profile retrieved',
      data: {
        user_id: USER_ID,
        is_new_user: false,
        has_completed_onboarding: true,
        language: 'vi',
        name: 'Nguyen Van A',
        avatar_url: null,
        access_mode: 'journal',
        gender: 'male',
        sexual_orientation: 'heterosexuality',
        birth_date: '1990-01-01',
        birth_time_knowledge: 'known',
        birth_hour: 8,
        birth_minute: 30,
        interests: ['career'],
        reading_voice: 'beginner_friendly',
        reading_length: 'brief',
        is_pro: true,
        consent_accepted: true,
      },
    });

    expect(entitlement.isPremium).toHaveBeenCalledWith(USER_ID);
  });

  it('returns empty optional collections and null birth fields before onboarding', async () => {
    const user = {
      id: USER_ID,
      language: 'en',
      name: null,
      avatarUrl: null,
      accessMode: null,
      gender: null,
      sexualOrientation: null,
      onboardingCompleted: false,
      preferredInterpretationStyle: 'beginner_friendly',
      preferredInterpretationLength: 'brief',
    };
    const { em } = buildEm({
      findOneImpl: (entity) => (entity === User ? user : null),
    });
    const service = await buildService(em);

    const result = await service.getMe(USER_ID);

    expect(result.data).toMatchObject({
      birth_date: null,
      birth_time_knowledge: null,
      birth_hour: null,
      birth_minute: null,
      interests: [],
      consent_accepted: false,
    });
  });

  it('requires both mandatory consent rows for consent_accepted', async () => {
    const user = {
      id: USER_ID,
      language: 'en',
      onboardingCompleted: true,
      preferredInterpretationStyle: 'beginner_friendly',
      preferredInterpretationLength: 'brief',
    };
    const { em } = buildEm({
      findOneImpl: (entity) => (entity === User ? user : null),
      findImpl: (entity) =>
        entity === Consent
          ? [{ userId: USER_ID, consentType: 'tos', granted: true }]
          : [],
    });
    const service = await buildService(em);

    const result = await service.getMe(USER_ID);

    expect(result.data.consent_accepted).toBe(false);
  });

  it('throws UnauthorizedException when the JWT user no longer exists', async () => {
    const { em } = buildEm();
    const service = await buildService(em);

    await expect(service.getMe(USER_ID)).rejects.toBeInstanceOf(
      UnauthorizedException,
    );
  });
});
