// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { SendMessageCommand } from '@aws-sdk/client-sqs';
import { JobDispatcher } from '@common/sqs/services';
import { SqsJobRegistry } from '@common/sqs/services';
import { SqsQueueUrlResolver } from '@common/sqs/services';
import { SqsJob } from '@common/sqs/decorators';
import { SQS_CLIENT, SQS_LANE_CONFIGS } from '@common/sqs/constants';
import type { SqsLaneConfig } from '@common/sqs/interfaces';
import { mockPinoLoggers } from '../../config/logger-stub';

// ---------------------------------------------------------------------------
// Test fixtures — plain handler classes carrying @SqsJob metadata (used only
// for FIFO grouping in this spec; routing is by lane, not by @SqsJob.queue).
// ---------------------------------------------------------------------------

@SqsJob({ type: 'email', queue: 'email-queue' })
class SendEmailJob {
  async handle(): Promise<void> {}
}

@SqsJob({ type: 'billing', queue: 'billing', fifoGroupBy: ['accountId'] })
class BillingJob {
  async handle(): Promise<void> {}
}

// 3 priority lanes (the active model) by QUEUE NAME. URLs are resolved via the
// resolver mock; the `low` lane resolves to a .fifo URL to exercise the FIFO branch.
const LANES: SqsLaneConfig[] = [
  { lane: 'high', queueName: 'jobs-high' },
  { lane: 'normal', queueName: 'jobs-normal' },
  { lane: 'low', queueName: 'jobs-low.fifo' },
];

// ---------------------------------------------------------------------------
// Suite
// ---------------------------------------------------------------------------

