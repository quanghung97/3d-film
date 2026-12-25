// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { NotFoundException, UnauthorizedException } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';

import { UsersService } from '@/modules/users/services/users.service';
import { appConfigFactory } from '@/config/app.config';
import { User } from '@/modules/users/entities/user.entity';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { UserOnboarding } from '@/modules/onboarding/entities/user-onboarding.entity';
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
    findImpl?: (
      entity: unknown,
      where: unknown,
      findOptions?: unknown,
    ) => unknown[];
  } = {},
) {
  const em = {
    findOne: jest.fn((entity: unknown, where: unknown) =>
      Promise.resolve(options.findOneImpl?.(entity, where) ?? null),
    ),
    find: jest.fn((entity: unknown, where: unknown, findOptions?: unknown) =>
      Promise.resolve(options.findImpl?.(entity, where, findOptions) ?? []),
    ),
    flush: jest.fn(() => Promise.resolve()),
  };

  return { em };
}

function buildService(
  em: unknown,
  entitlement = { isPremium: jest.fn().mockResolvedValue(false) },
  config = appConfigFactory({ get: () => undefined }),
) {
  return Test.createTestingModule({
    providers: [
      UsersService,
      { provide: EntityManager, useValue: em },
      { provide: ENTITLEMENT_READER, useValue: entitlement },
      { provide: 'APP_CONFIG', useValue: config },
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

  it('advertises configured bootstrap values in the existing public response shape', async () => {
    const { em } = buildEm();
    const values = { DEFAULT_LANGUAGE: 'vi', MIN_APP_VERSION: '2.3.0' };
    const config = appConfigFactory({ get: (key) => values[key] });
    const service = await buildService(em, undefined, config);

    expect(service.getAppConfig()).toEqual({
      default_language: 'vi',
      min_app_version: '2.3.0',
      feature_flags: {},
    });
    expect(em.findOne).not.toHaveBeenCalled();
    expect(em.find).not.toHaveBeenCalled();
  });
});

describe('UsersService.getMe', () => {
  it('returns a complete mobile-compatible snapshot', async () => {
    const user = {
      id: USER_ID,
      language: 'vi',
      timezone: 'America/New_York',
      email: 'linh@example.com',
      name: 'Nguyen Van A',
      nameSource: 'onboarding',
      avatarUrl: null,
      conversationMode: 'western',
      accessMode: 'journal',
      gender: 'male',
      sexualOrientation: 'heterosexuality',
      onboardingCompleted: true,
      preferredInterpretationStyle: 'beginner_friendly',
      preferredInterpretationLength: 'brief',
      journalPinHash: 'hashed-pin',
    };
    const birthData = {
      ownerUserId: USER_ID,
      birthDate: '1990-01-01',
      birthTime: '08:30:00',
      birthCity: 'Hanoi',
      timezone: 'Asia/Ho_Chi_Minh',
      latitude: 21.0285,
      longitude: 105.8542,
    };
    const onboarding = {
      userId: USER_ID,
      birthTimeKnown: true,
      selectedInterest: 'career',
      profileSubmittedAt: new Date('2026-09-11T03:00:00.000Z'),
      lastSubmittedCheckpoint: 'readingLength',
    };
    const interests = [{ userId: USER_ID, interestKey: 'health' }];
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
        if (entity === UserOnboarding) return onboarding;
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
      user_id: USER_ID,
      is_new_user: false,
      has_completed_onboarding: true,
      language: 'vi',
      timezone: 'America/New_York',
      email: 'linh@example.com',
      name: 'Nguyen Van A',
      name_source: 'onboarding',
      avatar_url: null,
      mode: 'western',
      access_mode: 'journal',
      gender: 'male',
      birth_date: '1990-01-01',
      birth_city: 'Hanoi',
      birth_timezone: 'Asia/Ho_Chi_Minh',
      birth_latitude: 21.0285,
      birth_longitude: 105.8542,
      birth_time_knowledge: 'known',
      birth_hour: 8,
      birth_minute: 30,
      interests: ['career'],
      reading_voice: 'beginner_friendly',
      reading_length: 'brief',
      consent_accepted: true,
      profile_submitted_at: '2026-09-11T03:00:00.000Z',
      last_submitted_checkpoint: 'readingLength',
      next_required_checkpoint: null,
      is_pro: true,
      has_journal_pin: true,
      has_verified_chart: false,
    });

    expect(entitlement.isPremium).toHaveBeenCalledWith(USER_ID);
  });

  it('projects only canonical snapshot fields and excludes the journal PIN and chart payload', async () => {
    const user = {
      id: USER_ID,
      language: 'en',
      email: 'linh@example.com',
      name: 'Linh',
      nameSource: 'onboarding',
      avatarUrl: 'https://example.com/avatar.png',
      accessMode: 'journal',
      gender: 'female',
      sexualOrientation: 'heterosexuality',
      onboardingCompleted: false,
      preferredInterpretationStyle: 'beginner_friendly',
      preferredInterpretationLength: 'brief',
      journalAiOptin: true,
    };
    const birthData = {
      birthDate: '1990-01-01',
      birthTime: '08:30:00',
      birthCity: 'Hanoi',
      timezone: 'Asia/Ho_Chi_Minh',
      latitude: 21.0285,
      longitude: 105.8542,
    };
    const { em } = buildEm({
      findOneImpl: (entity) => {
        if (entity === User) return user;
        if (entity === BirthData) return birthData;
        return null;
      },
    });
    const service = await buildService(em);

    await service.getCanonicalSnapshot(USER_ID);

    const userOptions = em.findOne.mock.calls.find(
      ([entity]) => entity === User,
    )?.[2];
    const birthDataOptions = em.findOne.mock.calls.find(
      ([entity]) => entity === BirthData,
    )?.[2];

    expect(userOptions).toEqual({
      fields: [
        'id',
        'language',
        'timezone',
        'email',
        'name',
        'nameSource',
        'avatarUrl',
        'conversationMode',
        'accessMode',
        'gender',
        'onboardingCompleted',
        'preferredInterpretationStyle',
        'preferredInterpretationLength',
        // REQ-JOUR-003 consent flag, not a secret: the Profile toggle needs it
        // to render its own state after a reinstall. The hash is read only to
        // project the safe has_journal_pin boolean below.
        'journalAiOptin',
        'journalPinHash',
      ],
    });
    expect(birthDataOptions).toEqual({
      fields: [
        'birthDate',
        'birthTime',
        'birthCity',
        'timezone',
        'latitude',
        'longitude',
        'timeVerified',
        'customerId',
        'chartId',
      ],
    });
    expect(userOptions.fields).toContain('journalPinHash');
    expect(birthDataOptions.fields).not.toContain('chartResult');
  });

  it('carries journal_ai_optin onto the snapshot (REQ-JOUR-003)', async () => {
    // The Profile toggle reads its initial state from here; without it a user
    // who opted in would see the switch off after reinstalling.
    const user = {
      id: USER_ID,
      language: 'en',
      conversationMode: 'western',
      onboardingCompleted: true,
      journalAiOptin: true,
    };
    const { em } = buildEm({
      findOneImpl: (entity) => (entity === User ? user : null),
    });
    const service = await buildService(em);

    const snapshot = await service.getCanonicalSnapshot(USER_ID);

    expect(snapshot.journal_ai_optin).toBe(true);
    expect(snapshot.has_journal_pin).toBe(false);
  });

  it.each([
    ['a fully verified chart', {}, true],
    ['an unverified time', { timeVerified: false }, false],
    ['a missing chart id', { chartId: undefined }, false],
    ['a missing customer id', { customerId: undefined }, false],
    ['a missing birth time', { birthTime: undefined }, false],
    ['journal access', { accessMode: 'journal' }, false],
  ])('reports has_verified_chart for %s', async (_, override, expected) => {
    const { accessMode = 'life_map', ...birthOverride } = override;
    const user = {
      id: USER_ID,
      language: 'en',
      accessMode,
      onboardingCompleted: true,
    };
    const birthData = {
      ownerUserId: USER_ID,
      birthDate: '1990-01-01',
      birthCity: 'Hanoi',
      timezone: 'Asia/Ho_Chi_Minh',
      birthTime: '08:30:00',
      timeVerified: true,
      customerId: 'customer-1',
      chartId: 'chart-1',
      ...birthOverride,
    };
    const { em } = buildEm({
      findOneImpl: (entity) =>
        entity === User ? user : entity === BirthData ? birthData : null,
    });
    const service = await buildService(em);

    const snapshot = await service.getCanonicalSnapshot(USER_ID);

    expect(snapshot.has_verified_chart).toBe(expected);
  });

  it('reports no verified chart without birth data', async () => {
    const { em } = buildEm({
      findOneImpl: (entity) =>
        entity === User
          ? {
              id: USER_ID,
              language: 'en',
              accessMode: 'life_map',
              onboardingCompleted: true,
            }
          : null,
    });
    const service = await buildService(em);

    const snapshot = await service.getCanonicalSnapshot(USER_ID);

    expect(snapshot.has_verified_chart).toBe(false);
  });

  it('keeps actual birth hour and minute null when a provisional midnight chart exists', async () => {
    const user = {
      id: USER_ID,
      language: 'en',
      accessMode: 'journal',
      onboardingCompleted: true,
    };
    const birthData = {
      ownerUserId: USER_ID,
      birthDate: '1990-01-01',
      birthCity: 'Hanoi',
      timezone: 'Asia/Ho_Chi_Minh',
      birthTime: undefined,
      timeVerified: false,
      customerId: 'provisional-customer',
      chartId: 'provisional-chart',
      chartResult: { mode: 'western', birthInfo: { time: '00:00:00' } },
    };
    const { em } = buildEm({
      findOneImpl: (entity) =>
        entity === User
          ? user
          : entity === BirthData
            ? birthData
            : entity === UserOnboarding
              ? { birthTimeKnown: false }
              : null,
    });
    const service = await buildService(em);
    await expect(service.getCanonicalSnapshot(USER_ID)).resolves.toMatchObject({
      access_mode: 'journal',
      birth_time_knowledge: 'unknown',
      birth_hour: null,
      birth_minute: null,
    });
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

    expect(result).toMatchObject({
      email: null,
      name_source: null,
      birth_date: null,
      birth_city: null,
      birth_timezone: null,
      birth_latitude: null,
      birth_longitude: null,
      birth_time_knowledge: null,
      birth_hour: null,
      birth_minute: null,
      interests: [],
      consent_accepted: false,
      profile_submitted_at: null,
      last_submitted_checkpoint: null,
      next_required_checkpoint: 'profile',
    });
  });

  it('keeps social defaults and identity email distinct from a submitted Profile', async () => {
    const user = {
      id: USER_ID,
      language: 'en',
      email: 'social@example.com',
      name: 'Social default',
      nameSource: 'social_default',
      onboardingCompleted: false,
      preferredInterpretationStyle: 'beginner_friendly',
      preferredInterpretationLength: 'brief',
    };
    const onboarding = { userId: USER_ID, profileSubmittedAt: undefined };
    const { em } = buildEm({
      findOneImpl: (entity) => {
        if (entity === User) return user;
        if (entity === UserOnboarding) return onboarding;
        return null;
      },
    });
    const service = await buildService(em);

    const snapshot = await service.getCanonicalSnapshot(USER_ID);

    expect(snapshot).toMatchObject({
      email: 'social@example.com',
      name: 'Social default',
      name_source: 'social_default',
      profile_submitted_at: null,
      next_required_checkpoint: 'profile',
    });
  });

  it('keeps Profile as the next checkpoint when submitted profile data is incomplete', async () => {
    const user = {
      id: USER_ID,
      language: 'en',
      name: 'Alice',
      gender: null,
      sexualOrientation: null,
      onboardingCompleted: false,
    };
    const onboarding = {
      userId: USER_ID,
      profileSubmittedAt: new Date('2026-09-11T03:00:00.000Z'),
    };
    const { em } = buildEm({
      findOneImpl: (entity) => {
        if (entity === User) return user;
        if (entity === UserOnboarding) return onboarding;
        return null;
      },
    });
    const service = await buildService(em);

    await expect(service.getCanonicalSnapshot(USER_ID)).resolves.toMatchObject({
      next_required_checkpoint: 'profile',
    });
  });

  it('returns preferences when known-to-unknown follows persisted preferences and reading length', async () => {
    const user = {
      id: USER_ID,
      language: 'en',
      onboardingCompleted: false,
      gender: 'female',
      sexualOrientation: 'heterosexual',
      preferredInterpretationStyle: 'beginner_friendly',
      preferredInterpretationLength: 'brief',
    };
    const onboarding = {
      userId: USER_ID,
      profileSubmittedAt: new Date('2026-09-11T03:00:00.000Z'),
      birthTimeKnown: false,
      selectedInterest: 'career',
      readingLengthSubmittedAt: new Date('2026-09-11T03:05:00.000Z'),
      lastSubmittedCheckpoint: 'birthTimeKnowledge',
    };
    const birthData = {
      birthDate: '1990-01-01',
      birthCity: 'Hanoi',
      timezone: 'Asia/Ho_Chi_Minh',
    };
    const { em } = buildEm({
      findOneImpl: (entity) => {
        if (entity === User) return user;
        if (entity === UserOnboarding) return onboarding;
        if (entity === BirthData) return birthData;
        return null;
      },
    });
    const service = await buildService(em);

    await expect(service.getCanonicalSnapshot(USER_ID)).resolves.toMatchObject({
      birth_time_knowledge: 'unknown',
      interests: ['career'],
      reading_voice: 'beginner_friendly',
      reading_length: 'brief',
      next_required_checkpoint: 'preferences',
    });
  });

  it('requires birth time when unknown-to-known has no saved time despite persisted later progress', async () => {
    const user = {
      id: USER_ID,
      language: 'en',
      onboardingCompleted: false,
      gender: 'female',
      sexualOrientation: 'heterosexual',
      preferredInterpretationStyle: 'beginner_friendly',
      preferredInterpretationLength: 'brief',
    };
    const onboarding = {
      userId: USER_ID,
      profileSubmittedAt: new Date('2026-09-11T03:00:00.000Z'),
      birthTimeKnown: true,
      selectedInterest: 'career',
      readingLengthSubmittedAt: new Date('2026-09-11T03:05:00.000Z'),
      lastSubmittedCheckpoint: 'birthTimeKnowledge',
    };
    const birthData = {
      birthDate: '1990-01-01',
      birthCity: 'Hanoi',
      timezone: 'Asia/Ho_Chi_Minh',
    };
    const { em } = buildEm({
      findOneImpl: (entity) => {
        if (entity === User) return user;
        if (entity === UserOnboarding) return onboarding;
        if (entity === BirthData) return birthData;
        return null;
      },
    });
    const service = await buildService(em);

    await expect(service.getCanonicalSnapshot(USER_ID)).resolves.toMatchObject({
      birth_time_knowledge: 'known',
      next_required_checkpoint: 'birthTime',
    });
  });

  it.each([
    ['Profile marker is absent', {}, null, 'profile'],
    [
      'birth date is absent',
      { profileSubmittedAt: new Date('2026-09-11T03:00:00.000Z') },
      null,
      'birthDate',
    ],
    [
      'birth place is absent',
      { profileSubmittedAt: new Date('2026-09-11T03:00:00.000Z') },
      { birthDate: '1990-01-01' },
      'birthPlace',
    ],
    [
      'birth-time knowledge is absent',
      { profileSubmittedAt: new Date('2026-09-11T03:00:00.000Z') },
      {
        birthDate: '1990-01-01',
        birthCity: 'Hanoi',
        timezone: 'Asia/Ho_Chi_Minh',
      },
      'birthTimeKnowledge',
    ],
    [
      'known birth time has not been submitted',
      {
        profileSubmittedAt: new Date('2026-09-11T03:00:00.000Z'),
        birthTimeKnown: true,
      },
      {
        birthDate: '1990-01-01',
        birthCity: 'Hanoi',
        timezone: 'Asia/Ho_Chi_Minh',
      },
      'birthTime',
    ],
    [
      'unknown birth time skips the picker',
      {
        profileSubmittedAt: new Date('2026-09-11T03:00:00.000Z'),
        birthTimeKnown: false,
      },
      {
        birthDate: '1990-01-01',
        birthCity: 'Hanoi',
        timezone: 'Asia/Ho_Chi_Minh',
      },
      'preferences',
    ],
    [
      'selected interest is absent after a complete time branch',
      {
        profileSubmittedAt: new Date('2026-09-11T03:00:00.000Z'),
        birthTimeKnown: true,
      },
      {
        birthDate: '1990-01-01',
        birthCity: 'Hanoi',
        timezone: 'Asia/Ho_Chi_Minh',
        birthTime: '08:30:00',
      },
      'preferences',
    ],
    [
      'reading length waits for explicit submission despite the default preference',
      {
        profileSubmittedAt: new Date('2026-09-11T03:00:00.000Z'),
        birthTimeKnown: false,
        selectedInterest: 'career',
      },
      {
        birthDate: '1990-01-01',
        birthCity: 'Hanoi',
        timezone: 'Asia/Ho_Chi_Minh',
      },
      'readingLength',
    ],
    [
      'consent follows an explicit reading-length submission',
      {
        profileSubmittedAt: new Date('2026-09-11T03:00:00.000Z'),
        birthTimeKnown: false,
        selectedInterest: 'career',
        readingLengthSubmittedAt: new Date('2026-09-11T03:05:00.000Z'),
      },
      {
        birthDate: '1990-01-01',
        birthCity: 'Hanoi',
        timezone: 'Asia/Ho_Chi_Minh',
      },
      'consent',
    ],
  ])(
    'derives %s from canonical checkpoint data',
    async (_scenario, onboardingOverrides, birthData, expected) => {
      const user = {
        id: USER_ID,
        language: 'en',
        onboardingCompleted: false,
        gender: 'female',
        sexualOrientation: null,
        preferredInterpretationStyle: 'beginner_friendly',
        preferredInterpretationLength: 'brief',
      };
      const onboarding = { userId: USER_ID, ...onboardingOverrides };
      const { em } = buildEm({
        findOneImpl: (entity) => {
          if (entity === User) return user;
          if (entity === UserOnboarding) return onboarding;
          if (entity === BirthData) return birthData;
          return null;
        },
      });
      const service = await buildService(em);

      await expect(
        service.getCanonicalSnapshot(USER_ID),
      ).resolves.toMatchObject({
        next_required_checkpoint: expected,
      });
    },
  );

  it('returns null next checkpoint after completion with null orientation', async () => {
    const user = {
      id: USER_ID,
      language: 'en',
      onboardingCompleted: true,
      sexualOrientation: null,
      preferredInterpretationStyle: 'beginner_friendly',
      preferredInterpretationLength: 'brief',
    };
    const { em } = buildEm({
      findOneImpl: (entity) => (entity === User ? user : null),
    });
    const service = await buildService(em);

    await expect(service.getCanonicalSnapshot(USER_ID)).resolves.toMatchObject({
      next_required_checkpoint: null,
    });
  });

  it('wraps the reusable canonical snapshot in the standard getMe envelope without interest queries', async () => {
    const user = {
      id: USER_ID,
      language: 'en',
      onboardingCompleted: false,
      preferredInterpretationStyle: 'beginner_friendly',
      preferredInterpretationLength: 'brief',
    };
    const onboarding = {
      userId: USER_ID,
      selectedInterest: 'career',
    };
    const { em } = buildEm({
      findOneImpl: (entity) => {
        if (entity === User) return user;
        if (entity === UserOnboarding) return onboarding;
        return null;
      },
    });
    const service = await buildService(em);

    const snapshot = await service.getCanonicalSnapshot(USER_ID);
    jest.clearAllMocks();
    const result = await service.getMe(USER_ID);

    expect(result).toEqual(snapshot);
    expect(snapshot.interests).toEqual(['career']);
    expect(
      em.find.mock.calls.filter(([entity]) => entity === Interest),
    ).toHaveLength(0);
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

    expect(result.consent_accepted).toBe(false);
  });

  it('checks both mandatory consent types when unrelated consent rows exist', async () => {
    const user = {
      id: USER_ID,
      language: 'en',
      onboardingCompleted: true,
      preferredInterpretationStyle: 'beginner_friendly',
      preferredInterpretationLength: 'brief',
    };
    const consents = [
      { userId: USER_ID, consentType: 'ai_journal', granted: true },
      { userId: USER_ID, consentType: 'tos', granted: true },
      {
        userId: USER_ID,
        consentType: 'finance_disclaimer',
        granted: true,
      },
    ];
    const { em } = buildEm({
      findOneImpl: (entity) => (entity === User ? user : null),
      findImpl: (entity, where, findOptions) => {
        if (entity !== Consent) return [];

        const requiredTypes = where?.consentType?.$in;
        if (requiredTypes) {
          return consents.filter((consent) =>
            requiredTypes.includes(consent.consentType),
          );
        }

        return findOptions?.limit
          ? consents.slice(0, findOptions.limit)
          : consents;
      },
    });
    const service = await buildService(em);

    const result = await service.getMe(USER_ID);

    expect(result.consent_accepted).toBe(true);
    expect(em.find).toHaveBeenCalledWith(Consent, {
      userId: USER_ID,
      consentType: { $in: ['tos', 'finance_disclaimer'] },
    });
  });

  it('throws UnauthorizedException when the JWT user no longer exists', async () => {
    const { em } = buildEm();
    const service = await buildService(em);

    await expect(service.getMe(USER_ID)).rejects.toBeInstanceOf(
      UnauthorizedException,
    );
  });
});

