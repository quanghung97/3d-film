// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { UnauthorizedException } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';

import { OnboardingService } from '@/modules/onboarding/services/onboarding.service';
import { CustomerChartResolverService } from '@/modules/identity/services/customer-chart-resolver.service';
import { LifeMapService } from '@/modules/life-map/services/life-map.service';
import { ENTITLEMENT_READER } from '@/common/security/entitlement-reader';
import { User } from '@/modules/users/entities/user.entity';
import { UserOnboarding } from '@/modules/onboarding/entities/user-onboarding.entity';
import { Interest } from '@/modules/onboarding/entities/interest.entity';
import { Consent } from '@/modules/onboarding/entities/consent.entity';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { AppException } from '@/common/exceptions';

const USER_ID = '11111111-1111-1111-1111-111111111111';

const lifeMapMock = { generateAhaMoment: jest.fn(() => Promise.resolve(null)) };

function buildEm(user: Record<string, unknown> | null) {
  const created: { entity: unknown; data: Record<string, unknown> }[] = [];
  const persisted: unknown[] = [];

  const txEm = {
    findOne: jest.fn((entity: unknown) =>
      Promise.resolve(entity === User ? user : null),
    ),
    create: jest.fn((entity: unknown, data: Record<string, unknown>) => {
      const instance = { ...data };
      created.push({ entity, data: instance });
      return instance;
    }),
    persist: jest.fn((e: unknown) => {
      if (Array.isArray(e)) persisted.push(...e);
      else persisted.push(e);
      return txEm;
    }),
    flush: jest.fn(() => Promise.resolve()),
  };

  const em = {
    transactional: jest.fn((cb: (tx: typeof txEm) => unknown) => cb(txEm)),
    findOne: jest.fn((entity: unknown) =>
      Promise.resolve(entity === User ? user : null),
    ),
    flush: jest.fn(() => Promise.resolve()),
  };

  return { em, txEm, created, persisted };
}

const validDto = {
  name: 'Alice',
  gender: 'female',
  selected_interest: 'career',
  birth_time_known: true,
  birth_date: '1990-01-01',
  birth_time: '10:30:00',
  birth_city: 'Hanoi',
  timezone: 'Asia/Ho_Chi_Minh',
  tos_accepted: true,
  finance_disclaimer_shown: true,
};

