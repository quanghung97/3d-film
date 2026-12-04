import {
  HttpStatus,
  Inject,
  Injectable,
  NotFoundException,
  Optional,
} from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import { LockMode } from '@mikro-orm/core';

import {
  ENTITLEMENT_READER,
  type EntitlementReader,
  type EntitlementTier,
} from '@common/security/entitlement-reader';
import { Language } from '@common/enums';
import { AppException } from '@common/exceptions';
import { User } from '@/modules/users/entities/user.entity';
import { UserOnboarding } from '@/modules/onboarding/entities/user-onboarding.entity';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { CustomerChartResolverService } from '@/modules/identity/services/customer-chart-resolver.service';
import { UpcomingTransitsService } from './upcoming-transits.service';
import {
  FilmUpcomingResponseDto,
  LifeMapChartResponseDto,
  UpcomingTransitsResponseDto,
} from '../dto';
import { InterpretationDomain } from '@/modules/life-map/enums';
import { localizeChartSignatures } from '@/modules/vedic/helpers/chart-signatures.helper';
import { VEDIC_PERIOD_CACHE_TTL_MS } from '@/modules/vedic/constants';
import {
  localizeChartPeriodMeanings,
  resolvePeriodLanguage,
} from '@/modules/vedic/helpers/period-meanings.helper';
import {
  VedicRestClient,
  VedicRestError,
} from '@/modules/vedic/services/vedic-rest-client.service';

/** One tab entry in `getTabs` — `locked` reflects the user's tier gate. */
export interface HomeTab {
  key: string;
  locked: boolean;
}

@Injectable()
export class HomeService {
  constructor(
    private readonly em: EntityManager,
    private readonly upcomingTransits: UpcomingTransitsService,
    private readonly identity: CustomerChartResolverService,
    private readonly vedic: VedicRestClient,
    @Optional()
    @Inject(ENTITLEMENT_READER)
    private readonly entitlement: EntitlementReader | null,
  ) {}

  /** The user's upcoming transits for the Home orbit (empty is OK). */
  getUpcomingTransits(
    userId: string,
    language?: Language,
  ): Promise<UpcomingTransitsResponseDto> {
    return this.upcomingTransits.getUpcoming(userId, language);
  }

  async getFilmUpcomingTransits(
    userId: string,
    atUtcMs: number,
    language?: Language,
  ): Promise<FilmUpcomingResponseDto> {
    const asOf = new Date(atUtcMs).toISOString();
    const [cards, ephemeris] = await Promise.all([
      this.upcomingTransits.getFilmCards(userId, asOf, language),
      this.vedic.readSkyEphemeris({ atUtcMs, includeTimeline: false }),
    ]);
    const sky = ephemeris.samples?.[0];
    if (
      ephemeris.frame !== 'geocentric-ecliptic' ||
      ephemeris.zodiac !== 'lahiri' ||
      ephemeris.samples?.length !== 1 ||
      sky?.utcMs !== atUtcMs
    ) {
      throw new AppException('AI-001', HttpStatus.SERVICE_UNAVAILABLE);
    }
    return { cards, asOf, empty: cards.length === 0, sky };
  }

  /**
   * Gate-only tab gating. Free tier locks every tab except `summary` + the
   * user's `selected_interest`; Pro unlocks all six. No spend — just reads the
   * tier. Returns the six life-map domains with a `locked` flag.
   */
  async getTabs(userId: string): Promise<HomeTab[]> {
    const user = await this.em.findOne(User, { id: userId });
    if (!user) {
      throw new NotFoundException(`User ${userId} not found`);
    }

    const tier = await this.resolveTier(userId);
    const isFree = tier !== 'pro';

    const selectedInterest = await this.resolveSelectedInterest(userId);

    // Free may open only `summary` + exactly one `selected_interest`. Pro
    // opens everything, so the allow-set is irrelevant when not free.
    const allowed = new Set<string>([InterpretationDomain.SUMMARY]);
    if (selectedInterest) {
      allowed.add(selectedInterest);
    }

    return Object.values(InterpretationDomain).map((key) => ({
      key,
      locked: isFree ? !allowed.has(key) : false,
    }));
  }

