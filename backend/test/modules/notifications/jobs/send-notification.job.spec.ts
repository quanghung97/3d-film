// @ts-nocheck
import { jest } from '@jest/globals';

import { SendNotificationJob } from '@/modules/notifications/jobs/send-notification.job';
import { DeviceTokenService } from '@/modules/notifications/services/device-token.service';
import { FirebaseService } from '@common/firebase/firebase.service';
import { I18nService } from 'nestjs-i18n';

describe('SendNotificationJob (FCM-only, command-bus style)', () => {
  let job: SendNotificationJob;

  let sendEach: jest.Mock;
  let messagingFn: jest.Mock;

  let findByUser: jest.Mock;
  let removeDeadTokens: jest.Mock;

  let translate: jest.Mock;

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

    // DI-managed handler: Nest injects deps; handle() receives the command arg.
    // No EntityManager — the handler never touches the notification/user rows.
    job = new SendNotificationJob(
      { messaging: messagingFn } as any as FirebaseService,
      { findByUser, removeDeadTokens } as any as DeviceTokenService,
      { translate } as any as I18nService,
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
});