describe('OnboardingService.complete', () => {
  let identity: { bootstrap: jest.Mock };
  let entitlement: { isPremium: jest.Mock };

  const buildService = async (em: unknown) => {
    const moduleRef = await Test.createTestingModule({
      providers: [
        OnboardingService,
        { provide: EntityManager, useValue: em },
        { provide: CustomerChartResolverService, useValue: identity },
        { provide: ENTITLEMENT_READER, useValue: entitlement },
        { provide: LifeMapService, useValue: lifeMapMock },
      ],
    }).compile();
    return moduleRef.get(OnboardingService);
  };

  beforeEach(() => {
    identity = {
      bootstrap: jest.fn(() =>
        Promise.resolve({ customerId: 'cust-1', chartId: 'chart-1' }),
      ),
    };
    entitlement = { isPremium: jest.fn(() => Promise.resolve(true)) };
  });

  it('complete-onboarding-valid: writes User + UserOnboarding + Interest + 2 Consent rows and calls identity.bootstrap when birth_time_known=true', async () => {
    const user: Record<string, unknown> = {
      id: USER_ID,
      onboardingCompleted: false,
    };
    const { em, txEm, created } = buildEm(user);
    const service = await buildService(em);

    const result = await service.complete(USER_ID, validDto);

    expect(result).toEqual({
      onboarding_completed: true,
      access_mode: 'life_map',
    });
    expect(user.onboardingCompleted).toBe(true);
    expect(user.accessMode).toBe('life_map');
    expect(user.gender).toBe('female');

    expect(created.find((c) => c.entity === UserOnboarding)).toBeDefined();
    expect(created.find((c) => c.entity === Interest)?.data).toMatchObject({
      userId: USER_ID,
      interestKey: 'career',
    });
    const consents = created.filter((c) => c.entity === Consent);
    expect(consents).toHaveLength(2);

    expect(identity.bootstrap).toHaveBeenCalledWith(
      USER_ID,
      expect.objectContaining({
        name: 'Alice',
        gender: 'female',
        birthDate: '1990-01-01',
        birthTime: '10:30:00',
        birthCity: 'Hanoi',
        timezone: 'Asia/Ho_Chi_Minh',
      }),
    );
    // PRIN-004 — birth_time_known=true never writes BirthData directly.
    expect(created.find((c) => c.entity === BirthData)).toBeUndefined();
  });

  it('complete (birth_time_known=true): surfaces the caller birth-data snapshot incl. chartResult from core-vedic', async () => {
    const user: Record<string, unknown> = {
      id: USER_ID,
      onboardingCompleted: false,
    };
    const { em } = buildEm(user);
    const birthDataRow = {
      ownerUserId: USER_ID,
      birthDate: '1990-01-01',
      birthCity: 'Hanoi',
      timezone: 'Asia/Ho_Chi_Minh',
      timeVerified: true,
      chartId: 'chart-1',
      customerId: 'cust-1',
      chartResult: { planets: ['Sun'] },
    };
    // After the transaction `complete()` re-reads BirthData to build the response.
    em.findOne.mockImplementation((entity: unknown) =>
      Promise.resolve(
        entity === User ? user : entity === BirthData ? birthDataRow : null,
      ),
    );
    const service = await buildService(em);

    const result = await service.complete(USER_ID, validDto);

    expect(result.birthData).toMatchObject({
      birthDate: '1990-01-01',
      birthCity: 'Hanoi',
      chartId: 'chart-1',
      chartResult: { planets: ['Sun'] },
    });
  });

  it('birth_time_known=false: skips identity.bootstrap and writes BirthData directly with no birthTime, access_mode=journal', async () => {
    const user: Record<string, unknown> = {
      id: USER_ID,
      onboardingCompleted: false,
    };
    const { em, created } = buildEm(user);
    const service = await buildService(em);

    const dto = {
      ...validDto,
      birth_time_known: false,
      birth_time: undefined,
    };

    const result = await service.complete(USER_ID, dto);

    expect(result).toEqual({
      onboarding_completed: true,
      access_mode: 'journal',
    });
    expect(user.accessMode).toBe('journal');
    expect(identity.bootstrap).not.toHaveBeenCalled();

    const birthData = created.find((c) => c.entity === BirthData);
    expect(birthData).toBeDefined();
    expect(birthData?.data).toMatchObject({
      ownerUserId: USER_ID,
      birthDate: '1990-01-01',
      birthCity: 'Hanoi',
      timezone: 'Asia/Ho_Chi_Minh',
    });
    expect(birthData?.data.birthTime).toBeUndefined();
  });

  it('birth-data-immutable: a second complete() call is rejected with AUTH-003 (403) and performs no write', async () => {
    const user: Record<string, unknown> = {
      id: USER_ID,
      onboardingCompleted: true,
    };
    const { em, created } = buildEm(user);
    const service = await buildService(em);

    await expect(service.complete(USER_ID, validDto)).rejects.toMatchObject({
      code: 'AUTH-003',
      status: 403,
    });
    await expect(service.complete(USER_ID, validDto)).rejects.toBeInstanceOf(
      AppException,
    );
    expect(created).toHaveLength(0);
    expect(identity.bootstrap).not.toHaveBeenCalled();
  });

  it('throws UnauthorizedException when the JWT subject has no matching User row', async () => {
    const { em } = buildEm(null);
    const service = await buildService(em);

    await expect(service.complete(USER_ID, validDto)).rejects.toBeInstanceOf(
      UnauthorizedException,
    );
  });

  it('Free tier: preferred_interpretation_length is capped to brief when the caller is not premium', async () => {
    entitlement.isPremium = jest.fn(() => Promise.resolve(false));
    const user: Record<string, unknown> = {
      id: USER_ID,
      onboardingCompleted: false,
    };
    const { em } = buildEm(user);
    const service = await buildService(em);

    await service.complete(USER_ID, {
      ...validDto,
      preferred_interpretation_length: 'deep',
    });

    expect(user.preferredInterpretationLength).toBe('brief');
  });

  it('Premium: preferred_interpretation_length is honored as requested', async () => {
    entitlement.isPremium = jest.fn(() => Promise.resolve(true));
    const user: Record<string, unknown> = {
      id: USER_ID,
      onboardingCompleted: false,
    };
    const { em } = buildEm(user);
    const service = await buildService(em);

    await service.complete(USER_ID, {
      ...validDto,
      preferred_interpretation_length: 'deep',
    });

    expect(user.preferredInterpretationLength).toBe('deep');
  });

  it('no entitlement reader wired: fails safe to brief (same pattern as QuotaService)', async () => {
    const user: Record<string, unknown> = {
      id: USER_ID,
      onboardingCompleted: false,
    };
    const { em } = buildEm(user);
    const moduleRef = await Test.createTestingModule({
      providers: [
        OnboardingService,
        { provide: EntityManager, useValue: em },
        { provide: CustomerChartResolverService, useValue: identity },
        { provide: LifeMapService, useValue: lifeMapMock },
      ],
    }).compile();
    const service = moduleRef.get(OnboardingService);

    await service.complete(USER_ID, {
      ...validDto,
      preferred_interpretation_length: 'deep',
    });

    expect(user.preferredInterpretationLength).toBe('brief');
  });
});

