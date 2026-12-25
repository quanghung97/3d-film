import { createHash } from 'node:crypto';
import { Injectable } from '@nestjs/common';
import { EntityManager, LockMode } from '@mikro-orm/postgresql';
import { UpcomingTransitsService } from '@/modules/home/services/upcoming-transits.service';
import type { UpcomingTransitCardDto } from '@/modules/home/dto';
import { User } from '@/modules/users/entities/user.entity';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { UPCOMING_TRANSITS_PLANNING_HORIZON_DAYS } from '@/modules/home/constants';
import { AccountDeletionState } from '@/modules/account-deletion/enums';
import { NotificationUpcomingCache } from '../entities/notification-upcoming-cache.entity';
import { CoalescedRequests } from '@common/helpers';

const CACHE_TTL_MS = 48 * 60 * 60_000;

@Injectable()
export class NotificationUpcomingCacheService {
  private readonly inFlight = new CoalescedRequests<UpcomingTransitCardDto[]>();

  constructor(
    private readonly em: EntityManager,
    private readonly upcoming: UpcomingTransitsService,
  ) {}

  async getForPlanning(
    user: User,
    birth: BirthData,
    signal?: AbortSignal,
  ): Promise<UpcomingTransitCardDto[]> {
    if (!birth.chartId || !birth.customerId) return [];
    const cacheKey = createHash('sha256')
      .update(
        JSON.stringify({
          version: 1,
          userId: user.id,
          sourceVersion: user.notificationPlanVersion ?? 0,
          customerId: birth.customerId,
          chartId: birth.chartId,
          mode: user.conversationMode ?? 'western',
          timezone: user.timezone ?? 'UTC',
          language: user.language ?? 'en',
          horizonDays: UPCOMING_TRANSITS_PLANNING_HORIZON_DAYS,
        }),
      )
      .digest('hex');
    return this.inFlight.run(
      cacheKey,
      (sharedSignal) => this.readOrFetch(cacheKey, user, birth, sharedSignal),
      signal,
    );
  }

  private async readOrFetch(
    cacheKey: string,
    user: User,
    birth: BirthData,
    signal: AbortSignal,
  ): Promise<UpcomingTransitCardDto[]> {
    const em = this.em.fork();
    const cached = await em.findOne(
      NotificationUpcomingCache,
      { userId: user.id, cacheKey, expiresAt: { $gt: new Date() } },
      { fields: ['cards'] },
    );
    if (cached) return cached.cards;
    // This method succeeds only after all cursor pages are read. Never save a
    // partial response that could cancel events missing from later pages.
    signal.throwIfAborted();
    const cards = await this.upcoming.getForPlanning(user, birth, signal);
    signal.throwIfAborted();
    await em.transactional(async (tx) => {
      const current = await tx.findOne(
        User,
        { id: user.id },
        {
          fields: ['id', 'notificationPlanVersion', 'deletionState'],
          lockMode: LockMode.PESSIMISTIC_WRITE,
          refresh: true,
        },
      );
      if (
        !current ||
        current.deletionState !== AccountDeletionState.ACTIVE ||
        current.notificationPlanVersion !== (user.notificationPlanVersion ?? 0)
      )
        return;
      signal.throwIfAborted();
      await tx.upsert(
        NotificationUpcomingCache,
        {
          userId: user.id,
          cacheKey,
          cards,
          expiresAt: new Date(Date.now() + CACHE_TTL_MS),
        },
        {
          onConflictFields: ['cacheKey'],
          onConflictMergeFields: ['cards', 'expiresAt'],
        },
      );
    });
    return cards;
  }

  async cleanup(now = new Date()): Promise<void> {
    const em = this.em.fork();
    let deleted: { id: string }[];
    do {
      deleted = await em.execute<{ id: string }[]>(
        `delete from notification_upcoming_caches where id in (
          select id from notification_upcoming_caches where expires_at <= ?
          order by expires_at, id limit 1000
        ) returning id`,
        [now],
      );
    } while (deleted.length);
  }
}
