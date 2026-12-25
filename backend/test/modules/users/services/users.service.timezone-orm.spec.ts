// @ts-nocheck
import { jest } from '@jest/globals';
import { MikroORM } from '@mikro-orm/postgresql';

import { UsersService } from '@/modules/users/services/users.service';
import { User, userSchema } from '@/modules/users/entities/user.entity';
import { birthDataSchema } from '@/modules/identity/entities/birth-data.entity';
import { userOnboardingSchema } from '@/modules/onboarding/entities/user-onboarding.entity';
import { consentSchema } from '@/modules/onboarding/entities/consent.entity';

// Real metadata, hydration and identity map; the driver boundary never connects.
describe('UsersService timezone with MikroORM identity map (no database)', () => {
  let orm;

  beforeAll(async () => {
    orm = await MikroORM.init({
      entities: [
        userSchema,
        birthDataSchema,
        userOnboardingSchema,
        consentSchema,
      ],
      dbName: 'timezone_fixture_no_connection',
      connect: false,
    });
  });

  afterEach(() => jest.restoreAllMocks());
  afterAll(async () => {
    await orm?.close();
  });

  it('refreshes a native-updated timezone and concurrent profile without flushing either stale entity or birth data', async () => {
    const userId = '11111111-1111-1111-1111-111111111111';
    const em = orm.em.fork();
    const persisted = {
      id: userId,
      timezone: 'UTC',
      language: 'en',
      name: 'Before',
      deletionState: 'active',
      onboardingCompleted: false,
      conversationMode: 'western',
      journalAiOptin: false,
    };
    const birth = {
      id: '22222222-2222-2222-2222-222222222222',
      timezone: 'Asia/Tokyo',
      birthDate: '1990-01-01',
      birthCity: 'Tokyo',
    };
    const driver = orm.em.getDriver();
    jest.spyOn(driver, 'findOne').mockImplementation(async (entity) => {
      const name = typeof entity === 'string' ? entity : entity.name;
      if (name === 'User') return { ...persisted };
      if (name === 'BirthData') return { ...birth };
      return null;
    });
    jest.spyOn(driver, 'find').mockResolvedValue([]);
    const update = jest
      .spyOn(driver, 'nativeUpdate')
      .mockImplementation(async (_entity, _where, data) => {
        persisted.name = 'Concurrent profile';
        Object.assign(persisted, data);
        return { affectedRows: 1 };
      });
    const flush = jest.spyOn(em, 'flush');
    const service = new UsersService(em, { isPremium: async () => false }, {});
    const managed = await em.findOne(User, { id: userId });
    expect(managed.timezone).toBe('UTC');

    const snapshot = await service.updateTimezone(userId, {
      timezone: 'Asia/Ho_Chi_Minh',
    });

    expect(snapshot).toMatchObject({
      timezone: 'Asia/Ho_Chi_Minh',
      birth_timezone: 'Asia/Tokyo',
      name: 'Concurrent profile',
    });
    expect(managed.timezone).toBe('Asia/Ho_Chi_Minh');
    expect(managed.name).toBe('Concurrent profile');
    expect(update).toHaveBeenCalledTimes(1);
    expect(update.mock.calls[0][0]).toBe(User);
    expect(update.mock.calls[0][1]).toEqual({
      $and: [{ deletedAt: null }, { id: userId, deletionState: 'active' }],
    });
    expect(update.mock.calls[0][2]).toEqual({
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
    });
    expect(flush).not.toHaveBeenCalled();
    expect(birth.timezone).toBe('Asia/Tokyo');

    await service.updateTimezone(userId, { timezone: 'Asia/Ho_Chi_Minh' });
    expect(update).toHaveBeenCalledTimes(1);
  });
});
