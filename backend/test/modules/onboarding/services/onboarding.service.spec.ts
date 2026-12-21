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
import { UsersService } from '@/modules/users/services/users.service';
import { AuthService } from '@/modules/auth/services/auth.service';

const USER_ID = '11111111-1111-1111-1111-111111111111';

const lifeMapMock = {
  generateAhaMoment: jest.fn(() => Promise.resolve(null)),
  invalidateInterpretations: jest.fn(() => Promise.resolve()),
};

function deferred() {
  let resolve!: () => void;
  const promise = new Promise<void>((resolvePromise) => {
    resolve = resolvePromise;
  });
  return { promise, resolve };
}

// The top-level and transactional EMs share an in-memory store so assertions
// observe committed onboarding state regardless of the code path that wrote it.
function buildEm(
  user: Record<string, unknown> | null,
  options: {
    onboarding?: Record<string, unknown> | null;
    birthData?: Record<string, unknown> | null;
    interests?: Record<string, unknown>[];
    consents?: Record<string, unknown>[];
    serializeTransactions?: boolean;
    rollbackOnError?: boolean;
  } = {},
) {
  const created: { entity: unknown; data: Record<string, unknown> }[] = [];
  const persisted: unknown[] = [];
  let birthDataByOwner = options.birthData ?? null;
  let onboardingByUser = options.onboarding ?? null;
  let interests = [...(options.interests ?? [])];
  let consents = [...(options.consents ?? [])];

  const create = jest.fn((entity: unknown, data: Record<string, unknown>) => {
    const instance = { ...data };
    created.push({ entity, data: instance });
    if (entity === BirthData) {
      birthDataByOwner = instance;
    }
    if (entity === UserOnboarding) {
      onboardingByUser = instance;
    }
    if (entity === Interest) {
      interests.push(instance);
    }
    if (entity === Consent) {
      consents.push(instance);
    }
    return instance;
  });
  const persist = jest.fn((e: unknown) => {
    if (Array.isArray(e)) persisted.push(...e);
    else persisted.push(e);
  });

  const txEm = {
    findOne: jest.fn((entity: unknown) => {
      if (entity === User) return Promise.resolve(user);
      if (entity === UserOnboarding) return Promise.resolve(onboardingByUser);
      if (entity === BirthData) return Promise.resolve(birthDataByOwner);
      return Promise.resolve(null);
    }),
    create,
    find: jest.fn((entity: unknown) => {
      if (entity === Interest) return Promise.resolve(interests);
      if (entity === Consent) return Promise.resolve(consents);
      return Promise.resolve([]);
    }),
    persist: jest.fn((e: unknown) => {
      persist(e);
      return txEm;
    }),
    nativeDelete: jest.fn((entity: unknown) => {
      if (entity === Interest) interests = [];
      return Promise.resolve(0);
    }),
    getConnection: () => ({ execute: jest.fn(() => Promise.resolve()) }),
    getTransactionContext: jest.fn(),
    flush: jest.fn(() => Promise.resolve()),
  };

  const runTransaction = async (cb: (tx: typeof txEm) => unknown) => {
    const onboardingRecord = onboardingByUser;
    const birthDataRecord = birthDataByOwner;
    const userSnapshot = user && { ...user };
    const onboardingSnapshot = onboardingByUser && { ...onboardingByUser };
    const birthDataSnapshot = birthDataByOwner && { ...birthDataByOwner };
    const interestsSnapshot = interests.map((interest) => ({ ...interest }));
    const consentsSnapshot = consents.map((consent) => ({ ...consent }));
    const createdLength = created.length;
    const persistedLength = persisted.length;

    try {
      return await cb(txEm);
    } catch (error) {
      if (options.rollbackOnError !== false) {
        const restore = (
          target: Record<string, unknown> | null,
          snapshot: Record<string, unknown> | null,
        ) => {
          if (!target || !snapshot) return;
          for (const key of Object.keys(target)) delete target[key];
          Object.assign(target, snapshot);
        };
        restore(user, userSnapshot);
        restore(onboardingRecord, onboardingSnapshot);
        restore(birthDataRecord, birthDataSnapshot);
        onboardingByUser = onboardingRecord;
        birthDataByOwner = birthDataRecord;
        interests = interestsSnapshot;
        consents = consentsSnapshot;
        created.splice(createdLength);
        persisted.splice(persistedLength);
      }
      throw error;
    }
  };
  let transactionTail: Promise<unknown> = Promise.resolve();

  const em = {
    transactional: jest.fn((cb: (tx: typeof txEm) => unknown) => {
      if (!options.serializeTransactions) {
        return runTransaction(cb);
      }
      const transaction = transactionTail.then(() => runTransaction(cb));
      transactionTail = transaction.catch(() => undefined);
      return transaction;
    }),
    findOne: jest.fn((entity: unknown) => {
      if (entity === User) return Promise.resolve(user);
      if (entity === UserOnboarding) return Promise.resolve(onboardingByUser);
      if (entity === BirthData) return Promise.resolve(birthDataByOwner);
      return Promise.resolve(null);
    }),
    create,
    find: jest.fn((entity: unknown) => {
      if (entity === Interest) return Promise.resolve(interests);
      if (entity === Consent) return Promise.resolve(consents);
      return Promise.resolve([]);
    }),
    persist,
    flush: jest.fn(() => Promise.resolve()),
  };

  return { em, txEm, created, persisted };
}

function consentSnapshot(overrides: Record<string, unknown> = {}) {
  return {
    user_id: USER_ID,
    is_new_user: false,
    has_completed_onboarding: false,
    language: 'vi',
    email: 'alice@example.com',
    name: 'Alice',
    name_source: 'onboarding',
    avatar_url: null,
    access_mode: null,
    gender: 'female',
    birth_date: '1990-01-01',
    birth_city: 'Hanoi',
    birth_timezone: 'Asia/Ho_Chi_Minh',
    birth_latitude: null,
    birth_longitude: null,
    birth_time_knowledge: 'unknown',
    birth_hour: null,
    birth_minute: null,
    interests: ['career'],
    reading_voice: 'warm_friend',
    reading_length: 'brief',
    consent_accepted: false,
    profile_submitted_at: '2026-09-11T00:00:00.000Z',
    last_submitted_checkpoint: 'readingLength',
    next_required_checkpoint: 'consent',
    is_pro: false,
    ...overrides,
  };
}

