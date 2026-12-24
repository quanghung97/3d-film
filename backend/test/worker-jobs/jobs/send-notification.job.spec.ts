// @ts-nocheck
import { jest } from '@jest/globals';

import { SendNotificationJob } from '@/worker/jobs/handlers/send-notification.job';
import { DeviceTokenService } from '@/modules/notifications/services/device-token.service';
import { NotificationPreferenceService } from '@/modules/notifications/services/notification-preference.service';
import { FirebaseService } from '@common/firebase/firebase.service';
import { I18nService } from 'nestjs-i18n';
import { getSqsJobMetadata } from '@common/sqs/decorators';
import { Notification } from '@/modules/notifications/entities/notification.entity';
import { User } from '@/modules/users/entities/user.entity';
import { NotificationType } from '@common/enums';

describe('SendNotificationJob (FCM-only, command-bus style)', () => {
  let job: SendNotificationJob;

  let sendEach: jest.Mock;
  let messagingFn: jest.Mock;

  let findByUser: jest.Mock;
  let removeDeadTokens: jest.Mock;
  let canReceivePush: jest.Mock;

  let translate: jest.Mock;

  let logger: any;

  // Legacy producers persisted the feed row before publishing the full command.
  const command = {
    notificationId: 'notif-1',
    userId: 'user-1',
    lang: 'vi',
    titleKey: 'hello',
    bodyKey: 'world',
    args: { name: 'Test' },
  };

  beforeEach(() => {
    sendEach = jest.fn();
    messagingFn = jest.fn().mockReturnValue({ sendEach });
    findByUser = jest.fn();
    removeDeadTokens = jest.fn();
    canReceivePush = jest.fn().mockResolvedValue(true);
    translate = jest.fn().mockReturnValue('Localized');
    logger = { warn: jest.fn() };

    // DI-managed handler: Nest injects deps; handle() receives the command arg.
    job = new SendNotificationJob(
      { messaging: messagingFn } as any as FirebaseService,
      { findByUser, removeDeadTokens } as any as DeviceTokenService,
      { canReceivePush } as any as NotificationPreferenceService,
      { translate } as any as I18nService,
      logger,
      {
        fork: () => ({
          findOne: jest.fn(async (entity, where) =>
            entity === Notification
              ? {
                  id: where.id,
                  userId: 'user-1',
                  status: 'sent',
                  type: NotificationType.VEDIC_TIP,
                }
              : entity === User
                ? { id: 'user-1', deletionState: 'active' }
                : null,
          ),
          nativeUpdate: jest.fn().mockResolvedValue(1),
        }),
      },
      { getTier: jest.fn().mockResolvedValue('free') },
    );
  });

  it('shows the full approved preview while overriding caller recipient and keeping content out of data', async () => {
    findByUser.mockResolvedValue([{ token: 'tok-1' }]);
    sendEach.mockResolvedValue({ responses: [{ success: true }] });
    translate.mockImplementation((key, options) =>
      key === command.titleKey ? 'Your answer' : options.args?.preview,
    );
    await job.handle({
      ...command,
      args: { preview: 'private secret' },
      data: { recipientUserId: 'attacker', preview: 'private secret' },
    });
    expect(sendEach).toHaveBeenCalledWith([
      {
        token: 'tok-1',
        notification: {
          title: 'Your answer',
          body: 'private secret',
        },
        data: { recipientUserId: 'user-1' },
      },
    ]);
    expect(translate).toHaveBeenCalledWith(command.bodyKey, {
      lang: 'vi',
      args: { preview: 'private secret' },
    });
    expect(JSON.stringify(sendEach.mock.calls[0][0][0].data)).not.toContain(
      'private secret',
    );
  });

  it('declares a notification payload schema that preserves optional push fields', () => {
    const schema = getSqsJobMetadata(SendNotificationJob).payloadSchema;
    const commandWithData = {
      ...command,
      data: { type: 'custom', notificationId: 'notif-1' },
    };

    expect(schema.safeParse(commandWithData)).toEqual({
      success: true,
      data: commandWithData,
    });
    expect(schema.safeParse({ ...command, userId: 42 })).toMatchObject({
      success: false,
    });
  });

  it('localizes with the command lang and sends via FCM', async () => {
    findByUser.mockResolvedValue([{ token: 'tok-1' }, { token: 'tok-2' }]);
    sendEach.mockResolvedValue({
      successCount: 2,
      failureCount: 0,
      responses: [{ success: true }, { success: true }],
    });

    await job.handle(command);

    expect(translate).toHaveBeenCalledWith(command.titleKey, {
      lang: 'vi',
      args: command.args,
    });
    expect(translate).toHaveBeenCalledWith(command.bodyKey, {
      lang: 'vi',
      args: command.args,
    });
    expect(findByUser).toHaveBeenCalledWith('user-1');
    expect(sendEach).toHaveBeenCalledWith([
      {
        token: 'tok-1',
        notification: { title: 'Localized', body: 'Localized' },
        data: { recipientUserId: 'user-1' },
      },
      {
        token: 'tok-2',
        notification: { title: 'Localized', body: 'Localized' },
        data: { recipientUserId: 'user-1' },
      },
    ]);
  });

  it.each(['vi', 'en'])(
    'interpolates the full legacy command preview in its locale (%s)',
    async (lang) => {
      findByUser.mockResolvedValue([{ token: 'tok-1' }]);
      sendEach.mockResolvedValue({ responses: [{ success: true }] });
      translate.mockImplementation(
        (key, options) =>
          `${options.lang}:${key}:${options.args?.name ?? 'missing'}`,
      );
      await job.handle({ ...command, lang });
      expect(sendEach.mock.calls[0][0][0].notification).toEqual({
        title: `${lang}:hello:Test`,
        body: `${lang}:world:Test`,
      });
      expect(sendEach.mock.calls[0][0][0].data).toEqual({
        recipientUserId: 'user-1',
      });
    },
  );

  it('attaches the data payload so a tapped push can be routed', async () => {
    findByUser.mockResolvedValue([{ token: 'tok-1' }]);
    sendEach.mockResolvedValue({
      successCount: 1,
      failureCount: 0,
      responses: [{ success: true }],
    });

    await job.handle({
      ...command,
      data: { type: 'aha-moment-ready', notificationId: 'notif-1' },
    });

    expect(sendEach).toHaveBeenCalledWith([
      {
        token: 'tok-1',
        notification: { title: 'Localized', body: 'Localized' },
        data: {
          type: 'aha-moment-ready',
          notificationId: 'notif-1',
          recipientUserId: 'user-1',
        },
      },
    ]);
  });

  it('includes the trusted recipient when routing data is empty', async () => {
    findByUser.mockResolvedValue([{ token: 'tok-1' }]);
    sendEach.mockResolvedValue({
      successCount: 1,
      failureCount: 0,
      responses: [{ success: true }],
    });

    await job.handle({ ...command, data: {} });

    expect(sendEach).toHaveBeenCalledWith([
      {
        token: 'tok-1',
        notification: { title: 'Localized', body: 'Localized' },
        data: { recipientUserId: 'user-1' },
      },
    ]);
  });

  it('prunes dead tokens based on FCM responses', async () => {
    findByUser.mockResolvedValue([{ token: 'alive' }, { token: 'dead' }]);
    sendEach.mockResolvedValue({
      successCount: 1,
      failureCount: 1,
      responses: [
        { success: true },
        {
          success: false,
          error: { code: 'messaging/registration-token-not-registered' },
        },
      ],
    });

    await job.handle(command);

    expect(removeDeadTokens).toHaveBeenCalledWith(['dead']);
  });

  it('rethrows transient FCM errors for SQS retry', async () => {
    findByUser.mockResolvedValue([{ token: 'tok-1' }]);
    sendEach.mockRejectedValue(new Error('FCM network timeout'));

    await expect(job.handle(command)).rejects.toThrow('FCM network timeout');
  });

  it('returns early when no device tokens exist (no FCM call)', async () => {
    findByUser.mockResolvedValue([]); // no tokens

    await job.handle(command);

    expect(sendEach).not.toHaveBeenCalled();
    expect(removeDeadTokens).not.toHaveBeenCalled();
  });

  it('does not send FCM when the account has disabled push notifications', async () => {
    canReceivePush.mockResolvedValue(false);

    await job.handle(command);

    expect(canReceivePush).toHaveBeenCalledWith('user-1');
    expect(findByUser).not.toHaveBeenCalled();
    expect(sendEach).not.toHaveBeenCalled();
  });

  it.each(['synastry-answered', 'synastry-failed'])(
    'delivers %s even when the account has disabled ordinary push',
    async (type) => {
      canReceivePush.mockResolvedValue(false);
      findByUser.mockResolvedValue([{ token: 'tok-1' }]);
      sendEach.mockResolvedValue({ responses: [{ success: true }] });

      await job.handle({
        ...command,
        data: { type, notificationId: 'notif-1', turnId: 'turn-1' },
      });

      expect(sendEach).toHaveBeenCalledTimes(1);
      expect(sendEach).toHaveBeenCalledWith([
        {
          token: 'tok-1',
          notification: { title: 'Localized', body: 'Localized' },
          data: {
            type,
            notificationId: 'notif-1',
            turnId: 'turn-1',
            recipientUserId: 'user-1',
          },
        },
      ]);
    },
    10_000,
  );

  it('delivers a sealed synastry notification using its full saved template without querying the reading', async () => {
    findByUser.mockResolvedValue([{ token: 'tok-1' }]);
    sendEach.mockResolvedValue({
      successCount: 1,
      failureCount: 0,
      responses: [{ success: true }],
    });
    const synastryCommand = {
      notificationId: 'notif-2',
      userId: 'user-1',
      lang: 'en',
      titleKey: 'notifications.synastry-answered.title',
      bodyKey: 'notifications.synastry-answered.body',
      args: { turnId: 'turn-1' },
      data: {
        type: 'synastry-answered',
        notificationId: 'notif-2',
        turnId: 'turn-1',
      },
    };

    await job.handle(synastryCommand);

    expect(translate).toHaveBeenCalledWith(synastryCommand.bodyKey, {
      lang: 'en',
      args: synastryCommand.args,
    });
    expect(sendEach).toHaveBeenCalledWith([
      {
        token: 'tok-1',
        notification: { title: 'Localized', body: 'Localized' },
        data: { ...synastryCommand.data, recipientUserId: 'user-1' },
      },
    ]);
  });

  it('delivers a refunded synastry notification without needing the turn row', async () => {
    findByUser.mockResolvedValue([{ token: 'tok-1' }]);
    sendEach.mockResolvedValue({ responses: [{ success: true }] });
    const synastryCommand = {
      notificationId: 'notif-3',
      userId: 'user-1',
      lang: 'en',
      titleKey: 'notifications.synastry-failed.title',
      bodyKey: 'notifications.synastry-failed.body',
      args: { turnId: 'turn-ghost' },
    };

    await expect(job.handle(synastryCommand)).resolves.toBeUndefined();

    expect(translate).toHaveBeenCalledWith(synastryCommand.bodyKey, {
      lang: 'en',
      args: synastryCommand.args,
    });
    expect(sendEach).toHaveBeenCalled();
  });
});
