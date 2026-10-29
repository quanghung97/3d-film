// @ts-nocheck
import { jest } from '@jest/globals';

import { SynastryReplyFailedJob } from '@/worker/jobs/handlers/synastry-reply-failed.job';
import { NotificationType } from '@common/enums/notification-type.enum';

function makeQb(count: number) {
  return {
    where: jest.fn().mockReturnThis(),
    andWhere: jest.fn().mockReturnThis(),
    limit: jest.fn().mockReturnThis(),
    getCount: jest.fn().mockResolvedValue(count),
  };
}

describe('SynastryReplyFailedJob', () => {
  let notifications: any;
  let logger: any;
  let em: any;

  beforeEach(() => {
    jest.clearAllMocks();
    notifications = { sendToUser: jest.fn().mockResolvedValue(undefined) };
    logger = { warn: jest.fn(), debug: jest.fn(), error: jest.fn() };
  });

  function build() {
    return new SynastryReplyFailedJob(em, notifications, logger);
  }

  it('notifies with turnId only — no narrative content in the SQS-carried args', async () => {
    em = { qb: jest.fn().mockReturnValue(makeQb(0)), findOne: jest.fn() };

    await build().handle({ turnId: 't1', userId: 'u1' });

    expect(notifications.sendToUser).toHaveBeenCalledWith(
      expect.objectContaining({
        userId: 'u1',
        type: NotificationType.SYNASTRY_FAILED,
        args: { turnId: 't1' },
      }),
    );
    // The narrative lives only in synastry_turns.result_text (encrypted) —
    // this job must not read it, so it never leaks into the durable payload.
    expect(em.findOne).not.toHaveBeenCalled();
  });

  it.each([
    [true, 'notifications.synastry-failed.body'],
    [false, 'notifications.synastry-failed.body-no-refund'],
    [undefined, 'notifications.synastry-failed.body-no-refund'],
  ])(
    'selects truthful copy for refundApplied=%s',
    async (refundApplied, bodyKey) => {
      em = { qb: jest.fn().mockReturnValue(makeQb(0)), findOne: jest.fn() };
      await build().handle({ turnId: 't1', userId: 'u1', refundApplied });
      expect(notifications.sendToUser).toHaveBeenCalledWith(
        expect.objectContaining({ bodyKey }),
      );
    },
  );

  it('skips when a SYNASTRY_FAILED notification for this turn already exists (dedup)', async () => {
    em = { qb: jest.fn().mockReturnValue(makeQb(1)), findOne: jest.fn() };

    await build().handle({ turnId: 't1', userId: 'u1' });

    expect(notifications.sendToUser).not.toHaveBeenCalled();
    expect(logger.debug).toHaveBeenCalled();
  });
});
