// @ts-nocheck
import { jest } from '@jest/globals';
import { RequestContext } from '@mikro-orm/core';
import { User } from '@/modules/users/entities/user.entity';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { ScheduledNotificationPlannerTask } from '@/modules/notifications/schedules/scheduled-notification-planner.task';

const now = new Date('2026-10-13T00:00:00Z');
describe('ScheduledNotificationPlannerTask', () => {
  let em, planner, logger, task;
  beforeEach(() => {
    em = {
      fork: jest.fn(),
      find: jest.fn().mockResolvedValue([]),
      clear: jest.fn(),
    };
    em.fork.mockReturnValue(em);
    planner = { planUser: jest.fn().mockResolvedValue(undefined) };
    logger = { warn: jest.fn() };
    jest
      .spyOn(RequestContext, 'create')
      .mockImplementation((_em, run) => run());
    jest.spyOn(RequestContext, 'getEntityManager').mockReturnValue(em);
    task = new ScheduledNotificationPlannerTask(em, planner, logger);
  });
  afterEach(() => jest.restoreAllMocks());

  it('uses bounded user pages and one batched chart read per page', async () => {
    const users = Array.from({ length: 201 }, (_, i) => ({
      id: `u${String(i).padStart(3, '0')}`,
      language: 'en',
      timezone: 'UTC',
      conversationMode: 'western',
    }));
    em.find.mockImplementation(async (entity, where, options) => {
      if (entity === User)
        return users
          .filter((user) => !where.$and || user.id > where.$and[1].id.$gt)
          .slice(0, options.limit);
      return where.ownerUserId.$in.map((ownerUserId) => ({
        id: `birth-${ownerUserId}`,
        ownerUserId,
        chartId: `chart-${ownerUserId}`,
      }));
    });
    await task.tick(now);
    expect(planner.planUser).toHaveBeenCalledTimes(201);
    expect(
      em.find.mock.calls.filter(([entity]) => entity === BirthData),
    ).toHaveLength(3);
    expect(
      em.find.mock.calls
        .filter(([entity]) => entity === User)
        .every(([, , options]) => options.limit === 100),
    ).toBe(true);
    expect(RequestContext.create).toHaveBeenCalledWith(
      em,
      expect.any(Function),
    );
  });

  it('replans changed account and chart owners independently', async () => {
    let userReads = 0,
      birthReads = 0;
    em.find.mockImplementation(async (entity, where) => {
      if (entity === User)
        return ++userReads === 1
          ? [{ id: 'changed-account' }]
          : userReads === 3
            ? [{ id: 'changed-chart' }]
            : [];
      if (where.updatedAt)
        return ++birthReads === 1
          ? [{ id: 'b1', ownerUserId: 'changed-chart' }]
          : [];
      return [];
    });
    await task.replanChanged(now);
    expect(planner.planUser).toHaveBeenCalledWith(
      { id: 'changed-account' },
      null,
      now,
    );
    expect(planner.planUser).toHaveBeenCalledWith(
      { id: 'changed-chart' },
      null,
      now,
    );
    expect(em.find).toHaveBeenCalledWith(
      User,
      { updatedAt: { $gte: new Date('2026-10-12T23:50:00Z') } },
      expect.any(Object),
    );
    expect(em.find).toHaveBeenCalledWith(
      User,
      { id: { $in: ['changed-chart'] } },
      expect.any(Object),
    );
  });

  it('continues other accounts after a failed replan', async () => {
    em.find
      .mockResolvedValueOnce([{ id: 'u1' }, { id: 'u2' }])
      .mockResolvedValueOnce([])
      .mockResolvedValue([]);
    planner.planUser.mockRejectedValueOnce(new Error('write failed'));
    await task.tick(now);
    expect(planner.planUser).toHaveBeenCalledTimes(2);
    expect(logger.warn).toHaveBeenCalledWith(
      expect.objectContaining({ userId: 'u1' }),
      expect.any(String),
    );
  });
});
