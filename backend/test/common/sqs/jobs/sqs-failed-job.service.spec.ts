// @ts-nocheck
import { jest } from '@jest/globals';
import { EntityManager } from '@mikro-orm/postgresql';
import { SqsFailedJobService } from '@common/sqs/services';
import { WorkerFailedJob } from '@common/sqs/entities';
import { pinoLoggerStub } from '../../../config/logger-stub';

describe('SqsFailedJobService', () => {
  let qb: {
    insert: jest.Mock;
    onConflict: jest.Mock;
    ignore: jest.Mock;
    execute: jest.Mock;
  };
  let createQueryBuilder: jest.Mock;
  let em: EntityManager;
  let service: SqsFailedJobService;

  beforeEach(() => {
    // Chainable query-builder stub returning itself until execute().
    qb = {
      insert: jest.fn(() => qb),
      onConflict: jest.fn(() => qb),
      ignore: jest.fn(() => qb),
      execute: jest.fn().mockResolvedValue(undefined),
    };
    createQueryBuilder = jest.fn(() => qb);
    em = { createQueryBuilder } as unknown as EntityManager;
    service = new SqsFailedJobService(pinoLoggerStub(), em);
  });

  it('inserts with ON CONFLICT (queueUrl, messageId) DO NOTHING', async () => {
    await service.record(
      'notification',
      'http://q/notifications',
      'msg-1',
      { notificationId: 'n1' },
      'boom',
    );

    expect(createQueryBuilder).toHaveBeenCalledWith(WorkerFailedJob);
    expect(qb.insert).toHaveBeenCalledWith(
      expect.objectContaining({
        type: 'notification',
        queueUrl: 'http://q/notifications',
        messageId: 'msg-1',
        payload: { notificationId: 'n1' },
        error: 'boom',
      }),
    );
    expect(qb.onConflict).toHaveBeenCalledWith(['queueUrl', 'messageId']);
    expect(qb.ignore).toHaveBeenCalled();
    expect(qb.execute).toHaveBeenCalled();
  });

  it('truncates the error message to 2000 chars', async () => {
    await service.record('t', 'q', 'm', {}, 'x'.repeat(5000));

    const inserted = qb.insert.mock.calls[0][0];
    expect(inserted.error).toHaveLength(2000);
  });
});
