import {
  Inject,
  Injectable,
  NotFoundException,
  Optional,
} from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';

import {
  ENTITLEMENT_READER,
  type EntitlementReader,
  type EntitlementTier,
} from '@common/security/entitlement-reader';
import { Language } from '@common/enums';
import { User } from '@/modules/users/entities/user.entity';
import { UserOnboarding } from '@/modules/onboarding/entities/user-onboarding.entity';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { CustomerChartResolverService } from '@/modules/identity/services/customer-chart-resolver.service';
import { LifeMapService } from '@/modules/life-map/services/life-map.service';
import { TransitNewsService } from './transit-news.service';
import { UpcomingTransitsService } from './upcoming-transits.service';
import {
  LifeMapChartResponseDto,
  TransitNewsEventsQueryDto,
  TransitNewsAspectsQueryDto,
  UpcomingTransitsResponseDto,
} from '../dto';
import { InterpretationDomain, TimeScope } from '@/modules/life-map/enums';
import { ConversationMode } from '@/modules/conversation/enums';
import { localizeChartSignatures } from '@/modules/vedic/helpers/chart-signatures.helper';

export type HeroKind = 'summary' | 'transit-news';

/** Shape returned by `getHero` — switches once the user has visited home. */
export interface HeroResponse {
  hero: HeroKind;
  content?: unknown;
  news?: unknown;
}

/** One tab entry in `getTabs` — `locked` reflects the user's tier gate. */
export interface HomeTab {
  key: string;
  locked: boolean;
}

/**
 * F10 home hero (Wave-2). First visit returns the life-map `summary`
 * interpretation for `today` and flips `USER.life_map_home_visited = true`. Every
 * later visit returns transit-news instead (no re-flip). The flag is the only
 * persistent state the home module owns — written here, not in a table of its own.
 */
@Injectable()
export class HomeService {
  constructor(
    private readonly em: EntityManager,
    private readonly lifeMap: LifeMapService,
    private readonly transitNews: TransitNewsService,
    private readonly upcomingTransits: UpcomingTransitsService,
    private readonly identity: CustomerChartResolverService,
    @Optional()
    @Inject(ENTITLEMENT_READER)
    private readonly entitlement: EntitlementReader | null,
  ) {}

  /**
   * First visit → summary interpretation (sets `life_map_home_visited`); later
   * visits → transit-news. Journal-mode users hit the `transit-news` branch
   * BEFORE the first-visit check runs (HIGH-15): `LifeMapService.getOrGenerate`
   * throws AUTH-003 for `accessMode === 'journal'` (REQ-INTP-001, no birth
   * chart), and since that throw happens before `lifeMapHomeVisited` is ever
   * flipped, falling through to the summary branch below 401s a journal-only
   * user on every single call to this endpoint, not just the first. Journal
   * mode has no verified birth chart — not an auth failure — so it gets a
   * reduced 200 (transit-news, which has no birth-chart/AUTH gate) instead.
   */
  async getHero(userId: string): Promise<HeroResponse> {
    const user = await this.em.findOne(User, { id: userId });
    if (!user) {
      throw new NotFoundException(`User ${userId} not found`);
    }

    if (user.accessMode === 'journal') {
      const news = await this.transitNews.getLatest(userId);
      return { hero: 'transit-news', news };
    }

    if (!user.lifeMapHomeVisited) {
      const interpretation = await this.lifeMap.getOrGenerate(userId, {
        domain: InterpretationDomain.SUMMARY,
        scope: TimeScope.DAY,
        date: new Date(),
      });
      user.lifeMapHomeVisited = true;
      await this.em.flush();
      return { hero: 'summary', content: interpretation };
    }

    const news = await this.transitNews.getLatest(userId);
    return { hero: 'transit-news', news };
  }

  /** Direct transit-news passthrough (same shape for all users; empty is OK). */
  getTransitNewsLatest(userId: string, mode?: ConversationMode) {
    return this.transitNews.getLatest(userId, mode);
  }

  /** Event-only transit-news passthrough — forwards event-scoped filters. */
  getTransitNewsEvents(userId: string, query: TransitNewsEventsQueryDto) {
    return this.transitNews.getEvents(userId, query);
  }

  /** Aspect-only transit-news passthrough — forwards aspect-scoped filters. */
  getTransitNewsAspects(userId: string, query: TransitNewsAspectsQueryDto) {
    return this.transitNews.getAspects(userId, query);
  }

  /** The user's upcoming transits for the Home orbit (empty is OK). */
  getUpcomingTransits(
    userId: string,
    language?: Language,
  ): Promise<UpcomingTransitsResponseDto> {
    return this.upcomingTransits.getUpcoming(userId, language);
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
  async getLifeMapChart(userId: string): Promise<LifeMapChartResponseDto> {
    const [birthData, user] = await Promise.all([
      this.em.findOne(
        BirthData,
        { ownerUserId: userId },
        { fields: ['chartResult'] },
      ),
      this.em.findOne(User, { id: userId }, { fields: ['language'] }),
    ]);
    const chartResult = birthData?.chartResult ?? null;
    return {
      chartResult,
      signatures: localizeChartSignatures(
        chartResult?.signatures,
        user?.language,
      ),
    };
  }

  /** Explicitly refresh Core's chart before returning the localized saved cards. */
  async syncLifeMapChart(userId: string): Promise<LifeMapChartResponseDto> {
    const { chartResult } = await this.identity.syncChart(userId);
    const user = await this.em.findOne(
      User,
      { id: userId },
      { fields: ['language'] },
    );
    return {
      chartResult,
      signatures: localizeChartSignatures(
        chartResult.signatures,
        user?.language,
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
