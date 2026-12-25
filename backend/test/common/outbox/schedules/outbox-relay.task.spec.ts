// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';
import { JobDispatcher } from '@common/sqs/services';
import { OutboxRelayTask } from '@common/outbox/schedules/outbox-relay.task';
import { OutboxStatus } from '@common/outbox/enums';
import { OUTBOX_CONSTANTS } from '@common/outbox/constants';
import { mockPinoLoggers } from '../../../config/logger-stub';

// ---------------------------------------------------------------------------
// Fixtures — a fake forked EM whose `find` returns the rows under test and whose
// `flush`/`transactional` are spies that also record a shared `callOrder`, so
// specs can assert the claim-commit happens BEFORE the SQS dispatch call and
// the fenced finalize happens AFTER it (HIGH-43: the advisory lock + tx must
// be released before network I/O). Native updates apply to matching rows.
// ---------------------------------------------------------------------------
const makeRow = (over = {}) => ({
  id: 'row-1',
  type: 'notification',
  payload: { notificationId: 'n1' },
  status: OutboxStatus.PENDING,
  attempts: 0,
  lastError: undefined,
  sentAt: undefined,
  ...over,
});

describe('OutboxRelayTask', () => {
  let relay: OutboxRelayTask;
  let dispatch: jest.Mock;
  let flush: jest.Mock;
  let rows: ReturnType<typeof makeRow>[];
  let callOrder: string[];

  const buildRelay = async () => {
    callOrder = [];
    dispatch = jest.fn().mockImplementation(async () => {
      callOrder.push('dispatch');
    });
    flush = jest.fn().mockImplementation(async () => {
      callOrder.push('flush');
    });
    const forkedEm = {
      find: jest.fn().mockImplementation(async () => {
        callOrder.push('find');
        return rows;
      }),
      flush,
      transactional: jest.fn((cb) => cb(forkedEm)),
      getConnection: () => ({
        execute: jest.fn().mockResolvedValue(undefined),
      }),
      getTransactionContext: jest.fn(),
      nativeUpdate: jest.fn(async (_entity, where, data) => {
        callOrder.push('update');
        const row = rows.find(
          (candidate) =>
            candidate.id === where.id &&
            candidate.relayOwnerId === where.relayOwnerId &&
            candidate.status === where.status,
        );
        if (!row) return 0;
        Object.assign(row, data);
        return 1;
      }),
    };

    forkedEm.fork = () => forkedEm;

    const moduleRef = await Test.createTestingModule({
      providers: [
        OutboxRelayTask,
        { provide: EntityManager, useValue: { fork: () => forkedEm } },
        { provide: JobDispatcher, useValue: { dispatch } },
        ...mockPinoLoggers('OutboxRelayTask'),
      ],
    }).compile();

    relay = moduleRef.get(OutboxRelayTask);
  };

  it('marks a row SENT on successful dispatch', async () => {
    rows = [makeRow()];
    await buildRelay();
    dispatch.mockImplementation(async () => {
      callOrder.push('dispatch');
    });

    await relay.tick();

    expect(dispatch).toHaveBeenCalledWith('notification', {
      notificationId: 'n1',
    });
    expect(rows[0].status).toBe(OutboxStatus.SENT);
    expect(rows[0].sentAt).toBeInstanceOf(Date);
    // Claim commits once; the outcome uses a fenced atomic update.
    expect(flush).toHaveBeenCalledTimes(1);
  });

  it('dispatches user-requested Synastry generation to the low lane', async () => {
    const payload = { turnId: 'turn-1' };
    rows = [makeRow({ type: 'synastry-reply', payload })];
    await buildRelay();
    await relay.tick();
    expect(dispatch).toHaveBeenCalledWith('synastry-reply', payload, {
      lane: 'low',
    });
    expect(rows[0].status).toBe(OutboxStatus.SENT);
  });

  it('leaves a row PENDING and increments attempts on transient failure', async () => {
    // One attempt below the cap → still retryable next sweep.
    rows = [makeRow({ attempts: OUTBOX_CONSTANTS.RELAY_MAX_ATTEMPTS - 2 })];
    await buildRelay();
    dispatch.mockImplementation(async () => {
      callOrder.push('dispatch');
      throw new Error('SQS unreachable');
    });

    await relay.tick();

    expect(rows[0].status).toBe(OutboxStatus.PENDING);
    expect(rows[0].attempts).toBe(OUTBOX_CONSTANTS.RELAY_MAX_ATTEMPTS - 1);
    expect(rows[0].lastError).toContain('SQS unreachable');
    expect(flush).toHaveBeenCalledTimes(1);
  });

  it('parks a row as FAILED once attempts reach RELAY_MAX_ATTEMPTS', async () => {
    // Already at cap-1; this failure is the RELAY_MAX_ATTEMPTS-th → park it.
    rows = [makeRow({ attempts: OUTBOX_CONSTANTS.RELAY_MAX_ATTEMPTS - 1 })];
    await buildRelay();
    dispatch.mockImplementation(async () => {
      callOrder.push('dispatch');
      throw new Error('No SQS queue configured for type="notification"');
    });

    await relay.tick();

    expect(rows[0].attempts).toBe(OUTBOX_CONSTANTS.RELAY_MAX_ATTEMPTS);
    expect(rows[0].status).toBe(OutboxStatus.FAILED);
    expect(flush).toHaveBeenCalledTimes(1);
  });

  it('claims a row as SENDING (committing/releasing the lock) before dispatching to SQS', async () => {
    rows = [makeRow()];
    await buildRelay();
    let statusAtDispatch: string | undefined;
    dispatch.mockImplementation(async () => {
      statusAtDispatch = rows[0].status;
      callOrder.push('dispatch');
    });

    await relay.tick();

    expect(statusAtDispatch).toBe(OutboxStatus.SENDING);
  });

  it('commits the claim transaction before dispatch, and finalizes after dispatch (HIGH-43)', async () => {
    rows = [makeRow()];
    await buildRelay();

    await relay.tick();

    // Claim flush happens before SQS; the fenced finalize update happens
    // after dispatch. No lock/transaction spans the network call.
    const firstFlush = callOrder.indexOf('flush');
    const dispatchAt = callOrder.indexOf('dispatch');
    const lastFinalize = callOrder.lastIndexOf('update');

    expect(firstFlush).toBeGreaterThanOrEqual(0);
    expect(dispatchAt).toBeGreaterThan(firstFlush);
    expect(lastFinalize).toBeGreaterThan(dispatchAt);
  });

  it('does nothing when there are no PENDING rows to claim', async () => {
    rows = [];
    await buildRelay();

    await relay.tick();

    expect(dispatch).not.toHaveBeenCalled();
    // Nothing to claim → no flush, no finalize tx.
    expect(flush).not.toHaveBeenCalled();
  });
});
