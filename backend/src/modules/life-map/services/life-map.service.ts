import {
  Injectable,
  Inject,
  Optional,
  NotFoundException,
} from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import type {
  DeepDiveEvent,
  DeepDiveRequest,
  PersonaId,
} from 'public-vedic-sdk';

import { AppException } from '@common/exceptions';
import {
  ENTITLEMENT_READER,
  type EntitlementReader,
  type EntitlementTier,
} from '@common/security/entitlement-reader';
import { PaginationQueryDto, PaginatedResponseDto } from '@common/dto';
import { paginate } from '@common/helpers';
import { NotificationType } from '@common/enums';
import { User } from '@/modules/users/entities/user.entity';
import { CustomerChartResolverService } from '@/modules/identity/services/customer-chart-resolver.service';
import { VedicGrpcClient } from '@/modules/vedic/services/vedic-grpc-client.service';
import { NotificationService } from '@/modules/notifications/services/notification.service';
import { UserOnboarding } from '@/modules/onboarding/entities/user-onboarding.entity';

import { Interpretation } from '../entities/interpretation.entity';
import { AhaMoment } from '../entities/aha-moment.entity';
import { InterpretationDomain, TimeScope, LifeMapMode } from '../enums';
import { InterpretationSummaryDto } from '../dto';
import { DOMAIN_TOPIC_MAP, LIFE_MAP_PERSONA_ID } from '../constants';

/** Arguments for a cached-or-generated interpretation lookup. */
export interface GetInterpretationArgs {
  domain: InterpretationDomain;
  scope: TimeScope;
  date: Date;
  /** Astrology-system axis; defaults to VEDIC when omitted (backward compatible). */
  mode?: LifeMapMode;
  /** Personal-agent voice; defaults to LIFE_MAP_PERSONA_ID when omitted. */
  personaId?: PersonaId;
  /** LLM response language; defaults to the user profile language when omitted. */
  language?: string;
}

/**
 * F05 life-map interpretations + AHA_MOMENT (Wave-2).
 *
 *   - `getOrGenerate` — returns the cached interpretation when present, else
 *     generates one via the core-vedic deep-dive stream, persists it
 *     (encrypted), and returns it. Gated by access mode + entitlement tier
 *     (gate only — no spend). A engine failure surfaces AI-001 and writes no row.
 *   - `generateAhaMoment` — idempotent one-shot issued on onboarding-complete /
 *     rectification-apply. Never throws to its caller (the trigger swallows
 *     errors) but is itself isolated here.
 */
@Injectable()
export class LifeMapService {
  constructor(
    private readonly em: EntityManager,
    private readonly vedic: VedicGrpcClient,
    private readonly identity: CustomerChartResolverService,
    private readonly notifications: NotificationService,
    @Optional()
    @Inject(ENTITLEMENT_READER)
    private readonly entitlement: EntitlementReader | null,
  ) {}