describe('UsersService.updateTimezone', () => {
  function fixture(timezone = 'UTC', deletionState = 'active') {
    const persisted = {
      id: USER_ID,
      language: 'en',
      timezone,
      deletionState,
      name: 'Original profile',
      onboardingCompleted: false,
      journalPinHash: 'secret-pin',
    };
    // nativeUpdate deliberately leaves the managed copy stale, as MikroORM does.
    const managed = { ...persisted };
    const birthData = {
      birthDate: '1990-01-01',
      birthCity: 'Hanoi',
      timezone: 'Asia/Tokyo',
    };
    const settings = { time: '07:00', enabled: true };
    const { em } = buildEm();
    em.findOne.mockImplementation(async (entity, where, options) => {
      if (entity === BirthData) return birthData;
      if (entity !== User || where.id !== USER_ID) return null;
      if (
        where.deletionState &&
        where.deletionState !== persisted.deletionState
      ) {
        return null;
      }
      if (options?.refresh) Object.assign(managed, persisted);
      return managed;
    });
    em.nativeUpdate = jest.fn(async (_entity, where, data) => {
      if (
        where.id !== USER_ID ||
        where.deletionState !== persisted.deletionState
      ) {
        return 0;
      }
      // Simulate a concurrent profile write before the timezone-only UPDATE.
      persisted.name = 'Concurrent profile';
      Object.assign(persisted, data);
      return 1;
    });
    return { em, persisted, managed, birthData, settings };
  }

  it('writes only the authenticated active user timezone and reads a fresh safe snapshot', async () => {
    const { em, persisted, managed, birthData, settings } = fixture();
    const originalBirth = { ...birthData };
    const originalSettings = { ...settings };
    const service = await buildService(em);

    const result = await service.updateTimezone(USER_ID, {
      timezone: 'Asia/Ho_Chi_Minh',
    });

    expect(em.nativeUpdate).toHaveBeenCalledTimes(1);
    expect(em.nativeUpdate).toHaveBeenCalledWith(
      User,
      { id: USER_ID, deletionState: 'active' },
      {
        timezone: 'Asia/Ho_Chi_Minh',
        updatedAt: expect.any(Date),
        notificationNextPlanAt: expect.any(Date),
        notificationPlanVersion: expect.objectContaining({
          sql: 'notification_plan_version + 1',
        }),
        notificationPlanLeaseToken: null,
        notificationPlanLeaseUntil: null,
        notificationPlanStartedAt: null,
        notificationPlanWakeupAt: null,
      },
    );
    expect(persisted.timezone).toBe('Asia/Ho_Chi_Minh');
    expect(result).toMatchObject({
      user_id: USER_ID,
      timezone: 'Asia/Ho_Chi_Minh',
      birth_timezone: 'Asia/Tokyo',
      name: 'Concurrent profile',
      next_required_checkpoint: 'profile',
    });
    expect(managed.timezone).toBe(result.timezone);
    expect(result).not.toHaveProperty('journalPinHash');
    expect(result).not.toHaveProperty('journal_pin_hash');
    expect(birthData).toEqual(originalBirth);
    expect(settings).toEqual(originalSettings);
    expect(em.flush).not.toHaveBeenCalled();
  });

  it('skips writes when the persisted timezone already matches', async () => {
    const { em } = fixture('Asia/Ho_Chi_Minh');
    const service = await buildService(em);

    await expect(
      service.updateTimezone(USER_ID, { timezone: 'Asia/Ho_Chi_Minh' }),
    ).resolves.toMatchObject({ timezone: 'Asia/Ho_Chi_Minh' });

    expect(em.nativeUpdate).not.toHaveBeenCalled();
    expect(em.flush).not.toHaveBeenCalled();
  });

  it('keeps GET read-only while separating device and birth timezones', async () => {
    const { em } = fixture('America/New_York');
    const service = await buildService(em);

    await expect(service.getMe(USER_ID)).resolves.toMatchObject({
      timezone: 'America/New_York',
      birth_timezone: 'Asia/Tokyo',
    });
    expect(em.nativeUpdate).not.toHaveBeenCalled();
    expect(em.flush).not.toHaveBeenCalled();
  });

  it.each(['deletion_pending', 'purging'])(
    'rejects a %s account without writing',
    async (state) => {
      const { em } = fixture('UTC', state);
      const service = await buildService(em);

      await expect(
        service.updateTimezone(USER_ID, { timezone: 'Asia/Ho_Chi_Minh' }),
      ).rejects.toMatchObject({ status: 401 });
      expect(em.nativeUpdate).not.toHaveBeenCalled();
      expect(em.flush).not.toHaveBeenCalled();
    },
  );

  it('rejects a missing user without writing', async () => {
    const { em } = fixture();
    const service = await buildService(em);

    await expect(
      service.updateTimezone('missing-user', { timezone: 'UTC' }),
    ).rejects.toMatchObject({ status: 401 });
    expect(em.nativeUpdate).not.toHaveBeenCalled();
  });

  it('rejects an account that becomes inactive before the scoped update', async () => {
    const { em, persisted } = fixture();
    em.nativeUpdate.mockImplementation(async () => {
      persisted.deletionState = 'deletion_pending';
      return 0;
    });
    const service = await buildService(em);

    await expect(
      service.updateTimezone(USER_ID, { timezone: 'Asia/Ho_Chi_Minh' }),
    ).rejects.toMatchObject({ status: 401 });
    expect(persisted.timezone).toBe('UTC');
    expect(em.flush).not.toHaveBeenCalled();
  });
});

