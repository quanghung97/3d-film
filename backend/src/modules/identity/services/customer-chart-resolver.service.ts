import {
  BadRequestException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import { LockMode } from '@mikro-orm/core';
import { AppException } from '@common/exceptions';
import { Language } from '@common/enums';
import { User } from '@/modules/users/entities/user.entity';
import {
  localizeChartPeriodMeanings,
  resolvePeriodLanguage,
} from '../../vedic/helpers/period-meanings.helper';

import {
  VedicRestClient,
  VedicRestError,
} from '../../vedic/services/vedic-rest-client.service';
import { BirthData } from '../entities/birth-data.entity';
import { VEDIC_PERIOD_CACHE_TTL_MS } from '../../vedic/constants';
import type {
  BootstrapBirthInput,
  CurrentLocation,
  CustomerChartRef,
  UpdateBirthTimeInput,
} from '../interfaces';
import { resolveCurrentLocation } from '../helpers/current-location.helper';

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

  /** First-time customer + chart creation for a user during onboarding completion. */
  async bootstrap(
    userId: string,
    birth: BootstrapBirthInput,
  ): Promise<CustomerChartRef> {
    assertExactlyOneOwner(userId, undefined);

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
      mode: birth.mode,
    });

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
    const birthData = await this.em.findOne(
      BirthData,
      { ownerUserId: userId },
      { fields: ['ownerUserId', 'customerId', 'chartId'] },
    );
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

  /** Reads the exact verified natal chart currently linked to an authenticated user. */
  async getVerifiedChartRef(
    userId: string,
  ): Promise<Pick<CustomerChartRef, 'customerId' | 'chartId'>> {
    const birth = await this.em.findOne(
      BirthData,
      { ownerUserId: userId, timeVerified: true },
      { fields: ['customerId', 'chartId', 'birthTime'] },
    );
    if (!birth?.customerId || !birth.chartId || !birth.birthTime)
      throw new NotFoundException('Verified chart unavailable');
    return { customerId: birth.customerId, chartId: birth.chartId };
  }

  /** Use the owned natal location when the caller cannot share current coordinates. */
  async resolveCurrentLocation(
    userId: string,
    currentLatitude?: number,
    currentLongitude?: number,
  ): Promise<CurrentLocation> {
    const current = { currentLatitude, currentLongitude };
    const location = resolveCurrentLocation(current);
    if (location) return location;

    const birth = await this.em.findOne(
      BirthData,
      { ownerUserId: userId },
      { fields: ['latitude', 'longitude'] },
    );
    const fallback = resolveCurrentLocation(current, birth ?? undefined);
    if (!fallback) throw new AppException('VAL-001', 400);
    return fallback;
  }

  /** Refresh the owned chart snapshot, including Core's bilingual signatures. */
  async syncChart(
    userId: string,
    requestedLanguage?: Language,
    requestedMode?: 'vedic' | 'western',
  ): Promise<Required<CustomerChartRef>> {
    const birthData = await this.em.findOne(
      BirthData,
      { ownerUserId: userId },
      {
        fields: ['customerId', 'chartId', 'birthTime', 'timeVerified'],
      },
    );
    const owner = await this.em.findOne(
      User,
      { id: userId },
      { fields: ['accessMode'] },
    );
    if (
      owner?.accessMode !== 'life_map' ||
      birthData?.timeVerified !== true ||
      !birthData.birthTime
    ) {
      throw new AppException('AUTH-003', 401);
    }
    if (!birthData?.customerId || !birthData.chartId) {
      throw new AppException('RES-001', 404);
    }
    const { customerId, chartId } = birthData;
    const chart = await this.vedic
      .refreshChartSignatures(chartId)
      .catch((error: unknown) => {
        if (error instanceof VedicRestError) {
          throw new AppException('AI-001', 503);
        }
        throw error;
      });
    const count = chart.result.signatures?.length ?? 0;
    if (chart.id !== chartId || count < 2 || count > 5) {
      throw new AppException('AI-001', 503);
    }
    if (requestedMode && chart.result.mode !== requestedMode) {
      throw new AppException('VAL-001', 400);
    }

    // Keep network calls outside the lock, then prevent a late response from
    // replacing a chart reference changed by rectification or another sync.
    let chartResult = chart.result;
    await this.em.transactional(async (tx) => {
      const current = await tx.findOne(
        BirthData,
        { ownerUserId: userId },
        { lockMode: LockMode.PESSIMISTIC_WRITE, refresh: true },
      );
      if (!current) throw new AppException('RES-001', 404);
      if (current.chartId !== chartId || current.customerId !== customerId) {
        throw new AppException('RES-002', 409);
      }
      const user = await tx.findOne(
        User,
        { id: userId },
        { fields: ['language'], refresh: true },
      );
      const language =
        requestedLanguage ?? resolvePeriodLanguage(user?.language);
      chartResult = localizeChartPeriodMeanings(chart.result, language);
      current.chartId = chart.id;
      current.chartResult = chartResult;
      current.chartResultLanguage = language;
      current.chartResultExpiresAt = new Date(
        Date.now() + VEDIC_PERIOD_CACHE_TTL_MS,
      );
      await tx.flush();
    });
    return { customerId, chartId: chart.id, chartResult };
  }

  /**
   * Re-creates the chart with a rectified birth time and caches the new
   * `chartId` (called by `rectification`, Task 4, on apply/swap).
   *
   * `customerId` is self-healed here when missing — same fallback shape as
   * `getOrHeal`'s stale-id healing (`findOrCreateCustomer({ name: userId })`).
   * Unknown-time onboarding keeps a provisional midnight chart. Rectification
   * replaces it with a verified-time chart; legacy rows may still need their
   * first customer/chart created here.
   */
  async updateBirthTime(
    userId: string,
    newTime: UpdateBirthTimeInput,
    onChartChanged?: (em: EntityManager) => Promise<void>,
  ): Promise<CustomerChartRef> {
    const birthData = await this.em.findOne(BirthData, {
      ownerUserId: userId,
    });
    if (!birthData) {
      throw new NotFoundException(
        `No bootstrapped chart found for user ${userId}`,
      );
    }

    if (
      !birthData.birthDate ||
      !birthData.birthCity ||
      !birthData.timezone ||
      birthData.latitude == null ||
      birthData.longitude == null
    ) {
      throw new BadRequestException(
        'Birth data is incomplete for chart creation',
      );
    }

    let customerId = birthData.customerId;
    if (!customerId) {
      customerId = await this.vedic.findOrCreateCustomer({ name: userId });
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
      mode: newTime.mode,
    });

    // Keep Core work outside the lock. The chart write and caller's cache
    // invalidation share one commit, serialized with interpretation publication.
    return this.em.transactional(async (tx) => {
      const current = await tx.findOne(
        BirthData,
        { ownerUserId: userId },
        { lockMode: LockMode.PESSIMISTIC_WRITE, refresh: true },
      );
      if (!current) {
        throw new NotFoundException(
          `No bootstrapped chart found for user ${userId}`,
        );
      }
      const chartChanged = current.chartId !== chart.id;
      const user = await tx.findOne(
        User,
        { id: userId },
        { fields: ['language'], refresh: true },
      );
      const language = resolvePeriodLanguage(user?.language);
      current.customerId = customerId;
      current.birthTime = newTime.birthTime;
      current.chartId = chart.id;
      current.chartResult = localizeChartPeriodMeanings(chart.result, language);
      current.chartResultLanguage = language;
      current.chartResultExpiresAt = new Date(
        Date.now() + VEDIC_PERIOD_CACHE_TTL_MS,
      );
      current.timeVerified = true;
      await tx.flush();
      if (chartChanged) await onChartChanged?.(tx);

      return {
        customerId,
        chartId: chart.id,
        chartResult: current.chartResult,
      };
    });
  }
}
