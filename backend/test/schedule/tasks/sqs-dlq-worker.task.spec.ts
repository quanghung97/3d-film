// @ts-nocheck

import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { ConfigService } from '@nestjs/config';
import { SQSClient } from '@aws-sdk/client-sqs';
import { SQS_CLIENT } from '@common/sqs/constants';

import { SqsDlqWorkerTask } from '@/common/sqs/schedules/sqs-dlq-worker.task';
import { SqsFailedJobService } from '@common/sqs/services/sqs-failed-job.service';
import { JobDispatcher } from '@common/sqs/services/job-dispatcher.service';
import { SqsQueueUrlResolver } from '@common/sqs/services/sqs-queue-url-resolver.service';
import { mockPinoLoggers } from '../../config/logger-stub';

describe('SqsDlqWorkerTask', () => {
  let task: SqsDlqWorkerTask;
  let sqsClient: jest.Mocked<SQSClient>;
  let urlResolver: jest.Mocked<SqsQueueUrlResolver>;
  let failedJobService: jest.Mocked<SqsFailedJobService>;
  let jobDispatcher: jest.Mocked<JobDispatcher>;
  let configService: jest.Mocked<ConfigService>;

  beforeEach(async () => {
    sqsClient = { send: jest.fn() } as any;
    urlResolver = { resolve: jest.fn() } as any;
    failedJobService = { record: jest.fn() } as any;
    jobDispatcher = { dispatch: jest.fn() } as any;
    configService = { get: jest.fn() } as any;

    const moduleRef = await Test.createTestingModule({
      providers: [
        SqsDlqWorkerTask,
        { provide: SQS_CLIENT, useValue: sqsClient },
        { provide: SqsQueueUrlResolver, useValue: urlResolver },
        { provide: SqsFailedJobService, useValue: failedJobService },
        { provide: JobDispatcher, useValue: jobDispatcher },
        { provide: ConfigService, useValue: configService },
        ...mockPinoLoggers('SqsDlqWorkerTask'),
      ],
    }).compile();

    task = moduleRef.get(SqsDlqWorkerTask);
  });

  it('skips when DLQ queue name is not configured', async () => {
    configService.get.mockReturnValue(undefined);

    await task.pollDlq();

    expect(sqsClient.send).not.toHaveBeenCalled();
  });

  it('resolves DLQ URL and processes messages', async () => {
    configService.get.mockReturnValue('jobs-dlq');
    urlResolver.resolve.mockResolvedValue(
      'http://sqs:4566/000000000000/jobs-dlq',
    );
    sqsClient.send.mockResolvedValue({
      Messages: [
        {
          MessageId: 'msg-1',
          ReceiptHandle: 'rh-1',
          Body: JSON.stringify({
            type: 'order.placed',
            payload: { orderId: 'ord-1' },
          }),
        },
      ],
    });
    failedJobService.record.mockResolvedValue(undefined);
    jobDispatcher.dispatch.mockResolvedValue(undefined);

    await task.pollDlq();

    expect(urlResolver.resolve).toHaveBeenCalledWith('jobs-dlq');
    expect(failedJobService.record).toHaveBeenCalled();
    expect(jobDispatcher.dispatch).toHaveBeenCalledWith(
      'order.placed',
      { orderId: 'ord-1' },
      { lane: 'normal', dlqAttempt: 1 },
    );
  });

  it('records the failure under the ORIGINAL lane queue URL, not the DLQ URL (LOW-45)', async () => {
    configService.get.mockReturnValue('jobs-dlq');
    urlResolver.resolve.mockResolvedValue(
      'http://sqs:4566/000000000000/jobs-dlq',
    );
    sqsClient.send.mockResolvedValue({
      Messages: [
        {
          MessageId: 'msg-1',
          ReceiptHandle: 'rh-1',
          Body: JSON.stringify({
            type: 'order.placed',
            payload: { orderId: 'ord-1' },
          }),
          MessageAttributes: {
            sourceQueueUrl: {
              DataType: 'String',
              StringValue: 'http://sqs:4566/000000000000/jobs-normal',
            },
          },
        },
      ],
    });
    failedJobService.record.mockResolvedValue(undefined);
    jobDispatcher.dispatch.mockResolvedValue(undefined);

    await task.pollDlq();

    expect(failedJobService.record).toHaveBeenCalledWith(
      'order.placed',
      'http://sqs:4566/000000000000/jobs-normal',
      'msg-1',
      { orderId: 'ord-1' },
      'DLQ auto-retry',
    );
  });

  it('falls back to the DLQ URL when sourceQueueUrl attribute is missing', async () => {
    configService.get.mockReturnValue('jobs-dlq');
    urlResolver.resolve.mockResolvedValue(
      'http://sqs:4566/000000000000/jobs-dlq',
    );
    sqsClient.send.mockResolvedValue({
      Messages: [
        {
          MessageId: 'msg-1',
          ReceiptHandle: 'rh-1',
          Body: JSON.stringify({
            type: 'order.placed',
            payload: { orderId: 'ord-1' },
          }),
        },
      ],
    });
    failedJobService.record.mockResolvedValue(undefined);
    jobDispatcher.dispatch.mockResolvedValue(undefined);

    await task.pollDlq();

    expect(failedJobService.record).toHaveBeenCalledWith(
      'order.placed',
      'http://sqs:4566/000000000000/jobs-dlq',
      'msg-1',
      { orderId: 'ord-1' },
      'DLQ auto-retry',
    );
  });

  it('stops re-dispatching after three DLQ redeliveries and preserves the message', async () => {
    configService.get.mockReturnValue('jobs-dlq');
    urlResolver.resolve.mockResolvedValue(
      'http://sqs:4566/000000000000/jobs-dlq',
    );
    sqsClient.send.mockResolvedValue({
      Messages: [
        {
          MessageId: 'msg-poison',
          ReceiptHandle: 'rh-poison',
          Body: JSON.stringify({
            type: 'order.placed',
            payload: { orderId: 'ord-1' },
            dlqAttempt: 3,
          }),
        },
      ],
    });

    await task.pollDlq();

    expect(jobDispatcher.dispatch).not.toHaveBeenCalled();
    expect(sqsClient.send).toHaveBeenCalledTimes(1); // receive only, no delete
  });

  it('increments the DLQ counter without passing it to the handler payload', async () => {
    configService.get.mockReturnValue('jobs-dlq');
    urlResolver.resolve.mockResolvedValue(
      'http://sqs:4566/000000000000/jobs-dlq',
    );
    sqsClient.send.mockResolvedValue({
      Messages: [
        {
          MessageId: 'msg-2',
          ReceiptHandle: 'rh-2',
          Body: JSON.stringify({
            type: 'order.placed',
            payload: { orderId: 'ord-1' },
            dlqAttempt: 2,
          }),
        },
      ],
    });

    await task.pollDlq();

    expect(jobDispatcher.dispatch).toHaveBeenCalledWith(
      'order.placed',
      { orderId: 'ord-1' },
      { lane: 'normal', dlqAttempt: 3 },
    );
  });

  it('handles poison pill messages', async () => {
    configService.get.mockReturnValue('jobs-dlq');
    urlResolver.resolve.mockResolvedValue(
      'http://sqs:4566/000000000000/jobs-dlq',
    );
    sqsClient.send.mockResolvedValue({
      Messages: [
        {
          MessageId: 'msg-bad',
          ReceiptHandle: 'rh-bad',
          Body: 'not-json',
        },
      ],
    });

    await task.pollDlq();

    // Poison pill should be deleted, not dispatched
    expect(jobDispatcher.dispatch).not.toHaveBeenCalled();
    expect(sqsClient.send).toHaveBeenCalledTimes(2); // receive + delete
  });

  it('handles empty messages result', async () => {
    configService.get.mockReturnValue('jobs-dlq');
    urlResolver.resolve.mockResolvedValue(
      'http://sqs:4566/000000000000/jobs-dlq',
    );
    sqsClient.send.mockResolvedValue({ Messages: [] });

    await task.pollDlq();

    expect(jobDispatcher.dispatch).not.toHaveBeenCalled();
  });
});
