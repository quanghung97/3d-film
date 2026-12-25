// @ts-nocheck
import { jest } from '@jest/globals';
import { randomUUID } from 'node:crypto';
import { getSqsJobMetadata } from '@common/sqs/decorators';
import { PlanUserNotificationsJob } from '@/worker/jobs/handlers/plan-user-notifications.job';

const command = { userId: randomUUID(), version: 4, leaseToken: randomUUID() };
const meta = getSqsJobMetadata(PlanUserNotificationsJob);
describe('PlanUserNotificationsJob', () => {
  it('delegates the validated command and declares a finite non-transactional handler', async () => {
    const planning = { plan: jest.fn().mockResolvedValue(undefined) };
    const controller = new AbortController();
    await new PlanUserNotificationsJob(planning).handle(command, {
      signal: controller.signal,
    });
    expect(planning.plan).toHaveBeenCalledWith(command, controller.signal);
    expect(meta).toEqual(
      expect.objectContaining({
        type: 'notification-plan',
        unique: false,
        timeout: 110,
      }),
    );
  });

  it('strips extra fields from a valid command', () => {
    expect(
      meta.payloadSchema.safeParse({ ...command, chartResult: 'untrusted' }),
    ).toEqual({ success: true, data: command });
  });

  it.each([
    null,
    [],
    'bad',
    {},
    { ...command, userId: 'invalid' },
    { ...command, leaseToken: 1 },
    { ...command, leaseToken: 'invalid' },
    { ...command, version: -1 },
    { ...command, version: 1.5 },
    { ...command, version: '4' },
  ])('rejects a malformed command (%j)', (payload) => {
    expect(meta.payloadSchema.safeParse(payload).success).toBe(false);
  });
});