  /**
   * Cached-or-generate. Throws AUTH-003 for journal-mode / out-of-scope Free
   * requests. Returns the (decrypted) interpretation content.
   */
  async getOrGenerate(
    userId: string,
    args: GetInterpretationArgs,
  ): Promise<Interpretation> {
    const user = await this.em.findOne(User, { id: userId });
    if (!user) {
      throw new NotFoundException(`User ${userId} not found`);
    }

    // Gate only — no spend. Used purely to decide Free-tier domain scope below.
    const tier = await this.resolveTier(userId);

    // REQ-INTP-001 — journal-mode (no verified birth time) cannot read the
    // life map at all.
    if (user.accessMode === 'journal') {
      throw new AppException('AUTH-003', 401);
    }

    // REQ-INTP-002 — Free sees only `summary` + exactly one `selected_interest`.
    // selected_interest lives on the UserOnboarding row (loaded once here).
    if (tier === 'free') {
      const onboarding = await this.em.findOne(UserOnboarding, { userId });
      const selectedInterest = onboarding?.selectedInterest;
      const allowed =
        args.domain === InterpretationDomain.SUMMARY ||
        selectedInterest === args.domain;
      if (!allowed) {
        throw new AppException('AUTH-003', 401);
      }
    }

    const style = user.preferredInterpretationStyle;
    const length = user.preferredInterpretationLength;
    // Defaults to VEDIC when the client omits `mode` (backward compatible).
    const mode = args.mode ?? LifeMapMode.VEDIC;
    // Personal-agent voice; defaults to LIFE_MAP_PERSONA_ID when the client
    // omits it (backward compatible). Normalized up-front so the cache key and
    // the engine call agree on one concrete value per request.
    const personaId = args.personaId ?? LIFE_MAP_PERSONA_ID;
    // LLM response language; defaults to the profile language when the client
    // omits it (backward compatible). Normalized up-front so the cache key and
    // the engine call agree on one concrete value per request.
    const language = args.language ?? user.language;

    // Cache hit — deterministic unique key covers
    // (user,domain,scope,date,mode,style,length,personaId,language).
    const cached = await this.em.findOne(Interpretation, {
      userId,
      domain: args.domain,
      timeScope: args.scope,
      scopeDate: args.date,
      mode,
      interpretationStyle: style,
      interpretationLength: length,
      personaId,
      language,
    });
    if (cached) {
      return cached;
    }

    const content = await this.generateDeepDive({
      userId,
      user,
      topic: DOMAIN_TOPIC_MAP[args.domain],
      style,
      length,
      mode,
      personaId,
      language,
      scopeContext: this.buildScopeContext(args.domain, args.scope, args.date),
    });

    const now = new Date();
    const interpretation = this.em.create(
      Interpretation,
      {
        userId,
        domain: args.domain,
        timeScope: args.scope,
        scopeDate: args.date,
        mode,
        interpretationStyle: style,
        interpretationLength: length,
        personaId,
        language,
        content,
        sourceCycle: null,
        generatedAt: now,
      },
      { partial: true },
    );
    this.em.persist(interpretation);
    await this.em.flush();
    return interpretation;
  }

  /**
   * GET /interpretations/history — paginated list of the caller's cached
   * interpretations (history). Newest `scopeDate` first. `content` is omitted
   * (see InterpretationSummaryDto) — fetch the full row via `GET /interpretations`
   * by key when needed. The list reflects whatever was already generated, so
   * Free/journal gating doesn't need re-applying here.
   */
  async listInterpretations(
    userId: string,
    query: PaginationQueryDto,
  ): Promise<PaginatedResponseDto<InterpretationSummaryDto>> {
    const result = await paginate(this.em, Interpretation, { userId }, query, {
      orderBy: { scopeDate: 'DESC', id: 'ASC' },
    });
    return new PaginatedResponseDto<InterpretationSummaryDto>(
      result.data.map((i) => InterpretationSummaryDto.fromEntity(i)),
      result.meta,
    );
  }

  /**
   * Idempotent AHA_MOMENT generation. Returns early (no-op) when
   * `users.aha_consumed` is already true. Otherwise generates a beginner-friendly
   * brief deep-dive on the user's selected interest, persists the (encrypted)
   * `AhaMoment`, flags the user, and notifies `AHA_MOMENT_READY`.
   *
   * Does NOT swallow its own errors — the fire-and-forget caller (onboarding /
   * rectification) is responsible for that isolation.
   */
  async generateAhaMoment(userId: string): Promise<AhaMoment | null> {
    const user = await this.em.findOne(User, { id: userId });
    if (!user) {
      throw new NotFoundException(`User ${userId} not found`);
    }

    // Idempotency guard — second call is a no-op.
    if (user.ahaConsumed) {
      return null;
    }

    const onboarding = await this.em.findOne(UserOnboarding, { userId });
    const selectedInterest = onboarding?.selectedInterest;
    const topic =
      selectedInterest != null
        ? (DOMAIN_TOPIC_MAP[selectedInterest as InterpretationDomain] ??
          DOMAIN_TOPIC_MAP[InterpretationDomain.SUMMARY])
        : DOMAIN_TOPIC_MAP[InterpretationDomain.SUMMARY];

    const content = await this.generateDeepDive({
      userId,
      user,
      topic,
      style: 'beginner_friendly',
      length: 'brief',
      mode: LifeMapMode.VEDIC,
    });

    const now = new Date();
    const aha = this.em.create(
      AhaMoment,
      { userId, content, issuedAt: now },
      { partial: true },
    );
    this.em.persist(aha);

    user.ahaConsumed = true;
    await this.em.flush();

    await this.notifications.sendToUser({
      userId,
      type: NotificationType.AHA_MOMENT_READY,
      titleKey: 'notification.aha.title',
      bodyKey: 'notification.aha.body',
    });

    return aha;
  }

