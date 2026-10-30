import { createHash } from 'node:crypto';
import {
  Injectable,
  Inject,
  Optional,
  NotFoundException,
} from '@nestjs/common';
import { EntityManager, LockMode } from '@mikro-orm/postgresql';
import { UniqueConstraintViolationException } from '@mikro-orm/core';
import { I18nService } from 'nestjs-i18n';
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
import { PaginatedResponseDto } from '@common/dto';
import { paginate } from '@common/helpers';
import { advisoryLockKeys } from '@common/sqs/helpers';
import { NotificationType } from '@common/enums';
import { User } from '@/modules/users/entities/user.entity';
import { CustomerChartResolverService } from '@/modules/identity/services/customer-chart-resolver.service';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import type { CustomerChartRef } from '@/modules/identity/interfaces';
import { VedicGrpcClient } from '@/modules/vedic/services/vedic-grpc-client.service';
import { VedicRestError } from '@/modules/vedic/services/vedic-rest-client.service';
import { NotificationService } from '@/modules/notifications/services/notification.service';
import { UserOnboarding } from '@/modules/onboarding/entities/user-onboarding.entity';

import { Interpretation } from '../entities/interpretation.entity';
import { LifeMapGenerationLeaseService } from './life-map-generation-lease.service';
import { AhaMoment } from '../entities/aha-moment.entity';
import { InterpretationDomain, TimeScope, LifeMapMode } from '../enums';
import { InterpretationLength } from '@/modules/onboarding/enums';
import { InterpretationSummaryDto, ListInterpretationsQueryDto } from '../dto';
import { DOMAIN_TOPIC_MAP, LIFE_MAP_PERSONA_ID } from '../constants';

/** Arguments for a cached-or-generated interpretation lookup. */
export interface GetInterpretationArgs {
  domain: InterpretationDomain;
  /** Accepted for legacy clients; each domain reuses its original chart reading. */
  scope?: TimeScope;
  date?: Date;
  /** Astrology-system axis for a first generation; defaults to Western. */
  mode?: LifeMapMode;
  /** Accepted for compatibility; generation always uses LIFE_MAP_PERSONA_ID. */
  personaId?: PersonaId;
  /** LLM response language; defaults to the user profile language when omitted. */
  language?: string;
}

type InterpretationTextDeltaHandler = (content: string) => void | Promise<void>;