describe('JobDispatcher', () => {
  let dispatcher: JobDispatcher;
  let registry: SqsJobRegistry;
  let sendMock: jest.Mock;
  let resolveMock: jest.Mock;

  const buildDispatcher = async (lanes: SqsLaneConfig[]) => {
    sendMock = jest.fn().mockResolvedValue({});
    resolveMock = jest
      .fn()
      .mockImplementation(async (name: string) =>
        Promise.resolve(`https://sqs.test/${name}`),
      );

    const moduleRef = await Test.createTestingModule({
      providers: [
        JobDispatcher,
        SqsJobRegistry,
        { provide: SQS_CLIENT, useValue: { send: sendMock } },
        { provide: SQS_LANE_CONFIGS, useValue: lanes },
        {
          provide: SqsQueueUrlResolver,
          useValue: { resolve: resolveMock },
        },
        ...mockPinoLoggers('JobDispatcher', 'SqsJobRegistry'),
      ],
    }).compile();

    dispatcher = moduleRef.get(JobDispatcher);
    registry = moduleRef.get(SqsJobRegistry);
    registry.register('email', new SendEmailJob());
    registry.register('billing', new BillingJob());
  };

  beforeEach(() => buildDispatcher(LANES));

  describe('dispatch — lane routing', () => {
    it('routes to the high lane when lane:"high" is given (resolves URL by name)', async () => {
      await dispatcher.dispatch(
        'email',
        { to: 'a@test.com' },
        { lane: 'high' },
      );
      expect(resolveMock).toHaveBeenCalledWith('jobs-high');
      const cmd = sendMock.mock.calls[0][0] as SendMessageCommand;
      expect(cmd.input.QueueUrl).toBe('https://sqs.test/jobs-high');
    });

    it('defaults to the normal lane when no lane is given', async () => {
      await dispatcher.dispatch('email', { to: 'b@test.com' });
      expect(resolveMock).toHaveBeenCalledWith('jobs-normal');
      const cmd = sendMock.mock.calls[0][0] as SendMessageCommand;
      expect(cmd.input.QueueUrl).toBe('https://sqs.test/jobs-normal');
    });

    it('falls back to normal when an unknown lane is given (no throw, QoS degrade)', async () => {
      await dispatcher.dispatch(
        'email',
        { to: 'c@test.com' },
        { lane: 'urgent' as any },
      );
      expect(resolveMock).toHaveBeenCalledWith('jobs-normal');
      const cmd = sendMock.mock.calls[0][0] as SendMessageCommand;
      expect(cmd.input.QueueUrl).toBe('https://sqs.test/jobs-normal');
    });

    it('sends { type, payload } as the message body', async () => {
      await dispatcher.dispatch('email', { to: 'd@test.com' }, { lane: 'low' });
      const cmd = sendMock.mock.calls[0][0] as SendMessageCommand;
      expect(cmd.input.MessageBody).toBe(
        JSON.stringify({ type: 'email', payload: { to: 'd@test.com' } }),
      );
    });

    it('carries the DLQ attempt in the envelope, not the handler payload', async () => {
      await dispatcher.dispatch(
        'email',
        { to: 'e@test.com' },
        { lane: 'normal', dlqAttempt: 2 },
      );
      const cmd = sendMock.mock.calls[0][0] as SendMessageCommand;
      expect(JSON.parse(cmd.input.MessageBody!)).toEqual({
        type: 'email',
        payload: { to: 'e@test.com' },
        dlqAttempt: 2,
      });
    });

    it('stamps sourceQueueUrl as a message attribute (LOW-45)', async () => {
      await dispatcher.dispatch(
        'email',
        { to: 'e@test.com' },
        { lane: 'high' },
      );
      const cmd = sendMock.mock.calls[0][0] as SendMessageCommand;
      expect(cmd.input.MessageAttributes?.sourceQueueUrl).toEqual({
        DataType: 'String',
        StringValue: 'https://sqs.test/jobs-high',
      });
    });

    it('throws when the normal lane (fallback) is not configured', async () => {
      await buildDispatcher([{ lane: 'high', queueName: 'jobs-high' }]);
      await expect(dispatcher.dispatch('email', {})).rejects.toThrow(/normal/i);
    });
  });

  describe('dispatch — delaySeconds', () => {
    it('clamps delaySeconds above 900 to 900', async () => {
      await dispatcher.dispatch('email', {}, { delaySeconds: 5000 });
      expect(
        (sendMock.mock.calls[0][0] as SendMessageCommand).input.DelaySeconds,
      ).toBe(900);
    });

    it('omits DelaySeconds when negative (clamped to 0)', async () => {
      await dispatcher.dispatch('email', {}, { delaySeconds: -10 });
      expect(
        (sendMock.mock.calls[0][0] as SendMessageCommand).input.DelaySeconds,
      ).toBeUndefined();
    });

    it('omits DelaySeconds when 0 / not given', async () => {
      await dispatcher.dispatch('email', {});
      expect(
        (sendMock.mock.calls[0][0] as SendMessageCommand).input.DelaySeconds,
      ).toBeUndefined();
    });
  });

  describe('dispatch — FIFO (when the resolved lane URL is .fifo)', () => {
    it('sets MessageGroupId + MessageDeduplicationId and drops delaySeconds', async () => {
      const warn = jest
        .spyOn(dispatcher['logger'], 'warn')
        .mockImplementation(() => undefined);

      await dispatcher.dispatch(
        'billing',
        { accountId: 'acct-1' },
        { lane: 'low', delaySeconds: 30 },
      );

      const cmd = sendMock.mock.calls[0][0] as SendMessageCommand;
      expect(cmd.input.QueueUrl).toBe('https://sqs.test/jobs-low.fifo');
      expect(cmd.input.MessageGroupId).toBe('billing:accountId="acct-1"');
      expect(cmd.input.MessageDeduplicationId).toHaveLength(64);
      expect(cmd.input.DelaySeconds).toBeUndefined();
      expect(warn).toHaveBeenCalledWith(expect.stringContaining('FIFO'));
    });

    it('does not set FIFO fields on a standard (non-.fifo) lane', async () => {
      await dispatcher.dispatch('email', {}, { lane: 'high' });
      const cmd = sendMock.mock.calls[0][0] as SendMessageCommand;
      expect(cmd.input.MessageGroupId).toBeUndefined();
      expect(cmd.input.MessageDeduplicationId).toBeUndefined();
    });
  });

  describe('admin retry path (no registered handler in this process)', () => {
    it('routes by lane regardless of whether a handler is registered', async () => {
      // 'notification' has no handler registered here — still routes by lane.
      await dispatcher.dispatch('notification', { notificationId: 'n-1' });
      const cmd = sendMock.mock.calls[0][0] as SendMessageCommand;
      expect(cmd.input.QueueUrl).toBe('https://sqs.test/jobs-normal');
      expect(cmd.input.MessageBody).toBe(
        JSON.stringify({
          type: 'notification',
          payload: { notificationId: 'n-1' },
        }),
      );
    });
  });
});
