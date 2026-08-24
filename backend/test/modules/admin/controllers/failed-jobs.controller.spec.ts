// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';
import { NotFoundException } from '@nestjs/common';

import { FailedJobsController } from '@/modules/admin/jobs/failed-jobs.controller';
import { JobDispatcher } from '@common/sqs/services';
import { WorkerFailedJob } from '@common/sqs/entities';
import { mockPinoLoggers } from '../../../config/logger-stub';

// Skipped: the FailedJobsController is disabled (not registered in AdminModule)
// because there is no admin management/guard yet. Re-enable both when admin
// auth is in place.
describe.skip('FailedJobsController', () => {
  let controller: FailedJobsController;
  let findOne: jest.Mock;
  let find: jest.Mock;
  let findAndCount: jest.Mock;
  let count: jest.Mock;
  let flush: jest.Mock;
  let dispatch: jest.Mock;

  beforeEach(async () => {
    findOne = jest.fn();
    find = jest.fn();
    findAndCount = jest.fn();
    count = jest.fn().mockResolvedValue(0);
    flush = jest.fn().mockResolvedValue(undefined);
    dispatch = jest.fn().mockResolvedValue(undefined);

    const moduleRef = await Test.createTestingModule({
      controllers: [FailedJobsController],
      providers: [
        {
          provide: EntityManager,
          useValue: { findOne, find, findAndCount, count, flush },
        },
        {
          provide: JobDispatcher,
          useValue: { dispatch },
        },
        ...mockPinoLoggers('FailedJobsController'),
      ],
    }).compile();

    controller = moduleRef.get(FailedJobsController);
  });

  describe('list', () => {
    it('returns paginated failed jobs', async () => {
      const rows = [
        { id: 'j1', type: 'notification', payload: { notificationId: 'n1' } },
      ] as WorkerFailedJob[];
      findAndCount.mockResolvedValue([rows, 1]);

      const result = await controller.list({ page: 1, limit: 20 });

      expect(findAndCount).toHaveBeenCalledWith(
        WorkerFailedJob,
        {},
        expect.objectContaining({ orderBy: { failedAt: 'DESC' } }),
      );
      expect(result.data).toHaveLength(1);
      expect(result.meta.total).toBe(1);
    });
  });

  describe('retry', () => {
    it('re-dispatches stored type+payload via JobDispatcher.dispatch and sets retriedAt', async () => {
      const job = {
        id: 'j1',
        type: 'notification',
        payload: { notificationId: 'n1' },
        retriedAt: null,
      } as WorkerFailedJob;
      findOne.mockResolvedValue(job);

      await controller.retry('j1');

      expect(dispatch).toHaveBeenCalledWith(
        'notification',
        {
          notificationId: 'n1',
        },
        { lane: 'normal' },
      );
      expect(job.retriedAt).toBeInstanceOf(Date);
      expect(flush).toHaveBeenCalled();
    });

    it('throws NotFoundException when job not found', async () => {
      findOne.mockResolvedValue(null);

      await expect(controller.retry('not-exist')).rejects.toThrow(
        NotFoundException,
      );
      expect(dispatch).not.toHaveBeenCalled();
    });
  });

  describe('retryAll', () => {
    it('re-dispatches all un-retried jobs and returns count', async () => {
      const jobs = [
        {
          id: 'j1',
          type: 'notification',
          payload: { notificationId: 'n1' },
          retriedAt: null,
        },
        {
          id: 'j2',
          type: 'notification',
          payload: { notificationId: 'n2' },
          retriedAt: null,
        },
      ] as WorkerFailedJob[];
      find.mockResolvedValue(jobs);
      count.mockResolvedValue(0);

      const result = await controller.retryAll();

      expect(dispatch).toHaveBeenCalledTimes(2);
      expect(dispatch).toHaveBeenCalledWith(
        'notification',
        {
          notificationId: 'n1',
        },
        { lane: 'normal' },
      );
      expect(dispatch).toHaveBeenCalledWith(
        'notification',
        {
          notificationId: 'n2',
        },
        { lane: 'normal' },
      );
      expect(jobs[0].retriedAt).toBeInstanceOf(Date);
      expect(jobs[1].retriedAt).toBeInstanceOf(Date);
      expect(flush).toHaveBeenCalled();
      // Bounded batch: find called with a limit + oldest-first order.
      expect(find).toHaveBeenCalledWith(
        WorkerFailedJob,
        { retriedAt: null },
        expect.objectContaining({ orderBy: { failedAt: 'ASC' } }),
      );
      expect(result).toEqual({ retried: 2, remaining: 0 });
    });

    it('continues on dispatch error and counts successful retries', async () => {
      const jobs = [
        {
          id: 'j1',
          type: 'notification',
          payload: { notificationId: 'n1' },
          retriedAt: null,
        },
        {
          id: 'j2',
          type: 'notification',
          payload: { notificationId: 'n2' },
          retriedAt: null,
        },
      ] as WorkerFailedJob[];
      find.mockResolvedValue(jobs);
      count.mockResolvedValue(1); // the failed one is still un-retried
      dispatch
        .mockResolvedValueOnce(undefined)
        .mockRejectedValueOnce(new Error('SQS error'));

      const result = await controller.retryAll();

      expect(result).toEqual({ retried: 1, remaining: 1 });
    });
  });
});