describe('UsersService.updateInterpretationPreferences', () => {
  it('updates reading_voice and reading_depth in place', async () => {
    const user: Record<string, unknown> = {
      id: USER_ID,
      language: 'en',
      onboardingCompleted: true,
      preferredInterpretationStyle: 'beginner_friendly',
      preferredInterpretationLength: 'brief',
    };
    const { em } = buildEm({
      findOneImpl: (entity) => (entity === User ? user : null),
    });
    const service = await buildService(em, {
      isPremium: jest.fn().mockResolvedValue(true),
    });

    const result = await service.updateInterpretationPreferences(USER_ID, {
      reading_voice: 'poetic_storyteller',
      reading_depth: 'deep',
    });

    expect(user.preferredInterpretationStyle).toBe('poetic_storyteller');
    expect(user.preferredInterpretationLength).toBe('deep');
    expect(result.reading_voice).toBe('poetic_storyteller');
    expect(result.reading_length).toBe('deep');
    expect(em.flush).toHaveBeenCalled();
  });

  it('updates the astrology mode and returns it in the user snapshot', async () => {
    const user: Record<string, unknown> = {
      id: USER_ID,
      language: 'en',
      conversationMode: 'western',
      onboardingCompleted: true,
      preferredInterpretationStyle: 'beginner_friendly',
      preferredInterpretationLength: 'brief',
    };
    const { em } = buildEm({
      findOneImpl: (entity) => (entity === User ? user : null),
    });
    const service = await buildService(em, {
      isPremium: jest.fn().mockResolvedValue(true),
    });

    const result = await service.updateInterpretationPreferences(USER_ID, {
      mode: 'vedic',
    });

    expect(user.conversationMode).toBe('vedic');
    expect(result.mode).toBe('vedic');
    expect(em.flush).toHaveBeenCalled();
  });

  it('rejects Vedic mode for a Free user', async () => {
    const user: Record<string, unknown> = {
      id: USER_ID,
      language: 'en',
      conversationMode: 'western',
      onboardingCompleted: true,
      preferredInterpretationStyle: 'beginner_friendly',
      preferredInterpretationLength: 'brief',
    };
    const { em } = buildEm({
      findOneImpl: (entity) => (entity === User ? user : null),
    });
    const service = await buildService(em, {
      isPremium: jest.fn().mockResolvedValue(false),
    });

    await expect(
      service.updateInterpretationPreferences(USER_ID, { mode: 'vedic' }),
    ).rejects.toMatchObject({ code: 'PREMIUM_REQUIRED', status: 403 });
    expect(user.conversationMode).toBe('western');
    expect(em.flush).not.toHaveBeenCalled();
  });

  it('leaves a field untouched when omitted from the request', async () => {
    const user: Record<string, unknown> = {
      id: USER_ID,
      language: 'en',
      onboardingCompleted: true,
      preferredInterpretationStyle: 'classic_jyotishi',
      preferredInterpretationLength: 'balanced',
    };
    const { em } = buildEm({
      findOneImpl: (entity) => (entity === User ? user : null),
    });
    const service = await buildService(em, {
      isPremium: jest.fn().mockResolvedValue(true),
    });

    await service.updateInterpretationPreferences(USER_ID, {
      reading_voice: 'warm_friend',
    });

    expect(user.preferredInterpretationStyle).toBe('warm_friend');
    expect(user.preferredInterpretationLength).toBe('balanced');
  });

  it('caps reading_depth to brief for a Free-tier caller', async () => {
    const user: Record<string, unknown> = {
      id: USER_ID,
      language: 'en',
      onboardingCompleted: true,
      preferredInterpretationStyle: 'beginner_friendly',
      preferredInterpretationLength: 'brief',
    };
    const { em } = buildEm({
      findOneImpl: (entity) => (entity === User ? user : null),
    });
    const service = await buildService(em, {
      isPremium: jest.fn().mockResolvedValue(false),
    });

    const result = await service.updateInterpretationPreferences(USER_ID, {
      reading_depth: 'deep',
    });

    expect(user.preferredInterpretationLength).toBe('brief');
    expect(result.reading_length).toBe('brief');
  });

  it('throws UnauthorizedException when the JWT subject has no matching User row', async () => {
    const { em } = buildEm();
    const service = await buildService(em);

    await expect(
      service.updateInterpretationPreferences(USER_ID, {
        reading_voice: 'warm_friend',
      }),
    ).rejects.toBeInstanceOf(UnauthorizedException);
  });
});

