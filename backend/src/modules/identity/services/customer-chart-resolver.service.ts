import {
  BadRequestException,
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import { UniqueConstraintViolationException } from '@mikro-orm/core';

import { VedicRestClient } from '../../vedic/services/vedic-rest-client.service';
import { BirthData } from '../entities/birth-data.entity';
import type {
  BootstrapBirthInput,
  CustomerChartRef,
  UpdateBirthTimeInput,
} from '../interfaces';

/**
 * Enforces `birth_data`'s XOR ownership invariant: exactly one of
 * `ownerUserId`/`ownerProfileId` is ever set. No sibling entity in this
 * codebase has a Postgres `CHECK` constraint on a nullable-pair invariant to
 * follow as precedent (grepped `src --include="*.entity.ts"`), so this is
 * enforced app-level before every insert, per
 * docs/specs/planning/vedic-partner-architecture/2026-08-21-database.md.
 */
export function assertExactlyOneOwner(
  ownerUserId?: string,
  ownerProfileId?: string,
): void {
  const ownerCount = [ownerUserId, ownerProfileId].filter(
    (v) => v !== undefined && v !== null,
  ).length;
  if (ownerCount !== 1) {
    throw new BadRequestException(
      'birth_data requires exactly one of ownerUserId or ownerProfileId',
    );
  }
}

/**
 * Resolves and caches the caller's own core-vedic customer/chart ids.
 *
 * Leaf module: `identity` has no outgoing dependency on `onboarding`/
 * `rectification` — both future modules import `IdentityModule`, never the
 * reverse (see
 * docs/specs/planning/vedic-partner-architecture/2026-08-21-brainstorm.md
 * §Foundation: modules/identity/). `VedicRestClient` is injected without an
 * `imports:` edge since `VedicModule` is `@Global()`.
 */
@Injectable()
export class CustomerChartResolverService {
  constructor(
    private readonly em: EntityManager,
    private readonly vedic: VedicRestClient,
  ) {}

  /** First-time customer + chart creation for a user (called by onboarding, Task 3). */
  async bootstrap(
    userId: string,
    birth: BootstrapBirthInput,
  ): Promise<CustomerChartRef> {
    assertExactlyOneOwner(userId, undefined);

    const customerId = await this.vedic.findOrCreateCustomer({
      name: birth.name,
      gender: birth.gender,
      sexualOrientation: birth.sexualOrientation,
    });
    const chart = await this.vedic.createChart({
      customerId,
      date: birth.birthDate,
      time: birth.birthTime,
      place: birth.birthCity,
      latitude: birth.latitude,
      longitude: birth.longitude,
      timezone: birth.timezone,
      gender: birth.gender,
      sexualOrientation: birth.sexualOrientation,
    });

    const birthData = this.em.create(
      BirthData,
      {
        ownerUserId: userId,
        birthDate: birth.birthDate,
        birthTime: birth.birthTime,
        birthCity: birth.birthCity,
        timezone: birth.timezone,
        customerId,
        chartId: chart.id,
      },
      { partial: true },
    );
    this.em.persist(birthData);

    try {
      await this.em.flush();
    } catch (err) {
      if (err instanceof UniqueConstraintViolationException) {
        // Concurrent bootstrap() for the same user lost the race on
        // birth_data's owner_user_id unique constraint. The REST calls above
        // already ran twice (wasteful but harmless — core-vedic is
        // idempotent on find-or-create), so return the winner's row instead
        // of leaking the raw MikroORM exception.
        const existing = await this.em.findOne(BirthData, {
          ownerUserId: userId,
        });
        if (existing?.customerId && existing?.chartId) {
          return { customerId: existing.customerId, chartId: existing.chartId };
        }
        throw new ConflictException(
          `birth_data already exists for user ${userId}`,
        );
      }
      throw err;
    }

    return { customerId, chartId: chart.id };
  }

  /**
   * Returns `{customerId, chartId}`, healing a stale cached customer id —
   * same fail-safe pattern as `backend_demo`'s
   * `CustomerChartResolverService.ensureCachedCustomerId`: verify existence
   * via `VedicRestClient.customerExists` before trusting a cached id,
   * recreate if gone. Self-heals a *missing* customer (404) without
   * surfacing an error. A non-404 failure from `customerExists` (network
   * error, 5xx, 429) is not swallowed — it propagates uncaught per
   * `backend-error-handling` (service throws, filter formats).
   *
   * Only the customer side is healed here: `BirthData` carries no
   * name/gender/coordinates (see `BootstrapBirthInput`), so this method
   * cannot re-create a chart from scratch — the cached `chartId` is trusted
   * as-is once the customer resolves.
   */
  async getOrHeal(userId: string): Promise<CustomerChartRef> {
    const birthData = await this.em.findOne(BirthData, {
      ownerUserId: userId,
    });
    if (!birthData || !birthData.customerId || !birthData.chartId) {
      throw new NotFoundException(
        `No bootstrapped chart found for user ${userId}`,
      );
    }

    if (await this.vedic.customerExists(birthData.customerId)) {
      return { customerId: birthData.customerId, chartId: birthData.chartId };
    }

    const customerId = await this.vedic.findOrCreateCustomer({
      name: userId,
    });
    birthData.customerId = customerId;
    await this.em.flush();

    return { customerId, chartId: birthData.chartId };
  }

  /**
   * Re-creates the chart with a rectified birth time and caches the new
   * `chartId` (called by `rectification`, Task 4, on apply/swap).
   */
  async updateBirthTime(
    userId: string,
    newTime: UpdateBirthTimeInput,
  ): Promise<CustomerChartRef> {
    const birthData = await this.em.findOne(BirthData, {
      ownerUserId: userId,
    });
    if (!birthData || !birthData.customerId) {
      throw new NotFoundException(
        `No bootstrapped chart found for user ${userId}`,
      );
    }

    const chart = await this.vedic.createChart({
      customerId: birthData.customerId,
      date: birthData.birthDate,
      time: newTime.birthTime,
      place: birthData.birthCity,
      latitude: newTime.latitude,
      longitude: newTime.longitude,
      timezone: birthData.timezone,
      gender: newTime.gender,
      sexualOrientation: newTime.sexualOrientation,
    });

    birthData.birthTime = newTime.birthTime;
    birthData.chartId = chart.id;
    birthData.timeVerified = true;
    await this.em.flush();

    return { customerId: birthData.customerId, chartId: chart.id };
  }
}