  // --- helpers ---------------------------------------------------------------

  /** Resolve the tier through the optional entitlement reader (fails safe to 'free'). */
  private async resolveTier(userId: string): Promise<EntitlementTier> {
    return (await this.entitlement?.getTier(userId)) ?? 'free';
  }

  /** Folds the requested date + scope into the prompt context (the SDK has NO
   *  date param — REQ-INTP scope handling). Prepended instruction text only. */
  private buildScopeContext(
    domain: InterpretationDomain,
    scope: TimeScope,
    date: Date,
  ): string {
    const iso = date.toISOString().slice(0, 10);
    return `Focus this ${scope} interpretation for the ${domain} domain on the period beginning ${iso}.`;
  }

  /**
   * Streams a deep-dive from the engine, accumulating `text_delta` events into
   * the full text. A transport/auth failure throws `JyotishError` out of the
   * `for await…of` loop — mapped to AI-001 here; the caller writes NO row.
   */
  private async generateDeepDive(params: {
    userId: string;
    user: User;
    topic: string;
    style: string;
    length: string;
    mode: LifeMapMode;
    /** Personal-agent voice; defaults to LIFE_MAP_PERSONA_ID. */
    personaId?: PersonaId;
    /** LLM response language; defaults to the user profile language. */
    language?: string;
    scopeContext?: string;
  }): Promise<string> {
    const { userId, user, topic, mode, personaId, language, scopeContext } =
      params;

    const ref = await this.identity.getOrHeal(userId);
    // The engine's `DeepDiveRequest.mode` is the astrology-system axis
    // ('vedic' | 'western') — it has NO prose-style concept, so the user's
    // `preferredInterpretationStyle`/`length` stay lifelight-side caching
    // metadata (persisted on Interpretation) and must NOT be forwarded as
    // `mode`. `mode` is now user-selectable (default VEDIC) per the DTO.
    const engineMode: DeepDiveRequest['mode'] = mode;

    const request: DeepDiveRequest = {
      topic,
      // `customerId` resolves the subject's chart in the engine; `getOrHeal`
      // returns `{customerId, chartId}` — use the customer id, not the chart id.
      customerId: ref.customerId,
      mode: engineMode,
      // User-selected persona (from the listPersonas catalog) when supplied,
      // else the life-map default voice. The AHA path omits it → default.
      personaId: personaId ?? LIFE_MAP_PERSONA_ID,
      currentTimezone: user.timezone,
      // Forward the user's chosen language (or, absent that, the profile
      // language) so the engine replies in-language. The engine resolves the
      // ISO code to a full name via `resolveLanguageName`. The AHA path omits
      // it → falls back to the profile language here.
      language: language ?? user.language,
    };

    let fullText = '';
    try {
      const stream: AsyncIterable<DeepDiveEvent> = this.vedic.deepDive(request);
      for await (const ev of stream) {
        if (ev.kind === 'text_delta') {
          fullText += ev.event.content;
        }
      }
    } catch {
      // grpc-error-thrown — engine transport/auth failure. Map to AI-001 and
      // leave the caller to surface it (no row written).
      throw new AppException('AI-001', 503);
    }

    // If a scope context was supplied (interpretation path), fold it in as a
    // leading instruction. AHA moments omit it (no date framing).
    if (scopeContext) {
      fullText = `${scopeContext}\n\n${fullText}`;
    }
    return fullText;
  }
}
