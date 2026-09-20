// @ts-nocheck
import { jest } from '@jest/globals';

import { SendNotificationJob } from '@/worker/jobs/handlers/send-notification.job';
import { DeviceTokenService } from '@/modules/notifications/services/device-token.service';
import { FirebaseService } from '@common/firebase/firebase.service';
import { I18nService } from 'nestjs-i18n';
import { SynastryTurn } from '@/modules/synastry/entities/synastry-turn.entity';
import { SYNASTRY_TEASER_MAX } from '@/modules/synastry/constants';

describe('SendNotificationJob (FCM-only, command-bus style)', () => {
  let job: SendNotificationJob;

  let sendEach: jest.Mock;
  let messagingFn: jest.Mock;

  let findByUser: jest.Mock;
  let removeDeadTokens: jest.Mock;

  let translate: jest.Mock;

  let findOneSynastryTurn: jest.Mock;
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
    translate = jest.fn().mockReturnValue('Localized');
    findOneSynastryTurn = jest.fn();
    logger = { warn: jest.fn() };

    // DI-managed handler: Nest injects deps; handle() receives the command arg.
    // The handler still never reads the Notification/User rows — the EntityManager
    // here is used ONLY to resolve a synastry preview from `args.turnId` when present.
    job = new SendNotificationJob(
      { messaging: messagingFn } as any as FirebaseService,
      { findByUser, removeDeadTokens } as any as DeviceTokenService,
      { translate } as any as I18nService,
      { findOne: findOneSynastryTurn } as any,
      logger,
    );
  });

  it('localizes with the command lang and sends via FCM', async () => {
    findByUser.mockResolvedValue([{ token: 'tok-1' }, { token: 'tok-2' }]);
    sendEach.mockResolvedValue({
      successCount: 2,
      failureCount: 0,
      responses: [{ success: true }, { success: true }],
    });

    await job.handle(command);

    expect(translate).toHaveBeenCalledWith('hello', {
      lang: 'vi',
      args: { name: 'Test' },
    });
    expect(translate).toHaveBeenCalledWith('world', {
      lang: 'vi',
      args: { name: 'Test' },
    });
    expect(findByUser).toHaveBeenCalledWith('user-1');
    expect(sendEach).toHaveBeenCalledWith([
      {
        token: 'tok-1',
        notification: { title: 'Localized', body: 'Localized' },
      },
      {
        token: 'tok-2',
        notification: { title: 'Localized', body: 'Localized' },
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
        data: { type: 'aha-moment-ready', notificationId: 'notif-1' },
      },
    ]);
  });

  it('omits data entirely when the command carries an empty bag', async () => {
    // An empty `data: {}` on the wire must not become `data: {}` on the message.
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

  it('resolves the synastry preview from the source at send time — never carried in args', async () => {
    findByUser.mockResolvedValue([{ token: 'tok-1' }]);
    sendEach.mockResolvedValue({
      successCount: 1,
      failureCount: 0,
      responses: [{ success: true }],
    });
    const resultText =
      'A long compatibility narrative about you and your partner.';
    findOneSynastryTurn.mockResolvedValue({ resultText });

    const synastryCommand = {
      notificationId: 'notif-2',
      userId: 'user-1',
      lang: 'en',
      titleKey: 'notifications.synastry-answered.title',
      bodyKey: 'notifications.synastry-answered.body',
      args: { turnId: 'turn-1' },
    };

    await job.handle(synastryCommand);

    expect(findOneSynastryTurn).toHaveBeenCalledWith(SynastryTurn, {
      id: 'turn-1',
    });
    expect(translate).toHaveBeenCalledWith(
      'notifications.synastry-answered.body',
      {
        lang: 'en',
        args: {
          turnId: 'turn-1',
          preview: resultText.slice(0, SYNASTRY_TEASER_MAX),
        },
      },
    );
    expect(sendEach).toHaveBeenCalled();
  });

  it('terminal no-op when the synastry source row is missing — logs, acks, never sends', async () => {
    findOneSynastryTurn.mockResolvedValue(null);

    const synastryCommand = {
      notificationId: 'notif-3',
      userId: 'user-1',
      lang: 'en',
      titleKey: 'notifications.synastry-answered.title',
      bodyKey: 'notifications.synastry-answered.body',
      args: { turnId: 'turn-ghost' },
    };

    await expect(job.handle(synastryCommand)).resolves.toBeUndefined();

    expect(translate).not.toHaveBeenCalled();
    expect(findByUser).not.toHaveBeenCalled();
    expect(sendEach).not.toHaveBeenCalled();
    expect(logger.warn).toHaveBeenCalled();
  });
});