describe('OnboardingService.update', () => {
  beforeEach(() => {
    lifeMapMock.generateAhaMoment.mockClear();
    lifeMapMock.invalidateInterpretations.mockClear();
  });

  const buildCheckpointService = async (
    em: unknown,
    users: { getCanonicalSnapshot: jest.Mock },
    entitlement: { isPremium: jest.Mock } = {
      isPremium: jest.fn(() => Promise.resolve(false)),
    },
    auth: { issueSession: jest.Mock } = { issueSession: jest.fn() },
    identity: { bootstrap: jest.Mock } = {
      bootstrap: jest.fn().mockResolvedValue({
        customerId: 'customer-default',
        chartId: 'chart-default',
      }),
    },
  ) => {
    const moduleRef = await Test.createTestingModule({
      providers: [
        OnboardingService,
        { provide: EntityManager, useValue: em },
        { provide: CustomerChartResolverService, useValue: identity },
        { provide: ENTITLEMENT_READER, useValue: entitlement },
        { provide: LifeMapService, useValue: lifeMapMock },
        { provide: UsersService, useValue: users },
        { provide: AuthService, useValue: auth },
      ],
    }).compile();
    return moduleRef.get(OnboardingService);
  };

  it('persists a submitted Profile and returns the canonical next checkpoint', async () => {
    const user: Record<string, unknown> = {
      id: USER_ID,
      onboardingCompleted: false,
    };
    const { em, created } = buildEm(user);
    const users = {
      getCanonicalSnapshot: jest.fn(() =>
        Promise.resolve({
          user_id: USER_ID,
          name: 'Alice',
          name_source: 'onboarding',
          next_required_checkpoint: 'birthDate',
        }),
      ),
    };
    const auth = { issueSession: jest.fn() };
    const moduleRef = await Test.createTestingModule({
      providers: [
        OnboardingService,
        { provide: EntityManager, useValue: em },
        { provide: CustomerChartResolverService, useValue: {} },
        { provide: ENTITLEMENT_READER, useValue: { isPremium: jest.fn() } },
        { provide: LifeMapService, useValue: lifeMapMock },
        { provide: UsersService, useValue: users },
        { provide: AuthService, useValue: auth },
      ],
    }).compile();
    const service = moduleRef.get(OnboardingService);

    const result = await service.update(USER_ID, {
      checkpoint: 'profile',
      name: ' Alice ',
      gender: 'female',
    });

    expect(user).toMatchObject({
      name: 'Alice',
      nameSource: 'onboarding',
      gender: 'female',
    });
    expect(user).not.toHaveProperty('sexualOrientation');
    expect(
      created.find((entry) => entry.entity === UserOnboarding)?.data,
    ).toMatchObject({
      userId: USER_ID,
      lastSubmittedCheckpoint: 'profile',
    });
    expect(result).toEqual(
      await users.getCanonicalSnapshot.mock.results[0].value,
    );
    expect(auth.issueSession).not.toHaveBeenCalled();
  });

  it('rejects a Profile checkpoint when gender is missing', async () => {
    const user: Record<string, unknown> = {
      id: USER_ID,
      onboardingCompleted: false,
      name: 'Alice',
      gender: 'female',
      sexualOrientation: 'queer',
    };
    const onboarding = {
      userId: USER_ID,
      profileSubmittedAt: new Date('2026-09-11T00:00:00.000Z'),
    };
    const { em } = buildEm(user, { onboarding });
    const users = {
      getCanonicalSnapshot: jest.fn(() =>
        Promise.resolve({ next_required_checkpoint: 'birthDate' }),
      ),
    };
    const service = await buildCheckpointService(em, users);

    await expect(
      service.update(USER_ID, {
        checkpoint: 'profile',
        name: 'Alice',
        gender: null,
      }),
    ).rejects.toMatchObject({ code: 'VAL-001', status: 400 });

    expect(user.gender).toBe('female');
    expect(user.sexualOrientation).toBe('queer');
  });

  it('ignores known fields from other checkpoints in a full Profile snapshot', async () => {
    const user: Record<string, unknown> = {
      id: USER_ID,
      onboardingCompleted: false,
      name: 'Alice',
      nameSource: 'onboarding',
      gender: 'female',
      sexualOrientation: 'queer',
      preferredInterpretationStyle: 'warm_friend',
      preferredInterpretationLength: 'brief',
    };
    const onboarding = {
      userId: USER_ID,
      profileSubmittedAt: new Date('2026-09-11T00:00:00.000Z'),
      birthTimeKnown: false,
      selectedInterest: 'career',
      readingLengthSubmittedAt: new Date('2026-09-11T00:01:00.000Z'),
    };
    const birthData = {
      ownerUserId: USER_ID,
      birthDate: '1990-01-01',
      birthCity: 'Hanoi',
      timezone: 'Asia/Ho_Chi_Minh',
      birthTime: '10:30:00',
      latitude: 21.0285,
      longitude: 105.8542,
    };
    const { em, created } = buildEm(user, { onboarding, birthData });
    const users = {
      getCanonicalSnapshot: jest.fn(() =>
        Promise.resolve({ next_required_checkpoint: 'consent' }),
      ),
    };
    const service = await buildCheckpointService(em, users);

    await service.update(USER_ID, {
      checkpoint: 'profile',
      name: 'Alice Updated',
      gender: 'other',
      birth_date: '2001-02-03',
      birth_city: 'Da Nang',
      timezone: 'UTC',
      birth_latitude: 16.0544,
      birth_longitude: 108.2022,
      birth_time_knowledge: 'known',
      birth_time: '09:00:00',
      selected_interest: 'love',
      reading_voice: 'classic_jyotishi',
      reading_length: 'deep',
      tos_accepted: true,
      finance_disclaimer_shown: true,
    });

    expect(user).toMatchObject({
      name: 'Alice Updated',
      nameSource: 'onboarding',
      gender: 'other',
      sexualOrientation: 'queer',
      preferredInterpretationStyle: 'warm_friend',
      preferredInterpretationLength: 'brief',
    });
    expect(onboarding).toMatchObject({
      birthTimeKnown: false,
      selectedInterest: 'career',
      lastSubmittedCheckpoint: 'profile',
    });
    expect(birthData).toEqual({
      ownerUserId: USER_ID,
      birthDate: '1990-01-01',
      birthCity: 'Hanoi',
      timezone: 'Asia/Ho_Chi_Minh',
      birthTime: '10:30:00',
      latitude: 21.0285,
      longitude: 105.8542,
    });
    expect(created).toHaveLength(0);
  });

  it('upserts only birth_date at the birthDate checkpoint and preserves Profile data', async () => {
    const user: Record<string, unknown> = {
      id: USER_ID,
      onboardingCompleted: false,
      name: 'Alice',
      nameSource: 'onboarding',
    };
    const onboarding = {
      userId: USER_ID,
      profileSubmittedAt: new Date('2026-09-11T00:00:00.000Z'),
    };
    const { em, created } = buildEm(user, { onboarding });
    const users = {
      getCanonicalSnapshot: jest.fn(() =>
        Promise.resolve({
          user_id: USER_ID,
          birth_date: '1990-01-01',
          next_required_checkpoint: 'birthPlace',
        }),
      ),
    };
    const moduleRef = await Test.createTestingModule({
      providers: [
        OnboardingService,
        { provide: EntityManager, useValue: em },
        { provide: CustomerChartResolverService, useValue: {} },
        { provide: ENTITLEMENT_READER, useValue: { isPremium: jest.fn() } },
        { provide: LifeMapService, useValue: lifeMapMock },
        { provide: UsersService, useValue: users },
        { provide: AuthService, useValue: { issueSession: jest.fn() } },
      ],
    }).compile();
    const service = moduleRef.get(OnboardingService);

    const result = await service.update(USER_ID, {
      checkpoint: 'birthDate',
      birth_date: '1990-01-01',
      name: 'A later client snapshot must not overwrite this profile name',
    });

    expect(
      created.find((entry) => entry.entity === BirthData)?.data,
    ).toMatchObject({
      ownerUserId: USER_ID,
      birthDate: '1990-01-01',
    });
    expect(onboarding).toMatchObject({
      lastSubmittedCheckpoint: 'birthDate',
    });
    expect(user.name).toBe('Alice');
    expect(result).toMatchObject({
      next_required_checkpoint: 'birthPlace',
    });
  });

  it('upserts birth place coordinates without overwriting an earlier birth date', async () => {
    const user = { id: USER_ID, onboardingCompleted: false };
    const onboarding = {
      userId: USER_ID,
      profileSubmittedAt: new Date('2026-09-11T00:00:00.000Z'),
    };
    const birthData = { ownerUserId: USER_ID, birthDate: '1990-01-01' };
    const { em } = buildEm(user, { onboarding, birthData });
    const users = {
      getCanonicalSnapshot: jest.fn(() =>
        Promise.resolve({ next_required_checkpoint: 'birthTimeKnowledge' }),
      ),
    };
    const service = await buildCheckpointService(em, users);

    await service.update(USER_ID, {
      checkpoint: 'birthPlace',
      birth_city: 'Hanoi',
      timezone: 'Asia/Ho_Chi_Minh',
      birth_latitude: 21.0285,
      birth_longitude: 105.8542,
      birth_date: '2000-01-01',
    });

    expect(birthData).toMatchObject({
      birthDate: '1990-01-01',
      birthCity: 'Hanoi',
      timezone: 'Asia/Ho_Chi_Minh',
      latitude: 21.0285,
      longitude: 105.8542,
    });
    expect(onboarding.lastSubmittedCheckpoint).toBe('birthPlace');
  });

  it('rejects unknown birth-time knowledge and keeps the saved time untouched', async () => {
    const user = { id: USER_ID, onboardingCompleted: false };
    const onboarding = {
      userId: USER_ID,
      profileSubmittedAt: new Date('2026-09-11T00:00:00.000Z'),
      birthTimeKnown: true,
      selectedInterest: 'career',
    };
    const birthData = {
      ownerUserId: USER_ID,
      birthDate: '1990-01-01',
      birthCity: 'Hanoi',
      timezone: 'Asia/Ho_Chi_Minh',
      birthTime: '10:30:00',
      timeVerified: true,
    };
    const { em } = buildEm(user, { onboarding, birthData });
    const users = {
      getCanonicalSnapshot: jest.fn(() =>
        Promise.resolve({ next_required_checkpoint: 'preferences' }),
      ),
    };
    const service = await buildCheckpointService(em, users);

    await expect(
      service.update(USER_ID, {
        checkpoint: 'birthTimeKnowledge',
        birth_time_knowledge: 'unknown',
      }),
    ).rejects.toMatchObject({ code: 'VAL-001', status: 400 });

    expect(onboarding.birthTimeKnown).toBe(true);
    expect(onboarding.lastSubmittedCheckpoint).toBeUndefined();
    expect(birthData.birthTime).toBe('10:30:00');
    expect(birthData.timeVerified).toBe(true);
  });

  it('lets a reopened legacy unknown-time user switch to known knowledge', async () => {
    const user = { id: USER_ID, onboardingCompleted: false };
    const onboarding = {
      userId: USER_ID,
      profileSubmittedAt: new Date('2026-09-11T00:00:00.000Z'),
      birthTimeKnown: false,
      selectedInterest: 'career',
    };
    const birthData = {
      ownerUserId: USER_ID,
      birthDate: '1990-01-01',
      birthCity: 'Hanoi',
      timezone: 'Asia/Ho_Chi_Minh',
      latitude: 21.0285,
      longitude: 105.8542,
    };
    const { em } = buildEm(user, { onboarding, birthData });
    const users = {
      getCanonicalSnapshot: jest.fn(() =>
        Promise.resolve({ next_required_checkpoint: 'birthTimeKnowledge' }),
      ),
    };
    const service = await buildCheckpointService(em, users);

    await service.update(USER_ID, {
      checkpoint: 'birthTimeKnowledge',
      birth_time_knowledge: 'known',
    });

    expect(onboarding.birthTimeKnown).toBe(true);
    expect(onboarding.lastSubmittedCheckpoint).toBe('birthTimeKnowledge');
  });

  it('accepts a birth time only after known knowledge was saved', async () => {
    const user = { id: USER_ID, onboardingCompleted: false };
    const onboarding = {
      userId: USER_ID,
      profileSubmittedAt: new Date('2026-09-11T00:00:00.000Z'),
      birthTimeKnown: true,
    };
    const birthData = {
      ownerUserId: USER_ID,
      birthDate: '1990-01-01',
      birthCity: 'Hanoi',
      timezone: 'Asia/Ho_Chi_Minh',
    };
    const { em } = buildEm(user, { onboarding, birthData });
    const users = {
      getCanonicalSnapshot: jest.fn(() =>
        Promise.resolve({ next_required_checkpoint: 'preferences' }),
      ),
    };
    const service = await buildCheckpointService(em, users);

    await service.update(USER_ID, {
      checkpoint: 'birthTime',
      birth_time: '10:30:00',
    });

    expect(birthData.birthTime).toBe('10:30:00');
    expect(onboarding.lastSubmittedCheckpoint).toBe('birthTime');
  });

  it('rejects a birth-time submission while saved knowledge is unknown', async () => {
    const user = { id: USER_ID, onboardingCompleted: false };
    const onboarding = {
      userId: USER_ID,
      profileSubmittedAt: new Date('2026-09-11T00:00:00.000Z'),
      birthTimeKnown: false,
    };
    const birthData = {
      ownerUserId: USER_ID,
      birthDate: '1990-01-01',
      birthCity: 'Hanoi',
      timezone: 'Asia/Ho_Chi_Minh',
    };
    const { em } = buildEm(user, { onboarding, birthData });
    const users = {
      getCanonicalSnapshot: jest.fn(() =>
        Promise.resolve({ next_required_checkpoint: 'preferences' }),
      ),
    };
    const service = await buildCheckpointService(em, users);

    await expect(
      service.update(USER_ID, {
        checkpoint: 'birthTime',
        birth_time: '10:30:00',
      }),
    ).rejects.toMatchObject({ code: 'VAL-001', status: 400 });
    expect(birthData.birthTime).toBeUndefined();
  });

  it('rejects a future checkpoint before it mutates persisted onboarding state', async () => {
    const user = { id: USER_ID, onboardingCompleted: false };
    const { em } = buildEm(user);
    const users = {
      getCanonicalSnapshot: jest.fn(() =>
        Promise.resolve({ next_required_checkpoint: 'profile' }),
      ),
    };
    const service = await buildCheckpointService(em, users);

    await expect(
      service.update(USER_ID, {
        checkpoint: 'readingLength',
        reading_length: 'deep',
      }),
    ).rejects.toMatchObject({ code: 'VAL-001', status: 400 });
    expect(em.transactional).not.toHaveBeenCalled();
  });

  it('rejects known-time consent before bootstrap while readingLength is still required', async () => {
    const user = {
      id: USER_ID,
      onboardingCompleted: false,
      name: 'Alice',
      gender: 'female',
      preferredInterpretationStyle: 'warm_friend',
      preferredInterpretationLength: 'brief',
    };
    const onboarding = {
      userId: USER_ID,
      profileSubmittedAt: new Date('2026-09-11T00:00:00.000Z'),
      birthTimeKnown: true,
      selectedInterest: 'career',
    };
    const birthData = {
      ownerUserId: USER_ID,
      birthDate: '1990-01-01',
      birthCity: 'Hanoi',
      timezone: 'Asia/Ho_Chi_Minh',
      latitude: 21.0285,
      longitude: 105.8542,
      birthTime: '10:30:00',
      timeVerified: false,
    };
    const { em } = buildEm(user, {
      onboarding,
      birthData,
      interests: [{ userId: USER_ID, interestKey: 'career' }],
    });
    const users = {
      getCanonicalSnapshot: jest.fn(() =>
        Promise.resolve(
          consentSnapshot({
            birth_time_knowledge: 'known',
            birth_hour: 10,
            birth_minute: 30,
            birth_latitude: 21.0285,
            birth_longitude: 105.8542,
            reading_length: 'brief',
            next_required_checkpoint: 'readingLength',
          }),
        ),
      ),
    };
    const identity = { bootstrap: jest.fn() };
    const auth = { issueSession: jest.fn() };
    const service = await buildCheckpointService(
      em,
      users,
      undefined,
      auth,
      identity,
    );

    await expect(
      service.update(USER_ID, {
        checkpoint: 'consent',
        tos_accepted: true,
        finance_disclaimer_shown: true,
      }),
    ).rejects.toMatchObject({ code: 'VAL-001', status: 400 });

    expect(identity.bootstrap).not.toHaveBeenCalled();
    expect(em.transactional).not.toHaveBeenCalled();
    expect(auth.issueSession).not.toHaveBeenCalled();
  });

  it('replaces the single selected interest and reading voice atomically at preferences', async () => {
    const user = {
      id: USER_ID,
      onboardingCompleted: false,
      preferredInterpretationStyle: 'beginner_friendly',
    };
    const onboarding = {
      userId: USER_ID,
      profileSubmittedAt: new Date('2026-09-11T00:00:00.000Z'),
      birthTimeKnown: false,
      selectedInterest: 'career',
    };
    const { em, txEm, created } = buildEm(user, {
      onboarding,
      interests: [{ userId: USER_ID, interestKey: 'career' }],
    });
    const users = {
      getCanonicalSnapshot: jest.fn(() =>
        Promise.resolve({
          interests: ['love'],
          reading_voice: 'warm_friend',
          next_required_checkpoint: 'readingLength',
        }),
      ),
    };
    const service = await buildCheckpointService(em, users);

    await service.update(USER_ID, {
      checkpoint: 'preferences',
      selected_interest: 'love',
      reading_voice: 'warm_friend',
    });

    expect(txEm.nativeDelete).toHaveBeenCalledWith(Interest, {
      userId: USER_ID,
    });
    expect(
      created.find((entry) => entry.entity === Interest)?.data,
    ).toMatchObject({
      userId: USER_ID,
      interestKey: 'love',
    });
    expect(onboarding).toMatchObject({
      selectedInterest: 'love',
      lastSubmittedCheckpoint: 'preferences',
    });
    expect(user.preferredInterpretationStyle).toBe('warm_friend');
  });

  it('rolls back an incomplete preferences replacement when its transaction fails', async () => {
    const user = {
      id: USER_ID,
      onboardingCompleted: false,
      preferredInterpretationStyle: 'beginner_friendly',
    };
    const onboarding = {
      userId: USER_ID,
      profileSubmittedAt: new Date('2026-09-11T00:00:00.000Z'),
      birthTimeKnown: false,
      selectedInterest: 'career',
    };
    const initialInterest = { userId: USER_ID, interestKey: 'career' };
    const { em, txEm, created } = buildEm(user, {
      onboarding,
      interests: [initialInterest],
    });
    txEm.flush.mockRejectedValueOnce(new Error('database write failed'));
    const users = {
      getCanonicalSnapshot: jest.fn(() =>
        Promise.resolve({ next_required_checkpoint: 'preferences' }),
      ),
    };
    const service = await buildCheckpointService(em, users);

    await expect(
      service.update(USER_ID, {
        checkpoint: 'preferences',
        selected_interest: 'love',
        reading_voice: 'warm_friend',
      }),
    ).rejects.toThrow('database write failed');

    expect(onboarding).toMatchObject({ selectedInterest: 'career' });
    expect(user.preferredInterpretationStyle).toBe('beginner_friendly');
    expect(await em.find(Interest, { userId: USER_ID })).toEqual([
      initialInterest,
    ]);
    expect(created).toHaveLength(0);
  });

  it('records an explicit reading-length submission even when Free remains capped to brief', async () => {
    const user = {
      id: USER_ID,
      onboardingCompleted: false,
      preferredInterpretationLength: 'brief',
    };
    const onboarding = {
      userId: USER_ID,
      profileSubmittedAt: new Date('2026-09-11T00:00:00.000Z'),
      birthTimeKnown: false,
      selectedInterest: 'career',
    };
    const { em } = buildEm(user, { onboarding });
    const users = {
      getCanonicalSnapshot: jest.fn(() =>
        Promise.resolve({
          reading_length: 'brief',
          next_required_checkpoint: 'consent',
        }),
      ),
    };
    const entitlement = { isPremium: jest.fn(() => Promise.resolve(false)) };
    const service = await buildCheckpointService(em, users, entitlement);

    await service.update(USER_ID, {
      checkpoint: 'readingLength',
      reading_length: 'deep',
    });

    expect(user.preferredInterpretationLength).toBe('brief');
    expect(onboarding.readingLengthSubmittedAt).toBeInstanceOf(Date);
    expect(onboarding.lastSubmittedCheckpoint).toBe('readingLength');
  });

  it('finalizes a reopened legacy user as life_map without duplicating consents and drops stale readings', async () => {
    const user = {
      id: USER_ID,
      language: 'en',
      onboardingCompleted: false,
      accessMode: 'journal',
      name: 'Alice',
      gender: 'female',
      preferredInterpretationStyle: 'warm_friend',
      preferredInterpretationLength: 'brief',
    };
    const onboarding = {
      userId: USER_ID,
      profileSubmittedAt: new Date('2026-09-11T00:00:00.000Z'),
      birthTimeKnown: true,
      selectedInterest: 'career',
      readingLengthSubmittedAt: new Date('2026-09-11T00:01:00.000Z'),
    };
    const birthData = {
      ownerUserId: USER_ID,
      birthDate: '1990-01-01',
      birthCity: 'Hanoi',
      timezone: 'Asia/Ho_Chi_Minh',
      latitude: 21.0285,
      longitude: 105.8542,
      birthTime: '10:30:00',
      timeVerified: false,
      customerId: 'midnight-customer',
      chartId: 'midnight-chart',
    };
    const { em, txEm, created } = buildEm(user, {
      onboarding,
      birthData,
      interests: [{ userId: USER_ID, interestKey: 'career' }],
      consents: [
        { userId: USER_ID, consentType: 'tos', granted: true },
        { userId: USER_ID, consentType: 'finance_disclaimer', granted: true },
      ],
    });
    const users = {
      getCanonicalSnapshot: jest
        .fn()
        .mockResolvedValueOnce(
          consentSnapshot({
            birth_time_knowledge: 'known',
            birth_hour: 10,
            birth_minute: 30,
            birth_latitude: 21.0285,
            birth_longitude: 105.8542,
          }),
        )
        .mockResolvedValueOnce(
          consentSnapshot({
            birth_time_knowledge: 'known',
            birth_hour: 10,
            birth_minute: 30,
            birth_latitude: 21.0285,
            birth_longitude: 105.8542,
            next_required_checkpoint: null,
          }),
        ),
    };
    const session = {
      access_token: 'new-access-token',
      user: { user_id: USER_ID, has_completed_onboarding: true },
    };
    const auth = { issueSession: jest.fn(() => Promise.resolve(session)) };
    const identity = {
      bootstrap: jest.fn().mockResolvedValue({
        customerId: 'verified-customer',
        chartId: 'verified-chart',
        chartResult: { mode: 'western', signatures: [] },
      }),
    };
    const service = await buildCheckpointService(
      em,
      users,
      undefined,
      auth,
      identity,
    );

    const result = await service.update(USER_ID, {
      checkpoint: 'consent',
      tos_accepted: true,
      finance_disclaimer_shown: true,
    });

    expect(identity.bootstrap).toHaveBeenCalledWith(
      USER_ID,
      expect.objectContaining({ birthTime: '10:30:00' }),
    );
    expect(user).toMatchObject({
      onboardingCompleted: true,
      accessMode: 'life_map',
    });
    expect(onboarding).toMatchObject({
      entryMode: 'life_map',
      tosAccepted: true,
      financeDisclaimerShown: true,
      lastSubmittedCheckpoint: 'consent',
    });
    expect(birthData).toMatchObject({
      customerId: 'verified-customer',
      chartId: 'verified-chart',
      timeVerified: true,
    });
    expect(created.filter((entry) => entry.entity === Consent)).toHaveLength(0);
    expect(lifeMapMock.invalidateInterpretations).toHaveBeenCalledWith(
      USER_ID,
      txEm,
    );
    expect(lifeMapMock.generateAhaMoment).toHaveBeenCalledWith(USER_ID);
    expect(result).toEqual({ ...session, signatures: [] });

    await expect(
      service.update(USER_ID, {
        checkpoint: 'consent',
        tos_accepted: true,
        finance_disclaimer_shown: true,
      }),
    ).rejects.toMatchObject({ code: 'AUTH-003', status: 403 });
    expect(auth.issueSession).toHaveBeenCalledTimes(1);
  });

  it('inserts only the consent row a reopened user is still missing', async () => {
    const user = {
      id: USER_ID,
      onboardingCompleted: false,
      name: 'Alice',
      gender: 'female',
      preferredInterpretationStyle: 'warm_friend',
      preferredInterpretationLength: 'brief',
    };
    const onboarding = {
      userId: USER_ID,
      profileSubmittedAt: new Date('2026-09-11T00:00:00.000Z'),
      birthTimeKnown: true,
      selectedInterest: 'career',
      readingLengthSubmittedAt: new Date('2026-09-11T00:01:00.000Z'),
    };
    const birthData = {
      ownerUserId: USER_ID,
      birthDate: '1990-01-01',
      birthCity: 'Hanoi',
      timezone: 'Asia/Ho_Chi_Minh',
      latitude: 21.0285,
      longitude: 105.8542,
      birthTime: '10:30:00',
    };
    const { em, created } = buildEm(user, {
      onboarding,
      birthData,
      interests: [{ userId: USER_ID, interestKey: 'career' }],
      consents: [
        { userId: USER_ID, consentType: 'tos', granted: true },
        { userId: USER_ID, consentType: 'finance_disclaimer', granted: false },
      ],
    });
    const users = {
      getCanonicalSnapshot: jest.fn(() =>
        Promise.resolve(
          consentSnapshot({
            birth_time_knowledge: 'known',
            birth_hour: 10,
            birth_minute: 30,
            birth_latitude: 21.0285,
            birth_longitude: 105.8542,
          }),
        ),
      ),
    };
    const auth = { issueSession: jest.fn(() => Promise.resolve({})) };
    const service = await buildCheckpointService(em, users, undefined, auth);

    await service.update(USER_ID, {
      checkpoint: 'consent',
      tos_accepted: true,
      finance_disclaimer_shown: true,
    });

    const consents = created.filter((entry) => entry.entity === Consent);
    expect(consents).toHaveLength(1);
    expect(consents[0].data).toMatchObject({
      consentType: 'finance_disclaimer',
      granted: true,
    });
    // First-ever chart for this user: nothing stale to drop.
    expect(lifeMapMock.invalidateInterpretations).not.toHaveBeenCalled();
  });

  it('rejects consent for an unknown birth time before any partner call or write', async () => {
    const user = {
      id: USER_ID,
      onboardingCompleted: false,
      name: 'Alice',
      gender: 'female',
      preferredInterpretationStyle: 'warm_friend',
      preferredInterpretationLength: 'brief',
    };
    const onboarding = {
      userId: USER_ID,
      profileSubmittedAt: new Date('2026-09-11T00:00:00.000Z'),
      birthTimeKnown: false,
      selectedInterest: 'career',
      readingLengthSubmittedAt: new Date('2026-09-11T00:01:00.000Z'),
    };
    const birthData = {
      ownerUserId: USER_ID,
      birthDate: '1990-01-01',
      birthCity: 'Hanoi',
      timezone: 'Asia/Ho_Chi_Minh',
      latitude: 21.0285,
      longitude: 105.8542,
      timeVerified: false,
    };
    const { em, created } = buildEm(user, {
      onboarding,
      birthData,
      interests: [{ userId: USER_ID, interestKey: 'career' }],
    });
    const users = {
      getCanonicalSnapshot: jest.fn(() =>
        Promise.resolve(
          consentSnapshot({
            birth_latitude: 21.0285,
            birth_longitude: 105.8542,
          }),
        ),
      ),
    };
    const identity = { bootstrap: jest.fn() };
    const auth = { issueSession: jest.fn() };
    const service = await buildCheckpointService(
      em,
      users,
      undefined,
      auth,
      identity,
    );

    await expect(
      service.update(USER_ID, {
        checkpoint: 'consent',
        tos_accepted: true,
        finance_disclaimer_shown: true,
      }),
    ).rejects.toMatchObject({ code: 'VAL-001', status: 400 });

    expect(identity.bootstrap).not.toHaveBeenCalled();
    expect(user.onboardingCompleted).toBe(false);
    expect(user).not.toHaveProperty('accessMode');
    expect(created.filter((entry) => entry.entity === Consent)).toHaveLength(0);
    expect(auth.issueSession).not.toHaveBeenCalled();
  });

  it('hydrates missing persisted steps from a full consent resume payload', async () => {
    const user = { id: USER_ID, onboardingCompleted: false };
    const { em } = buildEm(user);
    const users = {
      getCanonicalSnapshot: jest.fn(() =>
        Promise.resolve(
          consentSnapshot({
            birth_time_knowledge: 'known',
            birth_hour: 10,
            birth_minute: 30,
            birth_latitude: 21.0285,
            birth_longitude: 105.8542,
          }),
        ),
      ),
    };
    const session = { user: { user_id: USER_ID } };
    const auth = { issueSession: jest.fn(() => Promise.resolve(session)) };
    const service = await buildCheckpointService(em, users, undefined, auth);

    await expect(
      service.update(USER_ID, {
        checkpoint: 'consent',
        name: 'Alice',
        gender: 'female',
        birth_date: '1990-01-01',
        birth_city: 'Hanoi',
        timezone: 'Asia/Ho_Chi_Minh',
        birth_latitude: 21.0285,
        birth_longitude: 105.8542,
        birth_time_knowledge: 'known',
        birth_time: '10:30:00',
        selected_interest: 'career',
        reading_voice: 'warm_friend',
        reading_length: 'brief',
        tos_accepted: true,
        finance_disclaimer_shown: true,
      }),
    ).resolves.toEqual({ ...session, signatures: [] });

    expect(user).toMatchObject({
      name: 'Alice',
      gender: 'female',
      preferredInterpretationStyle: 'warm_friend',
      preferredInterpretationLength: 'brief',
      onboardingCompleted: true,
      accessMode: 'life_map',
    });
    expect(user).not.toHaveProperty('sexualOrientation');
  });

  it('rejects a consent resume payload that declares an unknown birth time', async () => {
    const user = { id: USER_ID, onboardingCompleted: false };
    const { em, created } = buildEm(user);
    const users = {
      getCanonicalSnapshot: jest.fn(() => Promise.resolve(consentSnapshot())),
    };
    const auth = { issueSession: jest.fn() };
    const service = await buildCheckpointService(em, users, undefined, auth);

    await expect(
      service.update(USER_ID, {
        checkpoint: 'consent',
        name: 'Alice',
        gender: 'female',
        birth_date: '1990-01-01',
        birth_city: 'Hanoi',
        timezone: 'Asia/Ho_Chi_Minh',
        birth_time_knowledge: 'unknown',
        selected_interest: 'career',
        reading_voice: 'warm_friend',
        reading_length: 'brief',
        tos_accepted: true,
        finance_disclaimer_shown: true,
      }),
    ).rejects.toMatchObject({ code: 'VAL-001', status: 400 });

    expect(user.onboardingCompleted).toBe(false);
    expect(created.filter((entry) => entry.entity === Consent)).toHaveLength(0);
    expect(auth.issueSession).not.toHaveBeenCalled();
  });

  it('allows only one concurrent known-time consent completion to commit', async () => {
    const user = {
      id: USER_ID,
      onboardingCompleted: false,
      name: 'Alice',
      gender: 'female',
      preferredInterpretationStyle: 'warm_friend',
      preferredInterpretationLength: 'brief',
    };
    const onboarding = {
      userId: USER_ID,
      profileSubmittedAt: new Date('2026-09-11T00:00:00.000Z'),
      birthTimeKnown: true,
      selectedInterest: 'career',
      readingLengthSubmittedAt: new Date('2026-09-11T00:01:00.000Z'),
    };
    const birthData = {
      ownerUserId: USER_ID,
      birthDate: '1990-01-01',
      birthCity: 'Hanoi',
      timezone: 'Asia/Ho_Chi_Minh',
      latitude: 21.0285,
      longitude: 105.8542,
      birthTime: '10:30:00',
      timeVerified: false,
    };
    const { em, created } = buildEm(user, {
      onboarding,
      birthData,
      interests: [{ userId: USER_ID, interestKey: 'career' }],
      serializeTransactions: true,
    });
    const users = {
      getCanonicalSnapshot: jest.fn(() =>
        Promise.resolve(
          consentSnapshot({
            birth_time_knowledge: 'known',
            birth_hour: 10,
            birth_minute: 30,
            birth_latitude: 21.0285,
            birth_longitude: 105.8542,
          }),
        ),
      ),
    };
    const session = {
      access_token: 'new-access-token',
      refresh_token: 'new-refresh-token',
      token_type: 'Bearer',
      expires_in: 3600,
      user: { user_id: USER_ID, has_completed_onboarding: true },
      entitlement: { plan: 'free' },
    };
    const auth = { issueSession: jest.fn(() => Promise.resolve(session)) };
    const identity = {
      bootstrap: jest.fn(() =>
        Promise.resolve({
          customerId: 'customer-1',
          chartId: 'chart-1',
          chartResult: { planets: ['Sun'] },
        }),
      ),
    };
    const service = await buildCheckpointService(
      em,
      users,
      undefined,
      auth,
      identity,
    );

    const results = await Promise.allSettled([
      service.update(USER_ID, {
        checkpoint: 'consent',
        tos_accepted: true,
        finance_disclaimer_shown: true,
      }),
      service.update(USER_ID, {
        checkpoint: 'consent',
        tos_accepted: true,
        finance_disclaimer_shown: true,
      }),
    ]);

    expect(
      results.filter((result) => result.status === 'fulfilled'),
    ).toHaveLength(1);
    expect(
      results.find((result) => result.status === 'rejected'),
    ).toMatchObject({
      status: 'rejected',
      reason: { code: 'AUTH-003', status: 403 },
    });
    expect(identity.bootstrap).toHaveBeenCalledTimes(2);
    expect(auth.issueSession).toHaveBeenCalledTimes(1);
    expect(created.filter((entry) => entry.entity === Consent)).toHaveLength(2);
    expect(user.onboardingCompleted).toBe(true);
  });

  it('rejects a birth-time correction that waits behind completed consent', async () => {
    const user = {
      id: USER_ID,
      onboardingCompleted: false,
      name: 'Alice',
      gender: 'female',
      preferredInterpretationStyle: 'warm_friend',
      preferredInterpretationLength: 'brief',
    };
    const onboarding = {
      userId: USER_ID,
      profileSubmittedAt: new Date('2026-09-11T00:00:00.000Z'),
      birthTimeKnown: true,
      selectedInterest: 'career',
      readingLengthSubmittedAt: new Date('2026-09-11T00:01:00.000Z'),
    };
    const chartResult = { planets: ['Sun'] };
    const birthData = {
      ownerUserId: USER_ID,
      birthDate: '1990-01-01',
      birthCity: 'Hanoi',
      timezone: 'Asia/Ho_Chi_Minh',
      latitude: 21.0285,
      longitude: 105.8542,
      birthTime: '10:30:00',
      timeVerified: false,
    };
    const { em, txEm } = buildEm(user, {
      onboarding,
      birthData,
      interests: [{ userId: USER_ID, interestKey: 'career' }],
      rollbackOnError: false,
    });
    const users = {
      getCanonicalSnapshot: jest.fn(() =>
        Promise.resolve(
          consentSnapshot({
            birth_time_knowledge: 'known',
            birth_hour: 10,
            birth_minute: 30,
            birth_latitude: 21.0285,
            birth_longitude: 105.8542,
          }),
        ),
      ),
    };
    const auth = { issueSession: jest.fn(() => Promise.resolve({})) };
    const identity = {
      bootstrap: jest.fn(() =>
        Promise.resolve({
          customerId: 'customer-1',
          chartId: 'chart-1',
          chartResult,
        }),
      ),
    };
    const service = await buildCheckpointService(
      em,
      users,
      undefined,
      auth,
      identity,
    );
    const consentLockEntered = deferred();
    const correctionLockEntered = deferred();
    const consentCanCommit = deferred();
    const correctionCanProceed = deferred();
    const correctionFlushEntered = deferred();
    const correctionCanCommit = deferred();
    const correctionUser = { ...user };
    const correctionOnboarding = { ...onboarding };
    const correctionBirthData = { ...birthData };
    let phase: 'consent' | 'correction' = 'consent';
    let executeCalls = 0;

    txEm.getConnection = jest.fn(() => ({
      execute: jest.fn(() => {
        executeCalls += 1;
        if (executeCalls === 1) {
          consentLockEntered.resolve();
          return consentCanCommit.promise;
        }
        correctionLockEntered.resolve();
        return correctionCanProceed.promise;
      }),
    }));
    txEm.findOne.mockImplementation((entity: unknown) => {
      if (phase === 'correction') {
        if (entity === User) return Promise.resolve(correctionUser);
        if (entity === UserOnboarding) {
          return Promise.resolve(correctionOnboarding);
        }
        if (entity === BirthData) return Promise.resolve(correctionBirthData);
      }
      if (entity === User) return Promise.resolve(user);
      if (entity === UserOnboarding) return Promise.resolve(onboarding);
      if (entity === BirthData) return Promise.resolve(birthData);
      return Promise.resolve(null);
    });
    txEm.flush.mockImplementation(() => {
      if (phase === 'correction') {
        correctionFlushEntered.resolve();
        return correctionCanCommit.promise.then(() => {
          birthData.birthTime = correctionBirthData.birthTime;
          onboarding.lastSubmittedCheckpoint =
            correctionOnboarding.lastSubmittedCheckpoint;
        });
      }
      correctionCanProceed.resolve();
      return Promise.resolve();
    });

    const consent = service.update(USER_ID, {
      checkpoint: 'consent',
      tos_accepted: true,
      finance_disclaimer_shown: true,
    });
    await consentLockEntered.promise;

    phase = 'correction';
    const correction = service.update(USER_ID, {
      checkpoint: 'birthTime',
      birth_time: '11:30:00',
    });
    await Promise.race([
      correctionFlushEntered.promise,
      correctionLockEntered.promise,
    ]);

    phase = 'consent';
    consentCanCommit.resolve();
    await consent;
    correctionCanCommit.resolve();

    await expect(correction).rejects.toMatchObject({
      code: 'AUTH-003',
      status: 403,
    });
    expect(birthData).toMatchObject({
      birthTime: '10:30:00',
      customerId: 'customer-1',
      chartId: 'chart-1',
      chartResult,
      timeVerified: true,
      chartResultExpiresAt: expect.any(Date),
    });
    expect(birthData.chartResultExpiresAt.getTime() - Date.now()).toBeCloseTo(
      7 * 86_400_000,
      -3,
    );
    expect(onboarding.lastSubmittedCheckpoint).toBe('consent');
    expect(auth.issueSession).toHaveBeenCalledTimes(1);
  });

  it('does not issue a session when the final consent transaction rolls back', async () => {
    const user = {
      id: USER_ID,
      onboardingCompleted: false,
      name: 'Alice',
      gender: 'female',
      preferredInterpretationStyle: 'warm_friend',
      preferredInterpretationLength: 'brief',
    };
    const onboarding = {
      userId: USER_ID,
      profileSubmittedAt: new Date('2026-09-11T00:00:00.000Z'),
      birthTimeKnown: true,
      selectedInterest: 'career',
      readingLengthSubmittedAt: new Date('2026-09-11T00:01:00.000Z'),
    };
    const birthData = {
      ownerUserId: USER_ID,
      birthDate: '1990-01-01',
      birthCity: 'Hanoi',
      timezone: 'Asia/Ho_Chi_Minh',
      latitude: 21.0285,
      longitude: 105.8542,
      birthTime: '10:30:00',
      timeVerified: false,
    };
    const { em, txEm, created } = buildEm(user, {
      onboarding,
      birthData,
      interests: [{ userId: USER_ID, interestKey: 'career' }],
    });
    txEm.flush.mockRejectedValueOnce(new Error('consent write failed'));
    const users = {
      getCanonicalSnapshot: jest.fn(() =>
        Promise.resolve(
          consentSnapshot({
            birth_time_knowledge: 'known',
            birth_hour: 10,
            birth_minute: 30,
            birth_latitude: 21.0285,
            birth_longitude: 105.8542,
          }),
        ),
      ),
    };
    const auth = { issueSession: jest.fn() };
    const service = await buildCheckpointService(em, users, undefined, auth);

    await expect(
      service.update(USER_ID, {
        checkpoint: 'consent',
        tos_accepted: true,
        finance_disclaimer_shown: true,
      }),
    ).rejects.toThrow('consent write failed');

    expect(user.onboardingCompleted).toBe(false);
    expect(created.filter((entry) => entry.entity === Consent)).toHaveLength(0);
    expect(auth.issueSession).not.toHaveBeenCalled();
  });

  it('completes a known-time life-map onboarding with verified time and saved coordinates', async () => {
    const user = {
      id: USER_ID,
      language: 'vi',
      onboardingCompleted: false,
      name: 'Alice',
      gender: 'female',
      preferredInterpretationStyle: 'warm_friend',
      preferredInterpretationLength: 'brief',
    };
    const onboarding = {
      userId: USER_ID,
      profileSubmittedAt: new Date('2026-09-11T00:00:00.000Z'),
      birthTimeKnown: true,
      selectedInterest: 'career',
      readingLengthSubmittedAt: new Date('2026-09-11T00:01:00.000Z'),
    };
    const birthData = {
      ownerUserId: USER_ID,
      birthDate: '1990-01-01',
      birthCity: 'Hanoi',
      timezone: 'Asia/Ho_Chi_Minh',
      latitude: 21.0285,
      longitude: 105.8542,
      birthTime: '10:30:00',
      timeVerified: false,
    };
    const { em, created } = buildEm(user, {
      onboarding,
      birthData,
      interests: [{ userId: USER_ID, interestKey: 'career' }],
    });
    const users = {
      getCanonicalSnapshot: jest.fn(() =>
        Promise.resolve(
          consentSnapshot({
            birth_time_knowledge: 'known',
            birth_hour: 10,
            birth_minute: 30,
            birth_latitude: 21.0285,
            birth_longitude: 105.8542,
          }),
        ),
      ),
    };
    const session = {
      access_token: 'new-access-token',
      refresh_token: 'new-refresh-token',
      token_type: 'Bearer',
      expires_in: 3600,
      user: { user_id: USER_ID, has_completed_onboarding: true },
      entitlement: { plan: 'free' },
    };
    const auth = { issueSession: jest.fn(() => Promise.resolve(session)) };
    const period = {
      planet: 'Sun',
      meaning: { en: '**Focus**', vi: '**Trọng tâm**' },
    };
    const chartResult = {
      mode: 'vedic',
      dasha: {
        vimshottariDasha: {
          currentDasha: period,
          mahadashas: [{ ...period, antardasas: [period] }],
        },
      },
      planets: ['Sun', 'Moon'],
      signatures: [
        {
          id: 'house-cluster:10',
          kind: 'house_cluster',
          evidence: {
            house: 10,
            sign: 'Capricorn',
            planets: ['Sun', 'Mars', 'Saturn'],
            rulers: [],
          },
          content: {
            en: {
              insight: 'You may become a workaholic.',
              question: 'Why might I become a workaholic?',
            },
            vi: {
              insight: 'Bạn có thể là người cuồng công việc.',
              question: 'Vì sao tôi có thể cuồng công việc?',
            },
          },
        },
      ],
    };
    const identity = {
      bootstrap: jest.fn(() =>
        Promise.resolve({
          customerId: 'customer-1',
          chartId: 'chart-1',
          chartResult,
        }),
      ),
    };
    const service = await buildCheckpointService(
      em,
      users,
      undefined,
      auth,
      identity,
    );

    const result = await service.update(USER_ID, {
      checkpoint: 'consent',
      tos_accepted: true,
      finance_disclaimer_shown: true,
    });

    expect(result).toEqual({
      ...session,
      signatures: [
        {
          id: 'house-cluster:10',
          kind: 'house_cluster',
          evidence: chartResult.signatures[0].evidence,
          ...chartResult.signatures[0].content.vi,
        },
      ],
    });
    expect(identity.bootstrap).toHaveBeenCalledWith(
      USER_ID,
      expect.objectContaining({
        birthDate: '1990-01-01',
        birthTime: '10:30:00',
        latitude: 21.0285,
        longitude: 105.8542,
      }),
    );
    expect(user.accessMode).toBe('life_map');
    expect(
      created
        .filter((entry) => entry.entity === Consent)
        .map((entry) => entry.data.consentType)
        .sort(),
    ).toEqual(['finance_disclaimer', 'tos']);
    expect(birthData).toMatchObject({
      customerId: 'customer-1',
      chartId: 'chart-1',
      chartResult: expect.objectContaining({
        planets: chartResult.planets,
        signatures: chartResult.signatures,
      }),
      chartResultLanguage: 'vi',
      timeVerified: true,
    });
    const nav = birthData.chartResult.dasha.vimshottariDasha;
    for (const item of [
      nav.currentDasha,
      nav.mahadashas[0],
      nav.mahadashas[0].antardasas[0],
    ])
      expect(item.meaning).toEqual({ vi: period.meaning.vi });
    expect(
      chartResult.dasha.vimshottariDasha.currentDasha.meaning,
    ).toHaveProperty('en');
  });

  it('rejects known-time consent when the source changes while bootstrap is running', async () => {
    const user = {
      id: USER_ID,
      onboardingCompleted: false,
      name: 'Alice',
      gender: 'female',
      preferredInterpretationStyle: 'warm_friend',
      preferredInterpretationLength: 'brief',
    };
    const onboarding = {
      userId: USER_ID,
      profileSubmittedAt: new Date('2026-09-11T00:00:00.000Z'),
      birthTimeKnown: true,
      selectedInterest: 'career',
      readingLengthSubmittedAt: new Date('2026-09-11T00:01:00.000Z'),
    };
    const birthData = {
      ownerUserId: USER_ID,
      birthDate: '1990-01-01',
      birthCity: 'Hanoi',
      timezone: 'Asia/Ho_Chi_Minh',
      latitude: 21.0285,
      longitude: 105.8542,
      birthTime: '10:30:00',
      timeVerified: false,
    };
    const { em, created } = buildEm(user, {
      onboarding,
      birthData,
      interests: [{ userId: USER_ID, interestKey: 'career' }],
    });
    const users = {
      getCanonicalSnapshot: jest.fn(() =>
        Promise.resolve(
          consentSnapshot({
            birth_time_knowledge: 'known',
            birth_hour: 10,
            birth_minute: 30,
            birth_latitude: 21.0285,
            birth_longitude: 105.8542,
          }),
        ),
      ),
    };
    const identity = {
      bootstrap: jest.fn(() => {
        onboarding.birthTimeKnown = false;
        birthData.birthTime = undefined;
        return Promise.resolve({
          customerId: 'customer-1',
          chartId: 'chart-1',
          chartResult: { planets: ['Sun'] },
        });
      }),
    };
    const auth = { issueSession: jest.fn() };
    const service = await buildCheckpointService(
      em,
      users,
      undefined,
      auth,
      identity,
    );

    await expect(
      service.update(USER_ID, {
        checkpoint: 'consent',
        tos_accepted: true,
        finance_disclaimer_shown: true,
      }),
    ).rejects.toMatchObject({ code: 'VAL-001', status: 400 });

    expect(identity.bootstrap).toHaveBeenCalledTimes(1);
    expect(user.onboardingCompleted).toBe(false);
    expect(onboarding.birthTimeKnown).toBe(false);
    expect(birthData.birthTime).toBeUndefined();
    expect(birthData).not.toHaveProperty('customerId');
    expect(birthData).not.toHaveProperty('chartId');
    expect(birthData).not.toHaveProperty('chartResult');
    expect(birthData.timeVerified).toBe(false);
    expect(created.filter((entry) => entry.entity === Consent)).toHaveLength(0);
    expect(auth.issueSession).not.toHaveBeenCalled();
  });

  it('rejects midnight consent when birth-time knowledge changes during bootstrap', async () => {
    const user = {
      id: USER_ID,
      onboardingCompleted: false,
      name: 'Alice',
      gender: 'female',
      preferredInterpretationStyle: 'warm_friend',
      preferredInterpretationLength: 'brief',
    };
    const onboarding = {
      userId: USER_ID,
      profileSubmittedAt: new Date('2026-09-11T00:00:00.000Z'),
      birthTimeKnown: true,
      selectedInterest: 'career',
      readingLengthSubmittedAt: new Date('2026-09-11T00:01:00.000Z'),
    };
    const birthData = {
      ownerUserId: USER_ID,
      birthDate: '1990-01-01',
      birthCity: 'Hanoi',
      timezone: 'Asia/Ho_Chi_Minh',
      latitude: 21.0285,
      longitude: 105.8542,
      birthTime: '00:00:00',
      timeVerified: false,
    };
    const { em, created } = buildEm(user, {
      onboarding,
      birthData,
      interests: [{ userId: USER_ID, interestKey: 'career' }],
    });
    const users = {
      getCanonicalSnapshot: jest.fn(() =>
        Promise.resolve(
          consentSnapshot({
            birth_time_knowledge: 'known',
            birth_hour: 0,
            birth_minute: 0,
            birth_latitude: 21.0285,
            birth_longitude: 105.8542,
          }),
        ),
      ),
    };
    const identity = {
      bootstrap: jest.fn(() => {
        onboarding.birthTimeKnown = false;
        birthData.birthTime = undefined;
        return Promise.resolve({
          customerId: 'customer-1',
          chartId: 'chart-1',
          chartResult: { planets: ['Sun'] },
        });
      }),
    };
    const auth = { issueSession: jest.fn() };
    const service = await buildCheckpointService(
      em,
      users,
      undefined,
      auth,
      identity,
    );

    await expect(
      service.update(USER_ID, {
        checkpoint: 'consent',
        tos_accepted: true,
        finance_disclaimer_shown: true,
      }),
    ).rejects.toMatchObject({ code: 'VAL-001', status: 400 });

    expect(identity.bootstrap).toHaveBeenCalledTimes(1);
    expect(user.onboardingCompleted).toBe(false);
    expect(onboarding.birthTimeKnown).toBe(false);
    expect(birthData.birthTime).toBeUndefined();
    expect(birthData).not.toHaveProperty('customerId');
    expect(birthData).not.toHaveProperty('chartId');
    expect(birthData).not.toHaveProperty('chartResult');
    expect(birthData.timeVerified).toBe(false);
    expect(created.filter((entry) => entry.entity === Consent)).toHaveLength(0);
    expect(auth.issueSession).not.toHaveBeenCalled();
  });

  it('rejects known-time consent before bootstrap when its persisted coordinates are missing', async () => {
    const user = {
      id: USER_ID,
      onboardingCompleted: false,
      name: 'Alice',
      preferredInterpretationStyle: 'warm_friend',
      preferredInterpretationLength: 'brief',
    };
    const onboarding = {
      userId: USER_ID,
      profileSubmittedAt: new Date(),
      birthTimeKnown: true,
      selectedInterest: 'career',
      readingLengthSubmittedAt: new Date(),
    };
    const birthData = {
      ownerUserId: USER_ID,
      birthDate: '1990-01-01',
      birthCity: 'Hanoi',
      timezone: 'Asia/Ho_Chi_Minh',
      birthTime: '10:30:00',
    };
    const { em } = buildEm(user, {
      onboarding,
      birthData,
      interests: [{ userId: USER_ID, interestKey: 'career' }],
    });
    const users = {
      getCanonicalSnapshot: jest.fn(() =>
        Promise.resolve(
          consentSnapshot({
            birth_time_knowledge: 'known',
            birth_hour: 10,
            birth_minute: 30,
          }),
        ),
      ),
    };
    const identity = { bootstrap: jest.fn() };
    const auth = { issueSession: jest.fn() };
    const service = await buildCheckpointService(
      em,
      users,
      undefined,
      auth,
      identity,
    );

    await expect(
      service.update(USER_ID, {
        checkpoint: 'consent',
        tos_accepted: true,
        finance_disclaimer_shown: true,
      }),
    ).rejects.toMatchObject({ code: 'VAL-001', status: 400 });

    expect(identity.bootstrap).not.toHaveBeenCalled();
    expect(auth.issueSession).not.toHaveBeenCalled();
  });

  it('rejects consent when either mandatory checkbox is not true', async () => {
    const user = {
      id: USER_ID,
      onboardingCompleted: false,
      name: 'Alice',
      preferredInterpretationStyle: 'warm_friend',
      preferredInterpretationLength: 'brief',
    };
    const onboarding = {
      userId: USER_ID,
      profileSubmittedAt: new Date(),
      birthTimeKnown: true,
      selectedInterest: 'career',
      readingLengthSubmittedAt: new Date(),
    };
    const birthData = {
      ownerUserId: USER_ID,
      birthDate: '1990-01-01',
      birthCity: 'Hanoi',
      timezone: 'Asia/Ho_Chi_Minh',
      latitude: 21.0285,
      longitude: 105.8542,
      birthTime: '10:30:00',
    };
    const { em } = buildEm(user, {
      onboarding,
      birthData,
      interests: [{ userId: USER_ID, interestKey: 'career' }],
    });
    const users = {
      getCanonicalSnapshot: jest.fn(() =>
        Promise.resolve(
          consentSnapshot({
            birth_time_knowledge: 'known',
            birth_hour: 10,
            birth_minute: 30,
            birth_latitude: 21.0285,
            birth_longitude: 105.8542,
          }),
        ),
      ),
    };
    const service = await buildCheckpointService(em, users);

    await expect(
      service.update(USER_ID, {
        checkpoint: 'consent',
        tos_accepted: true,
        finance_disclaimer_shown: false,
      }),
    ).rejects.toMatchObject({ code: 'VAL-001', status: 400 });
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
        {
          provide: UsersService,
          useValue: { getCanonicalSnapshot: jest.fn() },
        },
        { provide: AuthService, useValue: { issueSession: jest.fn() } },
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