  /** Reads the chart persisted by identity for the Life Map detail sheet. */
  async getLifeMapChart(
    userId: string,
    requestedLanguage?: Language,
    requestedMode?: 'vedic' | 'western',
  ): Promise<LifeMapChartResponseDto> {
    const [birthData, user] = await Promise.all([
      this.em.findOne(
        BirthData,
        { ownerUserId: userId },
        {
          fields: [
            'customerId',
            'chartId',
            'chartResult',
            'chartResultExpiresAt',
            'chartResultLanguage',
            'birthTime',
            'timeVerified',
          ],
        },
      ),
      this.em.findOne(
        User,
        { id: userId },
        { fields: ['language', 'accessMode'] },
      ),
    ]);
    if (!user || !birthData) {
      return { chartResult: null, signatures: [] };
    }
    const canReadSignatures =
      user.accessMode === 'life_map' &&
      birthData.timeVerified === true &&
      Boolean(birthData.birthTime);
    let language = requestedLanguage ?? resolvePeriodLanguage(user?.language);
    let chartResult = birthData?.chartResult ?? null;
    if (
      requestedMode &&
      chartResult?.mode &&
      chartResult.mode !== requestedMode
    ) {
      throw new AppException('VAL-001', 400);
    }
    if (birthData?.chartId && !this.isChartSnapshotFresh(birthData, language)) {
      const { chartId, customerId } = birthData;
      const chart = await this.vedic
        .getChart(chartId)
        .catch((error: unknown) => {
          if (error instanceof VedicRestError)
            throw new AppException('AI-001', 503);
          throw error;
        });
      if (chart.id !== chartId) throw new AppException('AI-001', 503);
      if (requestedMode && chart.result.mode !== requestedMode) {
        throw new AppException('VAL-001', 400);
      }
      const projection = canReadSignatures
        ? chart.result
        : { ...chart.result, signatures: [] };
      chartResult = await this.em.transactional(async (tx) => {
        const current = await tx.findOne(
          BirthData,
          { ownerUserId: userId },
          { lockMode: LockMode.PESSIMISTIC_WRITE, refresh: true },
        );
        if (!current) throw new AppException('RES-001', 404);
        if (current.chartId !== chartId || current.customerId !== customerId) {
          throw new AppException('RES-002', 409);
        }
        const currentUser = await tx.findOne(
          User,
          { id: userId },
          { fields: ['language'], refresh: true },
        );
        language =
          requestedLanguage ?? resolvePeriodLanguage(currentUser?.language);
        // A concurrent read or explicit sync may have already saved a newer snapshot.
        if (this.isChartSnapshotFresh(current, language)) {
          if (requestedMode && current.chartResult!.mode !== requestedMode) {
            throw new AppException('VAL-001', 400);
          }
          return current.chartResult!;
        }
        current.chartResult = localizeChartPeriodMeanings(projection, language);
        current.chartResultLanguage = language;
        current.chartResultExpiresAt = new Date(
          Date.now() + VEDIC_PERIOD_CACHE_TTL_MS,
        );
        await tx.flush();
        return current.chartResult;
      });
    }
    if (chartResult && !canReadSignatures) {
      chartResult = { ...chartResult, signatures: [] };
    }
    return {
      chartResult,
      signatures: localizeChartSignatures(chartResult?.signatures, language),
    };
  }

  private isChartSnapshotFresh(
    birthData: Pick<
      BirthData,
      'chartResult' | 'chartResultExpiresAt' | 'chartResultLanguage'
    >,
    language: Language,
  ): boolean {
    return Boolean(
      birthData.chartResult?.mode &&
      birthData.chartResultExpiresAt &&
      birthData.chartResultLanguage === language &&
      birthData.chartResultExpiresAt.getTime() > Date.now(),
    );
  }

  /** Explicitly refresh Core's chart before returning the localized saved cards. */
  async syncLifeMapChart(
    userId: string,
    requestedLanguage?: Language,
    requestedMode?: 'vedic' | 'western',
  ): Promise<LifeMapChartResponseDto> {
    const { chartResult } = await this.identity.syncChart(
      userId,
      requestedLanguage,
      requestedMode,
    );
    const user = await this.em.findOne(
      User,
      { id: userId },
      { fields: ['language'] },
    );
    return {
      chartResult,
      signatures: localizeChartSignatures(
        chartResult.signatures,
        requestedLanguage ?? user?.language,
      ),
    };
  }

  /** Resolve the tier through the entitlement reader; fails safe to 'free' when
   *  the reader is unbound or throws (mirrors life-map.service.ts). */
  private async resolveTier(userId: string): Promise<EntitlementTier> {
    return (await this.entitlement?.getTier(userId)) ?? 'free';
  }

  /** Loads the user's `selected_interest` (lives on the onboarding row). */
  private async resolveSelectedInterest(
    userId: string,
  ): Promise<string | null> {
    const onboarding = await this.em.findOne(UserOnboarding, { userId });
    return onboarding?.selectedInterest ?? null;
  }
}
