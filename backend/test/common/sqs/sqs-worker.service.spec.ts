// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import {
  SQSClient,
  ReceiveMessageCommand,
  GetQueueUrlCommand,
  DeleteMessageCommand,
  ChangeMessageVisibilityCommand,
  Message,
} from '@aws-sdk/client-sqs';
import { EntityManager } from '@mikro-orm/postgresql';
import { SqsWorkerService } from '@common/sqs/services';
import { SqsJobRegistry } from '@common/sqs/services';
import { SqsQueueUrlResolver } from '@common/sqs/services';
import { SQS_CLIENT, SQS_LANE_CONFIGS } from '@common/sqs/constants';
import { SqsJob } from '@common/sqs/decorators';
import { JobLockBusyError } from '@common/sqs/helpers';
import type { SqsJobHandler, SqsLaneConfig } from '@common/sqs/interfaces';
import { SqsFailedJobService } from '@common/sqs/services';
import { pinoLoggerStub, mockPinoLoggers } from '../../config/logger-stub';

const LANE: SqsLaneConfig = { lane: 'normal', queueName: 'jobs-normal' };
const LANE_HIGH: SqsLaneConfig = { lane: 'high', queueName: 'jobs-high' };
const LANE_LOW: SqsLaneConfig = { lane: 'low', queueName: 'jobs-low' };

// URL a queue NAME resolves to (mirrors LocalStack shape; the exact prefix is
// irrelevant — the worker must resolve the NAME via GetQueueUrl, never paste it).
const urlFor = (name: string) =>
  `http://sqs.localhost:4566/000000000000/${name}`;

function makeMessage(overrides = {}): any {
  return {
    MessageId: 'msg-1',
    ReceiptHandle: 'receipt-1',
    Body: JSON.stringify({ type: 'test', payload: { key: 'val' } }),
    Attributes: { ApproximateReceiveCount: '1' },
    ...overrides,
  };
}

function deferred<T = void>() {
  let resolve: (value: T) => void;
  const promise = new Promise<T>((r) => {
    resolve = r;
  });
  return { promise, resolve: resolve! };
}

// sendMock that answers GetQueueUrl by name, and passthrough for everything else.
const sqsSendFor = (perCommand) => {
  const fallback = {
    // ReceiveMessage default
    Messages: [],
  };
  return jest.fn(async (cmd) => {
    if (cmd instanceof GetQueueUrlCommand) {
      return { QueueUrl: urlFor(cmd.input.QueueName) };
    }
    if (perCommand) return perCommand(cmd);
    return fallback;
  });
};

@SqsJob({ type: 'test', queue: 'test', tries: 3, backoff: 30 })
class SuccessJob implements SqsJobHandler {
  async handle(payload: Record<string, unknown>): Promise<void> {}
}

@SqsJob({ type: 'test-fail', queue: 'test-fail', tries: 3, backoff: 30 })
class FailJob implements SqsJobHandler {
  async handle(_payload: Record<string, unknown>): Promise<void> {
    throw new Error('transient failure');
  }
}

