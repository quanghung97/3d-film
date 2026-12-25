// @ts-nocheck
import { jest } from '@jest/globals';
import { MikroORM } from '@mikro-orm/postgresql';

import { SendNotificationJob } from '@/worker/jobs/handlers/send-notification.job';
import { Notification } from '@/modules/notifications/entities/notification.entity';

import { UsersService } from '@/modules/users/services/users.service';
import { User, userSchema } from '@/modules/users/entities/user.entity';
import { birthDataSchema } from '@/modules/identity/entities/birth-data.entity';
import { userOnboardingSchema } from '@/modules/onboarding/entities/user-onboarding.entity';
import { consentSchema } from '@/modules/onboarding/entities/consent.entity';

// Real metadata, hydration and identity map; the driver boundary never connects.
describe('UsersService language with MikroORM identity map (no database)', () => {
  let orm;

  beforeAll(async () => {
    orm = await MikroORM.init({
      entities: [
        userSchema,
        birthDataSchema,
        userOnboardingSchema,
        consentSchema,
      ],
      dbName: 'language_fixture_no_connection',
      connect: false,
    });
  });

  afterEach(() => jest.restoreAllMocks());
  afterAll(async () => {
    await orm?.close();
  });

  it.each(['en', 'es', 'fr', 'zh', 'ja', 'ko', 'vi'])(
    'refreshes native language %s and concurrent profile, then uses it for future pushes',
    async (language) => {
      const userId = '11111111-1111-1111-1111-111111111111';
      const em = orm.em.fork();
      const persisted = {
        id: userId,
        timezone: 'UTC',
        language: 'de',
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
      const service = new UsersService(
        em,
        { isPremium: async () => false },
        {},
      );
      const managed = await em.findOne(User, { id: userId });
      expect(managed.language).toBe('de');

      const snapshot = await service.updateLanguage(userId, {
        language,
      });

      expect(snapshot).toMatchObject({
        language,
        birth_timezone: 'Asia/Tokyo',
        name: 'Concurrent profile',
      });
      expect(managed.language).toBe(language);
      expect(managed.name).toBe('Concurrent profile');
      expect(update).toHaveBeenCalledTimes(1);
      expect(update.mock.calls[0][0]).toBe(User);
      expect(update.mock.calls[0][1]).toEqual({
        $and: [{ deletedAt: null }, { id: userId, deletionState: 'active' }],
      });
      expect(update.mock.calls[0][2]).toEqual({
        language,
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

      // The future identifier-only push reads the freshly stored account language.
      // All FCM and device-provider boundaries are controlled; nothing leaves this test.
      const row = {
        id: 'notice-1',
        userId,
        status: 'sent',
        type: 'vedic-tip',
        title: 'notifications.vedic-tip.title',
        body: 'notifications.vedic-tip.body',
        data: {},
      };
      const deliveryEm = {
        findOne: jest.fn(async (entity) =>
          entity === User ? persisted : entity === Notification ? row : null,
        ),
        nativeUpdate: jest.fn(async () => 1),
      };
      const translate = jest.fn(() => 'localized fixture');
      const sendEach = jest.fn(async () => ({
        responses: [{ success: true }],
      }));
      const push = new SendNotificationJob(
        { messaging: () => ({ sendEach }) },
        {
          findByUser: async () => [{ token: 'controlled-token' }],
          removeDeadTokens: jest.fn(),
        },
        { canReceivePush: async () => true },
        { translate },
        { warn: jest.fn() },
        { fork: () => deliveryEm },
        { getTier: async () => 'free' },
      );
      await push.handle({ notificationId: row.id });
      expect(translate).toHaveBeenCalledWith(row.body, {
        lang: language,
        args: {},
      });
      expect(sendEach).toHaveBeenCalledTimes(1);

      // A previously planned previous-language delivery is discarded after the native update.
      sendEach.mockClear();
      row.data = { delivery: { context: { language: 'de' } } };
      await push.handle({ notificationId: row.id });
      expect(sendEach).not.toHaveBeenCalled();
      expect(deliveryEm.nativeUpdate).toHaveBeenLastCalledWith(
        Notification,
        { id: row.id, pushLeaseToken: expect.any(String) },
        {
          status: 'cancelled',
          nextDispatchAt: null,
          pushLeaseToken: null,
          pushLeaseUntil: null,
        },
      );

      await service.updateLanguage(userId, { language });
      expect(update).toHaveBeenCalledTimes(1);
    },
  );
});
