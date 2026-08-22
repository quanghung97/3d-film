// @ts-nocheck
import { jest } from '@jest/globals';

import { AskReplyFailedJob } from '@/worker/jobs/handlers/ask-reply-failed.job';
import { NotificationType } from '@common/enums/notification-type.enum';
import { AskTurn } from '@/modules/ask/entities/ask-turn.entity';

function makeEm(turn: any, existingCount = 0) {
  const qb = {
    where: jest.fn().mockReturnThis(),
    andWhere: jest.fn().mockReturnThis(),
    limit: jest.fn().mockReturnThis(),
    getCount: jest.fn().mockResolvedValue(existingCount),
  };
  return {
    findOne: jest
      .fn()
      .mockImplementation((entity: any) =>
        entity === AskTurn ? Promise.resolve(turn) : Promise.resolve(null),
      ),
    qb: jest.fn().mockReturnValue(qb),
  };
}

describe('AskReplyFailedJob', () => {
  let notifications: any;
  let logger: any;

  beforeEach(() => {
    jest.clearAllMocks();
    notifications = { sendToUser: jest.fn().mockResolvedValue(undefined) };
    logger = { warn: jest.fn(), error: jest.fn(), debug: jest.fn() };
  });

  function build(em: any) {
    return new AskReplyFailedJob(em, notifications, logger);
  }

  it('notifies the user with the failed question preview', async () => {
    const em = makeEm({
      id: 't1',
      question: 'What does my chart say about career?',
    });
    await build(em).handle({ turnId: 't1', userId: 'u1' });

    expect(notifications.sendToUser).toHaveBeenCalledWith(
      expect.objectContaining({
        userId: 'u1',
        type: NotificationType.ASK_FAILED,
        titleKey: 'notifications.ask-failed.title',
        bodyKey: 'notifications.ask-failed.body',
        args: { preview: 'What does my chart say about career?', turnId: 't1' },
      }),
    );
  });

  it('notifies even when the turn is missing (empty preview)', async () => {
    const em = makeEm(null);
    await build(em).handle({ turnId: 'ghost', userId: 'u1' });

    expect(notifications.sendToUser).toHaveBeenCalledWith(
      expect.objectContaining({
        userId: 'u1',
        type: NotificationType.ASK_FAILED,
      }),
    );
  });

  it('a push failure is swallowed (warns, does not throw)', async () => {
    const em = makeEm({ id: 't1', question: 'q' });
    notifications.sendToUser.mockRejectedValue(new Error('fcm down'));

    await expect(
      build(em).handle({ turnId: 't1', userId: 'u1' }),
    ).resolves.toBeUndefined();
    expect(logger.warn).toHaveBeenCalled();
  });

  it('skips sending when an ask-failed notification for the turn already exists', async () => {
    const em = makeEm({ id: 't1', question: 'q' }, 1);
    await build(em).handle({ turnId: 't1', userId: 'u1' });

    expect(notifications.sendToUser).not.toHaveBeenCalled();
  });
});
