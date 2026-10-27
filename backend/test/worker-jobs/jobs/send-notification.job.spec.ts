// @ts-nocheck
import { jest } from '@jest/globals';

import { SendNotificationJob } from '@/worker/jobs/handlers/send-notification.job';
import { DeviceTokenService } from '@/modules/notifications/services/device-token.service';
import { NotificationPreferenceService } from '@/modules/notifications/services/notification-preference.service';
import { FirebaseService } from '@common/firebase/firebase.service';
import { I18nService } from 'nestjs-i18n';
import { getSqsJobMetadata } from '@common/sqs/decorators';

describe('SendNotificationJob (FCM-only, command-bus style)', () => {
  let job: SendNotificationJob;

  let sendEach: jest.Mock;
  let messagingFn: jest.Mock;

  let findByUser: jest.Mock;
  let removeDeadTokens: jest.Mock;
  let canReceivePush: jest.Mock;

  let translate: jest.Mock;

  let logger: any;

  // The handler consumes the command directly — no Notification/User DB read.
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
          findOne: jest
            .fn()
            .mockResolvedValue({ id: 'user-1', deletionState: 'active' }),
        }),
      },
      { getTier: jest.fn().mockResolvedValue('free') },
    );
  });

  it('overrides caller recipient and never sends private previews', async () => {
    findByUser.mockResolvedValue([{ token: 'tok-1' }]);
    sendEach.mockResolvedValue({ responses: [{ success: true }] });
    translate.mockImplementation((key) =>
      key === 'push.updateAvailable.title'
        ? 'LifeLight'
        : key === 'push.updateAvailable.body'
          ? 'Open LifeLight to view your updates.'
          : 'private secret',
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
          title: 'LifeLight',
          body: 'Open LifeLight to view your updates.',
        },
        data: { recipientUserId: 'user-1' },
      },
    ]);
    expect(translate).toHaveBeenCalledWith('push.updateAvailable.body', {
      lang: 'vi',
    });
    expect(JSON.stringify(sendEach.mock.calls)).not.toContain('private secret');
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

    expect(translate).toHaveBeenCalledWith('push.updateAvailable.title', {
      lang: 'vi',
    });
    expect(translate).toHaveBeenCalledWith('push.updateAvailable.body', {
      lang: 'vi',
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

  it('delivers a sealed synastry notification without querying or previewing the reading', async () => {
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

    expect(translate).toHaveBeenCalledWith('push.updateAvailable.body', {
      lang: 'en',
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

    expect(translate).toHaveBeenCalledWith('push.updateAvailable.body', {
      lang: 'en',
    });
    expect(sendEach).toHaveBeenCalled();
  });
});