describe('SqsWorkerService', () => {
  let sendMock: jest.Mock;
  let registry: SqsJobRegistry;
  let recordMock: jest.Mock;
  let emMock: any;

  const createWorker = async (
    lanes: SqsLaneConfig[],
    withFailedJobService = false,
  ) => {
    sendMock = sqsSendFor(undefined);
    recordMock = jest.fn().mockResolvedValue(undefined);
    emMock = { fork: jest.fn().mockReturnThis() };

    const providers: any[] = [
      SqsWorkerService,
      { provide: SQS_CLIENT, useValue: { send: sendMock } },
      { provide: SQS_LANE_CONFIGS, useValue: lanes },
      { provide: SqsQueueUrlResolver, useClass: SqsQueueUrlResolver },
      { provide: SqsJobRegistry, useValue: registry },
      { provide: EntityManager, useValue: emMock },
      ...mockPinoLoggers('SqsWorkerService', 'SqsQueueUrlResolver'),
    ];

    if (withFailedJobService) {
      providers.push({
        provide: SqsFailedJobService,
        useValue: { record: recordMock },
      });
    }

    const moduleRef = await Test.createTestingModule({
      providers,
    }).compile();

    return moduleRef.get(SqsWorkerService);
  };

  beforeEach(() => {
    registry = new SqsJobRegistry(pinoLoggerStub());
    registry.register('test', new SuccessJob());
    registry.register('test-fail', new FailJob());
  });

  it('aborts the handler signal before a timed-out job returns to retry', async () => {
    const worker = await createWorker([LANE]);
    let signal: AbortSignal | undefined;
    const handler = {
      handle: jest.fn((_payload, context) => {
        signal = context.signal;
        return new Promise(() => {});
      }),
    };
    await expect(
      worker['runHandler'](handler, {}, { timeout: 0.001 }),
    ).rejects.toThrow('timeout');
    expect(signal?.aborted).toBe(true);
  });

  describe('processOne — lock contention', () => {
    @SqsJob({ type: 'lease-busy', tries: 3, backoff: [30, 60] })
    class BusyJob {
      constructor(readonly handle: jest.Mock) {}
    }

    let worker: SqsWorkerService;
    let handle: jest.Mock;

    const processBusyJob = (receiveCount = '1') =>
      worker.processOne(
        LANE,
        makeMessage({
          Body: JSON.stringify({ type: 'lease-busy', payload: {} }),
          Attributes: { ApproximateReceiveCount: receiveCount },
        }),
      );
    const visibilityChanges = () =>
      sendMock.mock.calls.filter(
        ([cmd]) => cmd instanceof ChangeMessageVisibilityCommand,
      );
    const deletes = () =>
      sendMock.mock.calls.filter(
        ([cmd]) => cmd instanceof DeleteMessageCommand,
      );

    beforeEach(async () => {
      jest.useFakeTimers();
      worker = await createWorker([LANE], true);
      handle = jest.fn();
      registry.register('lease-busy', new BusyJob(handle));
    });

    afterEach(() => {
      jest.useRealTimers();
    });

    it.each(['1', '3'])(
      'waits for a busy lease under the same receipt on receive %s, then acknowledges the job',
      async (receiveCount) => {
        handle
          .mockRejectedValueOnce(new JobLockBusyError('turn:1', 61))
          .mockResolvedValue(undefined);
        const processing = processBusyJob(receiveCount);
        await jest.advanceTimersByTimeAsync(60_000);

        expect(handle).toHaveBeenCalledTimes(1);
        expect(visibilityChanges()).toHaveLength(3);
        expect(visibilityChanges().at(-1)[0].input).toMatchObject({
          ReceiptHandle: 'receipt-1',
          VisibilityTimeout: 60,
        });
        expect(deletes()).toHaveLength(0);

        await jest.advanceTimersByTimeAsync(1_000);
        await expect(processing).resolves.toEqual({
          action: 'delete',
          receiptHandle: 'receipt-1',
        });
        expect(handle).toHaveBeenCalledTimes(2);
        expect(emMock.fork).toHaveBeenCalledTimes(2);
        expect(recordMock).not.toHaveBeenCalled();
        expect(deletes()).toHaveLength(1);
      },
    );

    it('records a persistent busy lock when the final receive exhausts its wait budget', async () => {
      const error = new JobLockBusyError('turn:1', 90);
      handle.mockRejectedValue(error);
      const processing = processBusyJob('3');
      await jest.advanceTimersByTimeAsync(180_000);

      await expect(processing).resolves.toEqual({ action: 'keep' });
      expect(handle).toHaveBeenCalledTimes(3);
      expect(recordMock).toHaveBeenCalledTimes(1);
      expect(recordMock).toHaveBeenCalledWith(
        'lease-busy',
        urlFor('jobs-normal'),
        'msg-1',
        {},
        error.message,
      );
      expect(deletes()).toHaveLength(0);
    });

    it('retries real handler errors using the original receive count after a busy lock', async () => {
      handle
        .mockRejectedValueOnce(new JobLockBusyError('turn:1', 10))
        .mockRejectedValueOnce(new Error('handler failed'));
      const processing = processBusyJob();
      await jest.advanceTimersByTimeAsync(10_000);

      await expect(processing).resolves.toEqual({ action: 'keep' });
      expect(handle).toHaveBeenCalledTimes(2);
      expect(visibilityChanges().at(-1)[0].input.VisibilityTimeout).toBe(30);
      expect(recordMock).not.toHaveBeenCalled();
      expect(deletes()).toHaveLength(0);
    });

    it('stops waiting for a busy lease on shutdown without starting the handler again', async () => {
      handle.mockRejectedValue(new JobLockBusyError('turn:1', 90));
      const processing = processBusyJob();
      await jest.advanceTimersByTimeAsync(0);
      expect(handle).toHaveBeenCalledTimes(1);
      expect(visibilityChanges()).toHaveLength(0);

      await worker.onModuleDestroy();
      await expect(processing).resolves.toEqual({ action: 'keep' });
      expect(handle).toHaveBeenCalledTimes(1);
      expect(visibilityChanges().at(-1)[0].input.VisibilityTimeout).toBe(90);
      expect(recordMock).not.toHaveBeenCalled();
      expect(deletes()).toHaveLength(0);
    });
  });

  describe('processOne — success', () => {
    it('acks a successful message with a single DeleteMessage', async () => {
      const worker = await createWorker([LANE]);
      await worker.processOne(LANE, makeMessage());

      const deletes = sendMock.mock.calls.filter(
        (c) => c[0] instanceof DeleteMessageCommand,
      );
      expect(deletes).toHaveLength(1);
      expect(deletes[0][0].input.ReceiptHandle).toBe('receipt-1');
    });
  });

  describe('processOne — retry / failure / poison pill', () => {
    it('keeps the message (no delete) when handler throws and not terminal', async () => {
      const worker = await createWorker([LANE]);
      const msg = makeMessage({
        Body: JSON.stringify({ type: 'test-fail', payload: {} }),
        Attributes: { ApproximateReceiveCount: '1' },
      });
      await worker.processOne(LANE, msg);

      const deletes = sendMock.mock.calls.filter(
        (c) => c[0] instanceof DeleteMessageCommand,
      );
      expect(deletes).toHaveLength(0);
    });

    it('deletes an unparseable message (poison pill guard)', async () => {
      const worker = await createWorker([LANE]);
      await worker.processOne(LANE, makeMessage({ Body: 'not-json' }));

      const deletes = sendMock.mock.calls.filter(
        (c) => c[0] instanceof DeleteMessageCommand,
      );
      expect(deletes).toHaveLength(1);
    });

    it('deletes a message with unknown type', async () => {
      const worker = await createWorker([LANE]);
      await worker.processOne(
        LANE,
        makeMessage({ Body: JSON.stringify({ type: 'unknown', payload: {} }) }),
      );
      const deletes = sendMock.mock.calls.filter(
        (c) => c[0] instanceof DeleteMessageCommand,
      );
      expect(deletes).toHaveLength(1);
    });

    it('records at terminal attempt (receiveCount=3, tries=3) and does not delete', async () => {
      const worker = await createWorker([LANE], true);
      const msg = makeMessage({
        MessageId: 'msg-terminal',
        Body: JSON.stringify({ type: 'test-fail', payload: {} }),
        Attributes: { ApproximateReceiveCount: '3' },
      });
      await worker.processOne(LANE, msg);

      expect(recordMock).toHaveBeenCalledWith(
        'test-fail',
        urlFor('jobs-normal'),
        'msg-terminal',
        {},
        expect.any(String),
      );
      const deletes = sendMock.mock.calls.filter(
        (c) => c[0] instanceof DeleteMessageCommand,
      );
      expect(deletes).toHaveLength(0);
    });

    it('does NOT record before tries exhausted', async () => {
      const worker = await createWorker([LANE], true);
      const msg = makeMessage({
        Body: JSON.stringify({ type: 'test-fail', payload: {} }),
        Attributes: { ApproximateReceiveCount: '1' },
      });
      await worker.processOne(LANE, msg);
      expect(recordMock).not.toHaveBeenCalled();
    });
  });

  describe('processOne — audited poison messages', () => {
    it.each([
      ['not-json', 'parse_error'],
      ['[]', 'invalid_envelope'],
      [JSON.stringify({ type: 'test', payload: null }), 'invalid_envelope'],
      [JSON.stringify({ type: '', payload: {} }), 'invalid_type'],
      [JSON.stringify({ type: 'unknown', payload: {} }), 'unregistered_type'],
    ])('records %s as %s before deleting', async (body, reason) => {
      const worker = await createWorker([LANE], true);
      await worker.processOne(LANE, makeMessage({ Body: body }));

      expect(recordMock).toHaveBeenCalledWith(
        expect.any(String),
        urlFor('jobs-normal'),
        'msg-1',
        {},
        reason,
      );
      expect(
        sendMock.mock.calls.filter((c) => c[0] instanceof DeleteMessageCommand),
      ).toHaveLength(1);
    });

    it('keeps a poison message if its audit cannot be saved', async () => {
      const worker = await createWorker([LANE], true);
      recordMock.mockRejectedValue(new Error('db unavailable'));
      await worker.processOne(LANE, makeMessage({ Body: 'not-json' }));
      expect(
        sendMock.mock.calls.filter((c) => c[0] instanceof DeleteMessageCommand),
      ).toHaveLength(0);
    });

    it('passes only schema-validated payload to its handler', async () => {
      const worker = await createWorker([LANE], true);
      const handle = jest.fn().mockResolvedValue(undefined);
      @SqsJob({
        type: 'validated',
        payloadSchema: {
          safeParse: (input) =>
            typeof input.notificationId === 'string'
              ? {
                  success: true,
                  data: { notificationId: input.notificationId },
                }
              : { success: false, error: 'invalid' },
        },
      })
      class ValidatedJob {
        handle = handle;
      }
      registry.register('validated', new ValidatedJob());

      await worker.processOne(
        LANE,
        makeMessage({
          Body: JSON.stringify({
            type: 'validated',
            payload: { notificationId: 'n-1', extra: 'unsafe' },
          }),
        }),
      );
      expect(handle).toHaveBeenCalledWith(
        { notificationId: 'n-1' },
        { signal: expect.any(AbortSignal) },
      );
      await worker.processOne(
        LANE,
        makeMessage({
          Body: JSON.stringify({
            type: 'validated',
            payload: { notificationId: 1 },
          }),
        }),
      );
      expect(handle).toHaveBeenCalledTimes(1);
      expect(recordMock).toHaveBeenCalledWith(
        'validated',
        urlFor('jobs-normal'),
        'msg-1',
        {},
        'schema_validation_failed',
      );
    });
  });

  describe('receive — lane polling (URL resolved by name)', () => {
    it('receives at most five messages on the resolved URL', async () => {
      const worker = await createWorker([LANE]);
      await worker.receive(LANE, 1);
      await worker.receive(LANE, 1, 10);

      const receives = sendMock.mock.calls.filter(
        (c) => c[0] instanceof ReceiveMessageCommand,
      );
      expect(receives[0][0].input.MaxNumberOfMessages).toBe(5);
      expect(receives[1][0].input.MaxNumberOfMessages).toBe(5);
      expect(receives[0][0].input.QueueUrl).toBe(urlFor('jobs-normal'));
    });

    it('requests one message when there is only one free handler slot', async () => {
      const worker = await createWorker([LANE]);
      await worker.receive(LANE, 1, 1);
      const receives = sendMock.mock.calls.filter(
        (c) => c[0] instanceof ReceiveMessageCommand,
      );
      expect(receives[0][0].input.MaxNumberOfMessages).toBe(1);
    });

    it('passes WaitTimeSeconds through and requests ApproximateReceiveCount', async () => {
      const worker = await createWorker([LANE]);
      await worker.receive(LANE, 20);

      const receives = sendMock.mock.calls.filter(
        (c) => c[0] instanceof ReceiveMessageCommand,
      );
      expect(receives[0][0].input.WaitTimeSeconds).toBe(20);
      expect(receives[0][0].input.MessageSystemAttributeNames).toContain(
        'ApproximateReceiveCount',
      );
    });

    it('throws on error so the loop can back off', async () => {
      const worker = await createWorker([LANE]);
      // Replace send so ReceiveMessage rejects (GetQueueUrl still works via the
      // resolver's per-process cache from the previous test? No — fresh worker).
      const failing = jest.fn(async (cmd) => {
        if (cmd instanceof GetQueueUrlCommand)
          return { QueueUrl: urlFor(cmd.input.QueueName) };
        throw new Error('network error');
      });
      // Re-inject a failing SQS client on this worker instance.
      (worker as any).sqs.send = failing;
      await expect(worker.receive(LANE, 1)).rejects.toThrow('network error');
    });
  });

  describe('worker admission and capacity', () => {
    it('refills one free slot while four other handlers run, without prefetching', async () => {
      const worker = await createWorker([LANE]);
      const gates = Array.from({ length: 6 }, () => deferred());
      const firstBatchStarted = deferred();
      const refillStarted = deferred();
      let active = 0;
      let peak = 0;
      const opened: number[] = [];
      const messages = gates.map((_, index) =>
        makeMessage({ MessageId: String(index), ReceiptHandle: String(index) }),
      );
      worker.receive = jest
        .fn()
        .mockResolvedValueOnce(messages.slice(0, 5))
        .mockResolvedValueOnce(messages.slice(5))
        .mockResolvedValue([]);
      jest
        .spyOn(worker, 'processOne')
        .mockImplementation(async (_lane, message) => {
          const index = Number(message.MessageId);
          active++;
          peak = Math.max(peak, active);
          opened.push(index);
          if (opened.length === 5) firstBatchStarted.resolve();
          if (index === 5) refillStarted.resolve();
          await gates[index].promise;
          active--;
          return { action: 'keep' };
        });

      const started = worker.start();
      try {
        await firstBatchStarted.promise;
        expect(worker.receive).toHaveBeenCalledTimes(1);
        expect(worker.receive.mock.calls[0][2]).toBe(5);
        gates[4].resolve();
        await refillStarted.promise;
        expect(worker.receive).toHaveBeenCalledTimes(2);
        expect(worker.receive.mock.calls[1][2]).toBe(1);
        expect(opened).toEqual([0, 1, 2, 3, 4, 5]);
        expect(peak).toBe(5);
      } finally {
        const stopping = worker.onModuleDestroy();
        gates.forEach((gate) => gate.resolve());
        await Promise.all([started, stopping]);
      }
    });

    it('acknowledges a fast message immediately and polls again before the slow one finishes', async () => {
      const worker = await createWorker([LANE]);
      const slowGate = deferred();
      const nextPoll = deferred<Message[]>();
      const reachedNextPoll = deferred();

      @SqsJob({ type: 'slow', queue: 'slow', tries: 3, backoff: 30 })
      class SlowJob implements SqsJobHandler {
        async handle(): Promise<void> {
          await slowGate.promise;
        }
      }
      registry.register('slow', new SlowJob());

      const slowMessages = Array.from({ length: 4 }, (_, index) =>
        makeMessage({
          MessageId: `slow-${index}`,
          ReceiptHandle: `slow-receipt-${index}`,
          Body: JSON.stringify({ type: 'slow', payload: {} }),
        }),
      );
      const fastMsg = makeMessage({
        MessageId: 'fast-1',
        ReceiptHandle: 'fast-receipt',
      });

      worker.receive = jest
        .fn()
        .mockResolvedValueOnce([...slowMessages, fastMsg])
        .mockImplementation(() => {
          reachedNextPoll.resolve();
          return nextPoll.promise;
        });

      const started = worker.start();
      try {
        await reachedNextPoll.promise;
        const deletes = sendMock.mock.calls.filter(
          (c) => c[0] instanceof DeleteMessageCommand,
        );
        expect(deletes.map((c) => c[0].input.ReceiptHandle)).toEqual([
          'fast-receipt',
        ]);
        expect(worker.receive.mock.calls[1][2]).toBe(1);
      } finally {
        const stopping = worker.onModuleDestroy();
        slowGate.resolve();
        nextPoll.resolve([]);
        await Promise.all([started, stopping]);
      }

      const deletesAfter = sendMock.mock.calls.filter(
        (c) => c[0] instanceof DeleteMessageCommand,
      );
      expect(deletesAfter).toHaveLength(5);
    });

    it('admits only one low job and leaves four slots available to normal', async () => {
      const worker = await createWorker([LANE, LANE_LOW]);
      const lowGate = deferred();
      const normalGate = deferred();
      const normalStarted = deferred();
      let normalStarts = 0;
      worker.receive = jest
        .fn()
        .mockResolvedValueOnce([])
        .mockResolvedValueOnce([makeMessage({ MessageId: 'low' })])
        .mockResolvedValueOnce(
          Array.from({ length: 4 }, (_, index) =>
            makeMessage({ MessageId: `normal-${index}` }),
          ),
        )
        .mockResolvedValue([]);
      jest.spyOn(worker, 'processOne').mockImplementation(async (lane) => {
        if (lane.lane === 'low') await lowGate.promise;
        else {
          if (++normalStarts === 4) normalStarted.resolve();
          await normalGate.promise;
        }
        return { action: 'keep' };
      });

      const started = worker.start();
      try {
        await normalStarted.promise;
        expect(
          worker.receive.mock.calls.map(([lane, _wait, capacity]) => [
            lane.lane,
            capacity,
          ]),
        ).toEqual([
          ['normal', 5],
          ['low', 1],
          ['normal', 4],
        ]);
      } finally {
        const stopping = worker.onModuleDestroy();
        lowGate.resolve();
        normalGate.resolve();
        await Promise.all([started, stopping]);
      }
    });
  });

  describe('priority loop', () => {
    const LANES_ALL: SqsLaneConfig[] = [LANE_HIGH, LANE, LANE_LOW];

    it('drains a configured legacy high queue before normal', async () => {
      const worker = await createWorker(LANES_ALL);
      const order: string[] = [];

      // high always has a message, so low is never reached; stop after a couple.
      worker.receive = jest.fn().mockImplementation((l: SqsLaneConfig) => {
        order.push(l.lane);
        if (order.length >= 2) void worker.onModuleDestroy();
        return Promise.resolve([makeMessage({ ReceiptHandle: l.lane })]);
      });
      jest.spyOn(worker, 'processOne').mockResolvedValue(undefined);

      await worker.start();

      expect(order.every((lane) => lane === 'high')).toBe(true);
      expect(order.length).toBeGreaterThanOrEqual(2);
    });

    it('keeps the lowest multi-lane poll bounded so new normal work is checked promptly', async () => {
      const worker = await createWorker(LANES_ALL);
      const waits: Record<string, number> = {};

      worker.receive = jest
        .fn()
        .mockImplementation(async (l: SqsLaneConfig, wait: number) => {
          waits[l.lane] = wait;
          if (l.lane === 'low') void worker.onModuleDestroy();
          return [];
        });

      await worker.start();

      expect(waits['high']).toBe(1);
      expect(waits['normal']).toBe(1);
      expect(waits['low']).toBe(5);
    });

    it('gives low a poll after four normal starts when normal remains busy', async () => {
      const worker = await createWorker([LANE, LANE_LOW]);
      const order: string[] = [];
      worker.receive = jest.fn().mockImplementation(async (lane) => {
        order.push(lane.lane);
        if (lane.lane === 'low' || order.length >= 7) {
          void worker.onModuleDestroy();
          return [];
        }
        return [makeMessage()];
      });
      jest.spyOn(worker, 'processOne').mockResolvedValue({ action: 'keep' });

      await worker.start();

      expect(order).toEqual(['normal', 'normal', 'normal', 'normal', 'low']);
    });

    it('respects stopSignal between cycles (stops promptly)', async () => {
      const worker = await createWorker([LANE]);
      let ticks = 0;
      worker.receive = jest.fn().mockImplementation(() => {
        ticks++;
        void worker.onModuleDestroy();
        return [];
      });
      await worker.start();
      expect(ticks).toBeGreaterThanOrEqual(1);
      expect(worker.receive.mock.calls[0][1]).toBe(20);
    });
  });

  describe('poll loop self-heal', () => {
    it('continues polling after an unexpected error in one iteration', async () => {
      const worker = await createWorker([LANE]);
      let calls = 0;
      worker.receive = jest.fn().mockImplementation(() => {
        calls++;
        if (calls === 1) throw new Error('boom');
        void worker.onModuleDestroy();
        return [];
      });
      await worker.start();
      expect(calls).toBeGreaterThanOrEqual(2);
    });

    it('continues to the low queue when normal has reached its SQS in-flight limit', async () => {
      const worker = await createWorker([LANE, LANE_LOW]);
      const order: string[] = [];
      worker.receive = jest.fn().mockImplementation(async (lane) => {
        order.push(lane.lane);
        if (lane.lane === 'normal') {
          throw Object.assign(new Error('in-flight limit'), {
            name: 'OverLimit',
          });
        }
        void worker.onModuleDestroy();
        return [];
      });

      await worker.start();
      expect(order).toEqual(['normal', 'low']);
    });
  });

  describe('drain in-flight on shutdown', () => {
    it('onModuleDestroy waits for an in-flight processOne to finish', async () => {
      const worker = await createWorker([LANE]);

      const gate = deferred();
      const nextPoll = deferred<Message[]>();
      const reachedNextPoll = deferred();
      let done = false;
      jest.spyOn(worker, 'processOne').mockImplementation(async () => {
        await gate.promise;
        done = true;
      });

      worker.receive = jest
        .fn()
        .mockResolvedValueOnce([makeMessage()])
        .mockImplementation(() => {
          reachedNextPoll.resolve();
          return nextPoll.promise;
        });

      const started = worker.start();
      await reachedNextPoll.promise;
      const destroy = worker.onModuleDestroy();

      expect(done).toBe(false);
      gate.resolve();
      nextPoll.resolve([]);
      await destroy;
      await started;
      expect(done).toBe(true);
    });
  });

  describe('shutdown during receive', () => {
    it('drains a pending poll without handing a late message to the handler', async () => {
      const worker = await createWorker([LANE]);
      let releaseReceive: (messages: Message[]) => void;
      const pending = new Promise<Message[]>((resolve) => {
        releaseReceive = resolve;
      });
      worker.receive = jest.fn().mockReturnValue(pending);
      const handle = jest.spyOn(worker, 'processOne');

      const started = worker.start();
      await Promise.resolve();
      const stopping = worker.onModuleDestroy();
      releaseReceive!([makeMessage()]);
      await Promise.all([started, stopping]);

      expect(handle).not.toHaveBeenCalled();
      const visibility = sendMock.mock.calls.filter(
        (c) => c[0] instanceof ChangeMessageVisibilityCommand,
      );
      expect(visibility[0][0].input).toMatchObject({
        ReceiptHandle: 'receipt-1',
        VisibilityTimeout: 0,
      });
    });
  });

  describe('visibility heartbeat', () => {
    it('re-extends visibility while a slow handler runs', async () => {
      jest.useFakeTimers();
      try {
        const worker = await createWorker([LANE]);
        let release: () => void;
        const slow = new Promise<void>((r) => {
          release = r;
        });
        @SqsJob({ type: 'test', queue: 'test', tries: 3, backoff: 30 })
        class SlowJob implements SqsJobHandler {
          handle(): Promise<void> {
            return slow;
          }
        }
        registry.register('test', new SlowJob());

        const p = worker.processOne(LANE, makeMessage());
        await jest.advanceTimersByTimeAsync(21_000);

        const visCalls = sendMock.mock.calls.filter(
          (c) => c[0] instanceof ChangeMessageVisibilityCommand,
        );
        expect(visCalls.length).toBeGreaterThanOrEqual(1);

        release!();
        await p;
      } finally {
        jest.useRealTimers();
      }
    });
  });
});
