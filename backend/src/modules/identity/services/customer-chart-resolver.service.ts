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

    // NB: `sexualOrientation` is intentionally NOT forwarded to core-vedic —
    // the partner API only accepts it when `gender === 'other'`, and our
    // onboarding enum (heterosexual/homosexual/queer/…) has no lossless
    // mapping onto its accepted set (gay/lesbian/bisexual/…). It is still
    // persisted locally on the User row. See
    // CompleteOnboardingDto's documented contract.
    const customerId = await this.vedic.findOrCreateCustomer({
      name: birth.name,
      gender: birth.gender,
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
    });

    const birthData = this.em.create(
      BirthData,
      {
        ownerUserId: userId,
        birthDate: birth.birthDate,
        birthTime: birth.birthTime,
        birthCity: birth.birthCity,
        timezone: birth.timezone,
        // Persist coordinates core-vedic requires at every chart/rectify call
        // (it does no geocoding). Read back in rectify turns and apply().
        latitude: birth.latitude,
        longitude: birth.longitude,
        customerId,
        chartId: chart.id,
        // Persist the full native chart verbatim (mirrors SynastryTurn.result).
        // NOT a secret, unlike the sealed narrative text — surfaced on demand.
        chartResult: chart.result,
        // bootstrap() only ever runs for a real, known birth time (PRIN-004 —
        // never fake one), unlike updateBirthTime()'s rectification-applied
        // time. Both paths represent a verified time, so both must set the
        // flag — this one just previously didn't.
        timeVerified: true,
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

    return {
      customerId,
      chartId: chart.id,
      chartResult: chart.result,
    };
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
   *
   * `customerId` is self-healed here when missing — same fallback shape as
   * `getOrHeal`'s stale-id healing (`findOrCreateCustomer({ name: userId })`).
   * A user who didn't know their birth time at onboarding (REQ-BIRTH-001)
   * gets a `BirthData` row with no `customerId`/`chartId` yet (`bootstrap()`
   * only runs when a real time was known, PRIN-004) — rectification is the
   * first time such a user's customer/chart may need to be created.
   */
  async updateBirthTime(
    userId: string,
    newTime: UpdateBirthTimeInput,
  ): Promise<CustomerChartRef> {
    const birthData = await this.em.findOne(BirthData, {
      ownerUserId: userId,
    });
    if (!birthData) {
      throw new NotFoundException(
        `No bootstrapped chart found for user ${userId}`,
      );
    }

    let customerId = birthData.customerId;
    if (!customerId) {
      customerId = await this.vedic.findOrCreateCustomer({ name: userId });
      birthData.customerId = customerId;
    }

    const chart = await this.vedic.createChart({
      customerId,
      date: birthData.birthDate,
      time: newTime.birthTime,
      place: birthData.birthCity,
      // Coordinates are the persisted source of truth on BirthData (written by
      // bootstrap / the first rectify turn), since core-vedic requires them and
      // does no geocoding.
      latitude: birthData.latitude,
      longitude: birthData.longitude,
      timezone: birthData.timezone,
      gender: newTime.gender,
    });

    birthData.birthTime = newTime.birthTime;
    birthData.chartId = chart.id;
    birthData.chartResult = chart.result;
    birthData.timeVerified = true;
    await this.em.flush();

    return { customerId, chartId: chart.id, chartResult: chart.result };
  }
}