/** Collapses the engine's duplicated ATX prefix without changing code fences. */
function normalizeDuplicateAtxHeadingMarkers(markdown: string): string {
  const lines = markdown.split('\n');
  let fenceCharacter: '`' | '~' | null = null;
  let fenceLength = 0;

  for (let index = 0; index < lines.length; index += 1) {
    const line = lines[index];
    const fence = /^ {0,3}(`{3,}|~{3,})/.exec(line);

    if (fenceCharacter != null) {
      if (
        fence != null &&
        fence[1][0] === fenceCharacter &&
        fence[1].length >= fenceLength &&
        line.slice(fence[0].length).trim().length === 0
      ) {
        fenceCharacter = null;
      }
      continue;
    }

    if (fence != null) {
      fenceCharacter = fence[1][0] as '`' | '~';
      fenceLength = fence[1].length;
      continue;
    }

    lines[index] = line.replace(/^( {0,3}#{1,6})[ \t]+\1[ \t]+(?=\S)/, '$1 ');
  }

  return lines.join('\n');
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
  private readonly generations = new Map<string, Promise<Interpretation>>();

  constructor(
    private readonly em: EntityManager,
    private readonly vedic: VedicGrpcClient,
    private readonly identity: CustomerChartResolverService,
    private readonly notifications: NotificationService,
    @Optional()
    @Inject(ENTITLEMENT_READER)
    private readonly entitlement: EntitlementReader | null,
    private readonly i18n: I18nService,
    private readonly generationLease: LifeMapGenerationLeaseService,
  ) {}

  /**
   * Cached-or-generate. Throws AUTH-003 without a verified birth time or for
   * out-of-scope Free requests. Returns the (decrypted) interpretation content.
   */
  async getOrGenerate(
    userId: string,
    args: GetInterpretationArgs,
    onTextDelta?: InterpretationTextDeltaHandler,
  ): Promise<Interpretation> {
    const user = await this.em.findOne(User, { id: userId });
    if (!user) {
      throw new NotFoundException(`User ${userId} not found`);
    }

    // Saved verified birth data is authoritative, including after rectification.
    // Check before reading any previously generated personalized content.
    if (!(await this.canReadLifeMap(user))) {
      throw new AppException('AUTH-003', 401);
    }

    // Gate only — no spend. Used purely to decide Free-tier domain scope below.
    const tier = await this.resolveTier(userId);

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
    // HIGH-11: don't trust the persisted preference at face value — the length
    // cap is a tier property (REQ-ONBD-005: Free = 'brief' only) and must be
    // re-checked HERE, at generate-time, not just when the preference was set.
    // A Pro user who chose 'balanced'/'deep' and later downgrades to
    // Free must not keep generating non-brief content off the stale stored
    // value — `tier` was already resolved above for the domain-scope gate, so
    // reuse it (isPremium ⟺ tier !== 'free', same underlying subscription read
    // as EntitlementService.isPremium/getTier).
    const length =
      user.preferredInterpretationLength !== InterpretationLength.BRIEF &&
      tier === 'free'
        ? InterpretationLength.BRIEF
        : user.preferredInterpretationLength;
    // New readings default to Western when the caller omits `mode`.
    const mode = args.mode ?? LifeMapMode.WESTERN;
    const personaId = LIFE_MAP_PERSONA_ID;
    // New generations use the requested language or the profile default.
    const language = args.language ?? user.language;
    const cacheIdentity = {
      userId,
      domain: args.domain,
    };
    // Reuse the newest topic across every rendering preference and legacy scope.
    // The existing (userId, domain, scopeDate) index supports this bounded lookup.
    const cacheOptions = {
      orderBy: {
        scopeDate: 'DESC',
        generatedAt: 'DESC',
        id: 'DESC',
      } as const,
    };
    const readCache = async (em: EntityManager) => {
      const latest = await em.findOne(
        Interpretation,
        cacheIdentity,
        cacheOptions,
      );
      if (!latest || latest.content?.trim()) return latest;
      // Content is encrypted in SQL. Inspect legacy variants in bounded pages
      // before repairing a blank row, so an existing answer never calls Core.
      const limit = 50;
      for (let offset = 0; ; offset += limit) {
        const page = await em.find(Interpretation, cacheIdentity, {
          ...cacheOptions,
          limit,
          offset,
        });
        const complete = page.find((row) => row.content?.trim());
        if (complete) return complete;
        if (page.length < limit) return latest;
      }
    };
    const cached = await readCache(this.em);
    const repairEmptyCache = cached != null && !cached.content?.trim();
    let repairCandidate = repairEmptyCache ? cached : null;
    if (!repairEmptyCache && cached) {
      if (cached.timeScope !== TimeScope.ALL_TIME && cached.scopeDate) {
        await this.stripLegacyScopeContext(cached, language, cached.scopeDate);
      }
      return cached;
    }

    // Pin the source locally on a cache miss; only the generation owner needs
    // to resolve/heal the customer through Core. Rectification clears readings
    // atomically with the chart change.
    const source = await this.em.findOne(
      BirthData,
      { ownerUserId: userId },
      { fields: ['chartId'], refresh: true },
    );
    if (!source?.chartId) {
      throw new NotFoundException(
        `No bootstrapped chart found for user ${userId}`,
      );
    }
    const sourceChartId = source.chartId;
    const key = createHash('sha256')
      .update(JSON.stringify({ ...cacheIdentity, chartId: sourceChartId }))
      .digest('hex');
    const pending = this.generations.get(key);
    if (pending) {
      const shared = await pending;
      // Each SSE request owns its callback. Followers replay after completion.
      if (onTextDelta) await onTextDelta(shared.content);
      return shared;
    }
    let streamed = false;
    const generation = this.generationLease
      .run(
        key,
        async (em) => {
          const current = await readCache(em);
          if (!current?.content?.trim()) {
            // Rectification can remove the initial blank row before chart pinning.
            // Only repair the row that still exists when this owner rechecks.
            repairCandidate = current;
            return null;
          }
          if (current.timeScope !== TimeScope.ALL_TIME && current.scopeDate)
            await this.stripLegacyScopeContext(
              current,
              language,
              current.scopeDate,
              em,
            );
          return current;
        },
        async (signal) => {
          // Only the lease owner contacts Core, after checking durable results.
          const chartRef = await this.resolveChartRef(userId);
          if (chartRef.chartId !== sourceChartId) {
            throw new AppException('AI-001', 503);
          }
          return normalizeDuplicateAtxHeadingMarkers(
            await this.generateDeepDive(
              {
                user,
                topic: DOMAIN_TOPIC_MAP[args.domain],
                style: repairCandidate
                  ? repairCandidate.interpretationStyle
                  : style,
                length: repairCandidate
                  ? repairCandidate.interpretationLength
                  : length,
                mode: repairCandidate ? repairCandidate.mode : mode,
                language: repairCandidate
                  ? (repairCandidate.language ?? language)
                  : language,
                chartRef,
              },
              onTextDelta
                ? async (content) => {
                    streamed = true;
                    await onTextDelta(content);
                  }
                : undefined,
              signal,
            ),
          );
        },
        async (em, content) => {
          // Serialize publication with chart updates. A change committed while
          // the provider was running invalidates this answer before any write.
          const source = await em.findOne(
            BirthData,
            { ownerUserId: userId },
            {
              fields: ['chartId'],
              refresh: true,
              lockMode: LockMode.PESSIMISTIC_READ,
            },
          );
          if (source?.chartId !== sourceChartId) {
            throw new AppException('AI-001', 503);
          }
          const now = new Date();
          // Repair an invalid cached row in place so its unique key cannot keep
          // winning retries with an empty answer. Valid history remains append-only.
          if (repairCandidate) {
            const current = await em.findOne(
              Interpretation,
              { id: repairCandidate.id },
              { lockMode: LockMode.PESSIMISTIC_WRITE, refresh: true },
            );
            if (current) {
              if (!current.content?.trim()) {
                current.content = content;
                current.generatedAt = now;
                await em.flush();
              }
              return current;
            }
          }
          const scopeDate = new Date(
            Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), now.getUTCDate()),
          );
          const interpretation = em.create(
            Interpretation,
            {
              userId,
              domain: args.domain,
              timeScope: TimeScope.ALL_TIME,
              scopeDate,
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
          em.persist(interpretation);
          await em.flush();
          return interpretation;
        },
      )
      .catch(async (error: unknown) => {
        if (error instanceof UniqueConstraintViolationException) {
          // Older replicas may still publish without taking the new lease.
          // A unique conflict aborts its transaction; re-read on a fresh fork.
          const existing = await readCache(this.em.fork());
          if (existing?.content?.trim()) {
            return existing;
          }
        }
        throw error;
      });
    this.generations.set(key, generation);
    try {
      const result = await generation;
      if (onTextDelta && !streamed) await onTextDelta(result.content);
      return result;
    } finally {
      this.generations.delete(key);
    }
  }

  /** Drops derived readings in the same transaction as a changed source chart. */
  async invalidateInterpretations(
    userId: string,
    em: EntityManager = this.em,
  ): Promise<void> {
    await em.nativeDelete(Interpretation, { userId });
  }

  /**
   * GET /interpretations/history — paginated list of the caller's cached
   * interpretations (history). Newest `scopeDate` first. `content` is omitted
   * (see InterpretationSummaryDto) — fetch the full row via `GET /interpretations`
   * by key when needed. The list reflects whatever was already generated, so
   * Free/journal gating doesn't need re-applying here.
   *
   * #20/perf: an optional `domain` filter (additive — omitted = unchanged
   * cross-domain view) lets a caller that only wants one domain's history
   * hit `interpretations_user_id_domain_scope_date_index` `(userId, domain,
   * scopeDate)` exactly — `userId`+`domain` equality, `scopeDate` sort. The
   * unfiltered cross-domain case still can't use that index for the sort
   * (`domain` isn't pinned), but per-user row counts here are naturally
   * small (one reading per active domain plus legacy variants) and results
   * are already paginated, so this remains an accepted tradeoff.
   */
  async listInterpretations(
    userId: string,
    query: ListInterpretationsQueryDto,
  ): Promise<PaginatedResponseDto<InterpretationSummaryDto>> {
    const user = await this.em.findOne(
      User,
      { id: userId },
      { fields: ['id', 'accessMode'] },
    );
    if (!user || !(await this.canReadLifeMap(user))) {
      throw new AppException('AUTH-003', 401);
    }
    const result = await paginate(
      this.em,
      Interpretation,
      { userId, ...(query.domain ? { domain: query.domain } : {}) },
      query,
      { orderBy: { scopeDate: 'DESC', id: 'ASC' } },
    );
    return new PaginatedResponseDto<InterpretationSummaryDto>(
      result.data.map((i) => InterpretationSummaryDto.fromEntity(i)),
      result.meta,
    );
  }

  /**
   * Idempotent AHA_MOMENT generation. Returns early (no-op) when
   * `users.aha_consumed` is already true, or without a saved verified birth time.
   * Otherwise reuses the chart-bound reading for the user's
   * selected interest, persists the (encrypted) `AhaMoment`, flags the user, and
   * notifies `AHA_MOMENT_READY`.
   *
   * Does NOT swallow its own errors — the fire-and-forget caller (onboarding /
   * rectification) is responsible for that isolation.
   */
  async generateAhaMoment(userId: string): Promise<AhaMoment | null> {
    const user = await this.em.findOne(User, { id: userId });
    if (!user) {
      throw new NotFoundException(`User ${userId} not found`);
    }

    // Idempotency guard — second call is a no-op. Re-checked under the
    // advisory lock below, which is what actually closes the concurrent race
    // (#7) — this is just the cheap early exit for the common case.
    if (user.ahaConsumed) {
      return null;
    }

    // Automatic onboarding/rectification work must not generate a reading from
    // an unknown-time legacy chart, even when its reference is still saved.
    if (!(await this.canReadLifeMap(user))) {
      return null;
    }

    const onboarding = await this.em.findOne(UserOnboarding, { userId });
    const selectedInterest = onboarding?.selectedInterest;
    const domain =
      selectedInterest != null &&
      DOMAIN_TOPIC_MAP[selectedInterest as InterpretationDomain] != null
        ? (selectedInterest as InterpretationDomain)
        : InterpretationDomain.SUMMARY;

    // Generated BEFORE acquiring the lock/opening the transaction below — a
    // deep-dive engine call is a slow outbound network round trip, and
    // holding a DB row lock across it would replicate the same
    // lock-across-network-call issue onboarding consent avoids.
    const { content } = await this.getOrGenerate(userId, { domain });

    // #7 — the pre-check above is check-then-act: two concurrent first calls
    // can both pass it, reuse the shared reading, and each create an AhaMoment +
    // send a duplicate push. Serialize the re-check + write with a
    // transactional advisory lock, same pattern as
    // auth.service.ts's unlink() / rectification.service.ts's apply().
    const now = new Date();
    let aha: AhaMoment | null = null;
    await this.em.transactional(async (tx) => {
      const [lockA, lockB] = advisoryLockKeys(`aha-moment:${userId}`);
      await tx
        .getConnection()
        .execute(
          'select pg_advisory_xact_lock(?, ?)',
          [lockA, lockB],
          'all',
          tx.getTransactionContext(),
        );

      const freshUser = await tx.findOne(User, { id: userId });
      if (!freshUser || freshUser.ahaConsumed) {
        // Lost the race — a concurrent call already committed.
        // The shared interpretation remains available; this caller skips
        // creating a duplicate AhaMoment or notification.
        return;
      }

      aha = tx.create(
        AhaMoment,
        { userId, content, issuedAt: now },
        { partial: true },
      );
      tx.persist(aha);
      freshUser.ahaConsumed = true;
      await tx.flush();
    });

    if (!aha) {
      return null;
    }

    await this.notifications.sendToUser({
      userId,
      type: NotificationType.AHA_MOMENT_READY,
      titleKey: `notifications.${NotificationType.AHA_MOMENT_READY}.title`,
      bodyKey: `notifications.${NotificationType.AHA_MOMENT_READY}.body`,
    });

    return aha;
  }

  // --- helpers ---------------------------------------------------------------

  /** Uses saved birth data so rectification can upgrade an unknown-time account. */
  private async canReadLifeMap(
    user: Pick<User, 'id' | 'accessMode'>,
  ): Promise<boolean> {
    if (user.accessMode !== 'life_map') return false;
    const birthData = await this.em.findOne(
      BirthData,
      { ownerUserId: user.id },
      { fields: ['birthTime', 'timeVerified'] },
    );
    return birthData?.timeVerified === true && Boolean(birthData.birthTime);
  }

  /** Resolve the tier through the optional entitlement reader (fails safe to 'free'). */
  private async resolveTier(userId: string): Promise<EntitlementTier> {
    return (await this.entitlement?.getTier(userId)) ?? 'free';
  }

  /** Rebuilds the old prefix so it can be removed from cached content. */
  private buildLegacyScopeContext(
    domain: InterpretationDomain,
    scope: TimeScope,
    date: Date,
    language: string,
  ): string {
    const iso = date.toISOString().slice(0, 10);
    const translateFor = (lang: string): string => {
      const scopeLabel = this.i18n.translate<string, string>(
        `life-map.scopes.${scope}`,
        { lang },
      );
      const domainLabel = this.i18n.translate<string, string>(
        `life-map.domains.${domain}`,
        { lang },
      );
      return this.i18n.translate<string, string>('life-map.scope-context', {
        lang,
        args: { scope: scopeLabel, domain: domainLabel, date: iso },
      });
    };

    return translateFor(language);
  }

  /**
   * Existing cached rows can contain the old scope prefix or unresolved
   * interpolation placeholders. Remove that paragraph on a cache hit.
   */
  private async stripLegacyScopeContext(
    interpretation: Interpretation,
    language: string,
    scopeDate: Date,
    em: EntityManager = this.em,
  ): Promise<void> {
    let content = interpretation.content;
    const separatorIndex = content.indexOf('\n\n');
    if (separatorIndex !== -1) {
      const cachedContext = content.slice(0, separatorIndex);
      const hasUnresolvedPlaceholder = /\{\{?(?:scope|domain|date)\}\}?/.test(
        cachedContext,
      );
      const hasLegacyKey = cachedContext === 'life-map.scope-context';
      const knownLegacyContexts = [...new Set([language, 'en', 'vi'])].map(
        (legacyLanguage) =>
          this.buildLegacyScopeContext(
            interpretation.domain,
            interpretation.timeScope,
            scopeDate,
            legacyLanguage,
          ),
      );
      const hasLegacyTranslatedContext =
        knownLegacyContexts.includes(cachedContext);

      if (
        hasLegacyKey ||
        hasUnresolvedPlaceholder ||
        hasLegacyTranslatedContext
      ) {
        content = content.slice(separatorIndex + 2);
      }
    }

    content = normalizeDuplicateAtxHeadingMarkers(content);
    if (content !== interpretation.content) {
      interpretation.content = content;
      await em.flush();
    }
  }

  private async resolveChartRef(userId: string): Promise<CustomerChartRef> {
    try {
      return await this.identity.getOrHeal(userId);
    } catch (error) {
      // Customer/chart resolution uses the core-vedic REST surface. Treat its
      // transport failures like the gRPC generation failures below, while
      // preserving local/domain errors such as a missing chart (404).
      if (error instanceof VedicRestError) {
        throw new AppException('AI-001', 503);
      }
      throw error;
    }
  }

  /**
   * Streams a deep-dive from the engine, accumulating `text_delta` events into
   * the full text. A transport/auth failure throws `JyotishError` out of the
   * `for await…of` loop — mapped to AI-001 here; the caller writes NO row.
   */
  private async generateDeepDive(
    params: {
      user: User;
      topic: string;
      style: string;
      length: string;
      mode: LifeMapMode;
      /** LLM response language; defaults to the user profile language. */
      language?: string;
      /** Source verified by the lease owner before generation. */
      chartRef: CustomerChartRef;
    },
    onTextDelta?: InterpretationTextDeltaHandler,
    signal?: AbortSignal,
  ): Promise<string> {
    const { user, topic, mode, language, chartRef: ref } = params;
    // The engine's `DeepDiveRequest.mode` is the astrology-system axis
    // ('vedic' | 'western') — it has NO prose-style concept, so the user's
    // `preferredInterpretationStyle`/`length` stay Astara-side caching
    // metadata (persisted on Interpretation) and must NOT be forwarded as
    // `mode`. Interpretation requests default to Western when it is omitted.
    const engineMode: DeepDiveRequest['mode'] = mode;

    const request: DeepDiveRequest = {
      topic,
      // Both identifiers are required to bind this request to the exact
      // persisted chart selected by Astara (rather than the engine's
      // latest chart for the customer).
      customerId: ref.customerId,
      chartId: ref.chartId,
      mode: engineMode,
      personaId: LIFE_MAP_PERSONA_ID,
      currentTimezone: user.timezone,
      // Forward the user's chosen language (or, absent that, the profile
      // language) so the engine replies in-language. The engine resolves the
      // ISO code to a full name via `resolveLanguageName`.
      language: language ?? user.language,
    };

    let fullText = '';
    let completed = false;
    try {
      signal?.throwIfAborted();
      const stream: AsyncIterable<DeepDiveEvent> = signal
        ? this.vedic.deepDive(request, { signal })
        : this.vedic.deepDive(request);
      for await (const ev of stream) {
        signal?.throwIfAborted();
        if (ev.kind === 'error') throw new AppException('AI-001', 503);
        if (ev.kind === 'text_delta') {
          fullText += ev.event.content;
          if (onTextDelta) await onTextDelta(ev.event.content);
        }
        if (ev.kind === 'done') {
          completed = true;
          break;
        }
      }
      if (!completed || !fullText.trim()) throw new AppException('AI-001', 503);
    } catch {
      // grpc-error-thrown — engine transport/auth failure. Map to AI-001 and
      // leave the caller to surface it (no row written).
      throw new AppException('AI-001', 503);
    }

    return fullText;
  }
}