describe('OnboardingService.updatePreferences', () => {
  let entitlement: { isPremium: jest.Mock };

  const buildService = async (em: unknown) => {
    const moduleRef = await Test.createTestingModule({
      providers: [
        OnboardingService,
        { provide: EntityManager, useValue: em },
        { provide: CustomerChartResolverService, useValue: {} },
        { provide: ENTITLEMENT_READER, useValue: entitlement },
        { provide: LifeMapService, useValue: lifeMapMock },
      ],
    }).compile();
    return moduleRef.get(OnboardingService);
  };

  beforeEach(() => {
    entitlement = { isPremium: jest.fn(() => Promise.resolve(true)) };
  });

  it('preferences-update: updates style/length in place, no IAP/entitlement purchase check required', async () => {
    const user: Record<string, unknown> = {
      id: USER_ID,
      preferredInterpretationStyle: 'beginner_friendly',
      preferredInterpretationLength: 'brief',
    };
    const { em } = buildEm(user);
    const service = await buildService(em);

    const result = await service.updatePreferences(USER_ID, {
      preferred_interpretation_style: 'poetic_storyteller',
      preferred_interpretation_length: 'balanced',
    });

    expect(result).toEqual({
      preferred_interpretation_style: 'poetic_storyteller',
      preferred_interpretation_length: 'balanced',
    });
    expect(user.preferredInterpretationStyle).toBe('poetic_storyteller');
    expect(user.preferredInterpretationLength).toBe('balanced');
  });

  it('caps preferred_interpretation_length to brief for a Free-tier caller', async () => {
    entitlement.isPremium = jest.fn(() => Promise.resolve(false));
    const user: Record<string, unknown> = {
      id: USER_ID,
      preferredInterpretationStyle: 'beginner_friendly',
      preferredInterpretationLength: 'brief',
    };
    const { em } = buildEm(user);
    const service = await buildService(em);

    const result = await service.updatePreferences(USER_ID, {
      preferred_interpretation_length: 'deep',
    });

    expect(result.preferred_interpretation_length).toBe('brief');
  });

  it('leaves a field untouched when omitted from the request', async () => {
    const user: Record<string, unknown> = {
      id: USER_ID,
      preferredInterpretationStyle: 'classic_jyotishi',
      preferredInterpretationLength: 'balanced',
    };
    const { em } = buildEm(user);
    const service = await buildService(em);

    const result = await service.updatePreferences(USER_ID, {
      preferred_interpretation_style: 'warm_friend',
    });

    expect(result).toEqual({
      preferred_interpretation_style: 'warm_friend',
      preferred_interpretation_length: 'balanced',
    });
  });

  it('throws UnauthorizedException when the JWT subject has no matching User row', async () => {
    const { em } = buildEm(null);
    const service = await buildService(em);

    await expect(
      service.updatePreferences(USER_ID, {
        preferred_interpretation_style: 'warm_friend',
      }),
    ).rejects.toBeInstanceOf(UnauthorizedException);
  });
});