describe('UsersService.updateLanguage', () => {
  function fixture(language = 'en', deletionState = 'active') {
    const persisted = {
      id: USER_ID,
      language,
      timezone: 'UTC',
      deletionState,
      name: 'Original profile',
      onboardingCompleted: false,
      journalPinHash: 'secret-pin',
    };
    // nativeUpdate deliberately leaves the managed copy stale, as MikroORM does.
    const managed = { ...persisted };
    const birthData = {
      birthDate: '1990-01-01',
      birthCity: 'Hanoi',
      timezone: 'Asia/Tokyo',
    };
    const settings = { time: '07:00', enabled: true };
    const { em } = buildEm();
    em.findOne.mockImplementation(async (entity, where, options) => {
      if (entity === BirthData) return birthData;
      if (entity !== User || where.id !== USER_ID) return null;
      if (
        where.deletionState &&
        where.deletionState !== persisted.deletionState
      ) {
        return null;
      }
      if (options?.refresh) Object.assign(managed, persisted);
      return managed;
    });
    em.nativeUpdate = jest.fn(async (_entity, where, data) => {
      if (
        where.id !== USER_ID ||
        where.deletionState !== persisted.deletionState
      ) {
        return 0;
      }
      // Simulate a concurrent profile write before the language-only UPDATE.
      persisted.name = 'Concurrent profile';
      Object.assign(persisted, data);
      return 1;
    });
    return { em, persisted, managed, birthData, settings };
  }

  it('writes only the authenticated active user language and reads a fresh safe snapshot', async () => {
    const { em, persisted, managed, birthData, settings } = fixture();
    const originalBirth = { ...birthData };
    const originalSettings = { ...settings };
    const service = await buildService(em);

    const result = await service.updateLanguage(USER_ID, {
      language: 'fr',
    });

    expect(em.nativeUpdate).toHaveBeenCalledTimes(1);
    expect(em.nativeUpdate).toHaveBeenCalledWith(
      User,
      { id: USER_ID, deletionState: 'active' },
      {
        language: 'fr',
        updatedAt: expect.any(Date),
        notificationNextPlanAt: expect.any(Date),
        notificationPlanVersion: expect.objectContaining({
          sql: 'notification_plan_version + 1',
        }),
        notificationPlanLeaseToken: null,
        notificationPlanLeaseUntil: null,
        notificationPlanStartedAt: null,
        notificationPlanWakeupAt: null,
      },
    );
    expect(persisted.language).toBe('fr');
    expect(result).toMatchObject({
      user_id: USER_ID,
      language: 'fr',
      birth_timezone: 'Asia/Tokyo',
      name: 'Concurrent profile',
      next_required_checkpoint: 'profile',
    });
    expect(managed.language).toBe(result.language);
    expect(result).not.toHaveProperty('journalPinHash');
    expect(result).not.toHaveProperty('journal_pin_hash');
    expect(birthData).toEqual(originalBirth);
    expect(settings).toEqual(originalSettings);
    expect(em.flush).not.toHaveBeenCalled();
  });

  it('skips writes when the persisted language already matches', async () => {
    const { em } = fixture('fr');
    const service = await buildService(em);

    await expect(
      service.updateLanguage(USER_ID, { language: 'fr' }),
    ).resolves.toMatchObject({ language: 'fr' });

    expect(em.nativeUpdate).not.toHaveBeenCalled();
    expect(em.flush).not.toHaveBeenCalled();
  });

  it('keeps GET read-only while preserving the birth timezone', async () => {
    const { em } = fixture('es');
    const service = await buildService(em);

    await expect(service.getMe(USER_ID)).resolves.toMatchObject({
      language: 'es',
      birth_timezone: 'Asia/Tokyo',
    });
    expect(em.nativeUpdate).not.toHaveBeenCalled();
    expect(em.flush).not.toHaveBeenCalled();
  });

  it.each(['deletion_pending', 'purging'])(
    'rejects a %s account without writing',
    async (state) => {
      const { em } = fixture('en', state);
      const service = await buildService(em);

      await expect(
        service.updateLanguage(USER_ID, { language: 'fr' }),
      ).rejects.toMatchObject({ status: 401 });
      expect(em.nativeUpdate).not.toHaveBeenCalled();
      expect(em.flush).not.toHaveBeenCalled();
    },
  );

  it('rejects a missing user without writing', async () => {
    const { em } = fixture();
    const service = await buildService(em);

    await expect(
      service.updateLanguage('missing-user', { language: 'en' }),
    ).rejects.toMatchObject({ status: 401 });
    expect(em.nativeUpdate).not.toHaveBeenCalled();
  });

  it('rejects an account that becomes inactive before the scoped update', async () => {
    const { em, persisted } = fixture();
    em.nativeUpdate.mockImplementation(async () => {
      persisted.deletionState = 'deletion_pending';
      return 0;
    });
    const service = await buildService(em);

    await expect(
      service.updateLanguage(USER_ID, { language: 'fr' }),
    ).rejects.toMatchObject({ status: 401 });
    expect(persisted.language).toBe('en');
    expect(em.flush).not.toHaveBeenCalled();
  });
});
