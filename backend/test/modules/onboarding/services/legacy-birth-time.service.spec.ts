// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';

import { AppException } from '@common/exceptions';
import { LegacyBirthTimeService } from '@/modules/onboarding/services/legacy-birth-time.service';
import { UserOnboarding } from '@/modules/onboarding/entities/user-onboarding.entity';
import { CustomerChartResolverService } from '@/modules/identity/services/customer-chart-resolver.service';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { LifeMapService } from '@/modules/life-map/services/life-map.service';
import { UsersService } from '@/modules/users/services/users.service';
import { User } from '@/modules/users/entities/user.entity';

const USER_ID = '11111111-1111-1111-1111-111111111111';
const SNAPSHOT = {
  user_id: USER_ID,
  has_completed_onboarding: true,
  access_mode: 'life_map',
  birth_time_knowledge: 'known',
  birth_hour: 10,
  birth_minute: 30,
};
const PLACE = {
  birth_city: 'Hanoi',
  timezone: 'Asia/Ho_Chi_Minh',
  birth_latitude: 21.0285,
  birth_longitude: 105.8542,
};

describe('LegacyBirthTimeService', () => {
  let service: LegacyBirthTimeService;
  let user: any;
  let birthData: any;
  let onboarding: any;
  let em: { findOne: jest.Mock; flush: jest.Mock };
  let identity: { updateBirthTime: jest.Mock };
  let lifeMap: {
    invalidateInterpretations: jest.Mock;
    generateAhaMoment: jest.Mock;
  };
  let users: { getCanonicalSnapshot: jest.Mock };

  const expectAppException = async (
    promise: Promise<unknown>,
    code,
    status,
  ) => {
    const error = await promise.then(
      () => null,
      (e) => e,
    );
    expect(error).toBeInstanceOf(AppException);
    expect(error.code).toBe(code);
    expect(error.getStatus()).toBe(status);
  };

  beforeEach(async () => {
    user = {
      id: USER_ID,
      onboardingCompleted: true,
      accessMode: 'journal',
      gender: 'female',
      conversationMode: 'western',
    };
    birthData = {
      ownerUserId: USER_ID,
      birthDate: '1990-01-01',
      birthTime: undefined,
      birthCity: 'Hanoi',
      timezone: 'Asia/Ho_Chi_Minh',
      latitude: 21.0285,
      longitude: 105.8542,
      timeVerified: false,
    };
    onboarding = {
      userId: USER_ID,
      birthTimeKnown: false,
      entryMode: 'journal',
    };
    em = {
      findOne: jest.fn(async (entity) =>
        entity === User
          ? user
          : entity === BirthData
            ? birthData
            : entity === UserOnboarding
              ? onboarding
              : null,
      ),
      flush: jest.fn().mockResolvedValue(undefined),
    };
    identity = {
      updateBirthTime: jest.fn().mockResolvedValue({ chartId: 'c' }),
    };
    lifeMap = {
      invalidateInterpretations: jest.fn().mockResolvedValue(undefined),
      generateAhaMoment: jest.fn().mockResolvedValue(undefined),
    };
    users = { getCanonicalSnapshot: jest.fn().mockResolvedValue(SNAPSHOT) };

    const moduleRef = await Test.createTestingModule({
      providers: [
        LegacyBirthTimeService,
        { provide: EntityManager, useValue: em },
        { provide: CustomerChartResolverService, useValue: identity },
        { provide: LifeMapService, useValue: lifeMap },
        { provide: UsersService, useValue: users },
      ],
    }).compile();
    service = moduleRef.get(LegacyBirthTimeService);
  });

  describe('success', () => {
    it('rebuilds the chart, unlocks life_map and returns the canonical snapshot', async () => {
      const result = await service.completeBirthTime(USER_ID, {
        birth_time: '10:30:00',
      });

      expect(identity.updateBirthTime).toHaveBeenCalledWith(
        USER_ID,
        { birthTime: '10:30:00', gender: 'female', mode: 'western' },
        expect.any(Function),
      );
      expect(user.accessMode).toBe('life_map');
      expect(onboarding.birthTimeKnown).toBe(true);
      expect(onboarding.entryMode).toBe('life_map');
      expect(user.onboardingCompleted).toBe(true);
      expect(users.getCanonicalSnapshot).toHaveBeenCalledWith(USER_ID);
      expect(result).toBe(SNAPSHOT);
      expect(em.flush).toHaveBeenCalled();
      expect(lifeMap.generateAhaMoment).toHaveBeenCalledWith(USER_ID);
    });

    it('wires the chart-changed callback to interpretation invalidation', async () => {
      await service.completeBirthTime(USER_ID, { birth_time: '10:30:00' });

      const callback = identity.updateBirthTime.mock.calls[0][2];
      const tx = {};
      await callback(tx);
      expect(lifeMap.invalidateInterpretations).toHaveBeenCalledWith(
        USER_ID,
        tx,
      );
    });

    it.each([
      ['male', 'male'],
      ['female', 'female'],
      ['other', 'other'],
      ['prefer_not_to_say', 'other'],
      [undefined, 'other'],
    ])('maps user gender %s to partner gender %s', async (gender, expected) => {
      user.gender = gender;
      await service.completeBirthTime(USER_ID, { birth_time: '10:30:00' });
      expect(identity.updateBirthTime.mock.calls[0][1].gender).toBe(expected);
    });

    it('persists a complete place group and flushes before the chart rebuild', async () => {
      birthData.latitude = undefined;
      birthData.longitude = undefined;
      const order: string[] = [];
      em.flush.mockImplementation(async () => {
        order.push(`flush:${birthData.latitude}`);
      });
      identity.updateBirthTime.mockImplementation(async () => {
        order.push('updateBirthTime');
        return { chartId: 'c' };
      });

      await service.completeBirthTime(USER_ID, {
        birth_time: '10:30:00',
        ...PLACE,
        birth_city: 'Da Nang',
      });

      expect(birthData).toMatchObject({
        birthCity: 'Da Nang',
        timezone: 'Asia/Ho_Chi_Minh',
        latitude: 21.0285,
        longitude: 105.8542,
      });
      expect(order.indexOf('flush:21.0285')).toBeGreaterThanOrEqual(0);
      expect(order.indexOf('flush:21.0285')).toBeLessThan(
        order.indexOf('updateBirthTime'),
      );
    });

    it('does not touch stored place data when no place group is given', async () => {
      await service.completeBirthTime(USER_ID, { birth_time: '10:30:00' });
      expect(birthData).toMatchObject({
        birthCity: 'Hanoi',
        latitude: 21.0285,
        longitude: 105.8542,
      });
    });

    it('does not fail when no onboarding row exists', async () => {
      em.findOne.mockImplementation(async (entity) =>
        entity === User ? user : entity === BirthData ? birthData : null,
      );
      await expect(
        service.completeBirthTime(USER_ID, { birth_time: '10:30:00' }),
      ).resolves.toBe(SNAPSHOT);
      expect(user.accessMode).toBe('life_map');
    });

    it('swallows an AHA_MOMENT generation failure', async () => {
      lifeMap.generateAhaMoment.mockRejectedValue(new Error('boom'));
      await expect(
        service.completeBirthTime(USER_ID, { birth_time: '10:30:00' }),
      ).resolves.toBe(SNAPSHOT);
    });
  });

  describe('RES-002 / 409', () => {
    it('rejects a user who has not completed onboarding', async () => {
      user.onboardingCompleted = false;
      await expectAppException(
        service.completeBirthTime(USER_ID, { birth_time: '10:30:00' }),
        'RES-002',
        409,
      );
      expect(identity.updateBirthTime).not.toHaveBeenCalled();
      expect(em.flush).not.toHaveBeenCalled();
    });

    it('rejects a user who already has a verified chart', async () => {
      user.accessMode = 'life_map';
      birthData.timeVerified = true;
      birthData.birthTime = '09:00:00';
      birthData.customerId = 'customer-1';
      birthData.chartId = 'chart-1';
      await expectAppException(
        service.completeBirthTime(USER_ID, { birth_time: '10:30:00' }),
        'RES-002',
        409,
      );
      expect(identity.updateBirthTime).not.toHaveBeenCalled();
    });

    it.each([
      ['journal access mode', { accessMode: 'journal' }, {}],
      ['unverified time', {}, { timeVerified: false }],
      ['missing birth time', {}, { birthTime: undefined }],
      ['missing chart id', {}, { chartId: undefined }],
      ['missing customer id', {}, { customerId: undefined }],
    ])(
      'still accepts a user with %s',
      async (_label, userOverride, birthOverride) => {
        Object.assign(user, { accessMode: 'life_map' }, userOverride);
        Object.assign(
          birthData,
          {
            timeVerified: true,
            birthTime: '09:00:00',
            customerId: 'customer-1',
            chartId: 'chart-1',
          },
          birthOverride,
        );
        await expect(
          service.completeBirthTime(USER_ID, { birth_time: '10:30:00' }),
        ).resolves.toBe(SNAPSHOT);
      },
    );
  });

  describe('VAL-001 / 400', () => {
    it.each([
      ['city only', { birth_city: 'Hanoi' }],
      ['no coordinates', { birth_city: 'Hanoi', timezone: 'Asia/Ho_Chi_Minh' }],
      ['missing longitude', { ...PLACE, birth_longitude: undefined }],
      ['missing timezone', { ...PLACE, timezone: null }],
    ])('rejects a partial place group (%s)', async (_label, place) => {
      await expectAppException(
        service.completeBirthTime(USER_ID, {
          birth_time: '10:30:00',
          ...place,
        }),
        'VAL-001',
        400,
      );
      expect(identity.updateBirthTime).not.toHaveBeenCalled();
      expect(em.flush).not.toHaveBeenCalled();
    });

    it.each([
      ['latitude', { latitude: undefined }],
      ['longitude', { longitude: null }],
    ])(
      'rejects missing stored %s when no place group is provided',
      async (_label, override) => {
        Object.assign(birthData, override);
        await expectAppException(
          service.completeBirthTime(USER_ID, { birth_time: '10:30:00' }),
          'VAL-001',
          400,
        );
        expect(identity.updateBirthTime).not.toHaveBeenCalled();
      },
    );
  });

  describe('SRV-001 / 500', () => {
    it('maps a chart rebuild failure to SRV-001 and leaves access untouched', async () => {
      identity.updateBirthTime.mockRejectedValue(new Error('vedic down'));
      await expectAppException(
        service.completeBirthTime(USER_ID, { birth_time: '10:30:00' }),
        'SRV-001',
        500,
      );
      expect(user.accessMode).toBe('journal');
      expect(onboarding.birthTimeKnown).toBe(false);
      expect(lifeMap.generateAhaMoment).not.toHaveBeenCalled();
    });
  });
});
