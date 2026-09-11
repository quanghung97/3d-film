import {
  Inject,
  Injectable,
  Logger,
  Optional,
  UnauthorizedException,
} from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import { UniqueConstraintViolationException } from '@mikro-orm/core';

import { AppException } from '@common/exceptions';
import {
  ENTITLEMENT_READER,
  type EntitlementReader,
} from '@common/security/entitlement-reader';
import { User } from '@/modules/users/entities/user.entity';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { BirthDataDto } from '../dto/birth-data.dto';
import { CustomerChartResolverService } from '@/modules/identity/services/customer-chart-resolver.service';
import type { PartnerGender } from '@/modules/vedic/interfaces';
import { UserOnboarding } from '../entities/user-onboarding.entity';
import { Interest } from '../entities/interest.entity';
import { Consent } from '../entities/consent.entity';
import {
  InterpretationLength,
  InterpretationStyle,
  ProfileGender,
} from '../enums';
import { LifeMapService } from '@/modules/life-map/services/life-map.service';
import type {
  CompleteOnboardingDto,
  OnboardingResponseDto,
  PreferencesResponseDto,
  UpdatePreferencesDto,
} from '../dto';

/**
 * `USER.gender` (`male|female|prefer_not_to_say`) → the partner API's
 * `PartnerGender` (`male|female|other`) — `prefer_not_to_say` collapses only
 * for the downstream partner API.
 */
function mapGender(gender: ProfileGender): PartnerGender {
  return gender === ProfileGender.MALE || gender === ProfileGender.FEMALE
    ? gender
    : 'other';
}

/**
 * OnboardingService (F02) — `POST /onboarding/complete` and
 * `PATCH /users/me/preferences`.
 */
@Injectable()
export class OnboardingService {
  private readonly logger = new Logger(OnboardingService.name);

  constructor(
    private readonly em: EntityManager,
    private readonly identity: CustomerChartResolverService,
    @Optional()
    @Inject(ENTITLEMENT_READER)
    private readonly entitlement: EntitlementReader | null,
    private readonly lifeMap: LifeMapService,
  ) {}

  /**
   * Establishes BirthData (directly or via `identity.bootstrap`), then writes
   * User's new columns + UserOnboarding + Interest + Consent in one fast
   * DB-only transaction. Guarded by `onboarding_completed` so a second call —
   * the only way BIRTH_DATA could otherwise be re-written — is rejected with
   * AUTH-003 before any *transactional* write happens (REQ-BIRTH-001
   * birth-data-immutable); a cheap pre-check below additionally skips the
   * birth-chart step itself on a sequential double-submit.
   */
  async complete(
    userId: string,
    dto: CompleteOnboardingDto,
  ): Promise<OnboardingResponseDto> {
    const accessMode = dto.birth_time_known ? 'life_map' : 'journal';
    const now = new Date();

    // Cheap pre-check ahead of the (possibly network-bound) birth-chart step
    // below — skips paying for identity.bootstrap()'s 2 core-vedic REST calls
    // on an already-completed account. NOT itself sufficient to close the
    // double-submit race (two concurrent first calls both pass this check) —
    // the UniqueConstraintViolationException catch around the transaction
    // below closes that window.
    const caller = await this.em.findOne(User, { id: userId });
    if (!caller) {
      throw new UnauthorizedException('No valid JWT token provided');
    }
    if (caller.onboardingCompleted) {
      throw new AppException('AUTH-003', 403);
    }

    // PRIN-004 — never fake a birth time. `bootstrap()` always creates a
    // chart, so it's only called when a real time was collected; otherwise
    // BirthData is written directly with birthTime left unset.
    //
    // Runs BEFORE the transaction below (perf): this step used to run
    // *inside* it, holding Postgres row locks across identity.bootstrap()'s
    // two outbound core-vedic network calls (findOrCreateCustomer,
    // createChart). MikroORM propagates an open transaction ambiently
    // (AsyncLocalStorage-based TransactionContext) to ANY EntityManager call
    // made in the same async chain — including
    // CustomerChartResolverService's own separately-injected EntityManager —
    // so that lock hold was real, not just for the local DB writes. Moving
    // this step out is safe: both branches below self-heal on a retry
    // (UniqueConstraintViolationException caught, existing row returned —
    // mirrors `bootstrap()`'s own handling), and `onboardingCompleted` is
    // only ever flipped to true in the DB-only transaction that follows, so a
    // failure here never marks onboarding complete without a birth
    // chart/BirthData already in place.
    let birthDataDto: BirthDataDto;
    if (dto.birth_time_known) {
      // Known latency tradeoff (Task 3 resolved decisions): this is still a
      // synchronous REST round trip on the request path — no saga/outbox for
      // this path in the MVP. sexual_orientation is intentionally NOT
      // forwarded (see mapGender's doc comment above).
      const ref = await this.identity.bootstrap(userId, {
        name: dto.name,
        gender: mapGender(dto.gender),
        birthDate: dto.birth_date,
        birthTime: dto.birth_time!,
        birthCity: dto.birth_city,
        timezone: dto.timezone,
        latitude: dto.birth_latitude,
        longitude: dto.birth_longitude,
      });
      // Built from bootstrap()'s in-memory return value + the request DTO —
      // no redundant post-transaction BirthData re-query (previously this
      // method re-read the row it had just written).
      birthDataDto = this.toBirthDataDto({
        birthDate: dto.birth_date,
        birthTime: dto.birth_time,
        birthCity: dto.birth_city,
        timezone: dto.timezone,
        timeVerified: true, // bootstrap() only ever runs for a known, real time
        chartId: ref.chartId,
        customerId: ref.customerId,
        chartResult: ref.chartResult,
      });
    } else {
      const birthData = await this.createBirthDataDirect(userId, dto);
      birthDataDto = this.toBirthDataDto(birthData);
    }

    try {
      await this.em.transactional(async (tx) => {
        const user = await tx.findOne(User, { id: userId });
        if (!user) {
          throw new UnauthorizedException('No valid JWT token provided');
        }
        if (user.onboardingCompleted) {
          throw new AppException('AUTH-003', 403);
        }

        // HIGH-03: when the client doesn't send an explicit length, the default
        // must reflect the user's tier at onboarding time — Free defaults to
        // 'brief' (matches the cap below), Pro/Lifetime default to 'balanced'
        // (REQ-ONBD-005), not a hardcoded 'brief' for everyone.
        const isPremium = (await this.entitlement?.isPremium(userId)) ?? false;
        const requestedLength =
          dto.preferred_interpretation_length ??
          (isPremium
            ? InterpretationLength.BALANCED
            : InterpretationLength.BRIEF);
        const cappedLength = await this.capInterpretationLength(
          userId,
          requestedLength,
        );

        user.gender = dto.gender;
        user.sexualOrientation = dto.sexual_orientation;
        user.preferredInterpretationStyle =
          dto.preferred_interpretation_style ??
          InterpretationStyle.BEGINNER_FRIENDLY;
        user.preferredInterpretationLength = cappedLength;
        user.accessMode = accessMode;
        user.onboardingCompleted = true;
        // HIGH-04: display name was only ever persisted on the life_map branch
        // below (via identity.bootstrap) — the journal-only branch never wrote
        // it, leaving the name blank for that flow. Persist it here, once, for
        // both branches.
        if (dto.name) {
          user.name = dto.name;
        }

        const onboarding = tx.create(
          UserOnboarding,
          {
            userId,
            entryMode: accessMode,
            selectedInterest: dto.selected_interest,
            birthTimeKnown: dto.birth_time_known,
            tosAccepted: dto.tos_accepted,
            financeDisclaimerShown: dto.finance_disclaimer_shown,
            completedAt: now,
          },
          { partial: true },
        );
        tx.persist(onboarding);

        const interest = tx.create(
          Interest,
          { userId, interestKey: dto.selected_interest },
          { partial: true },
        );
        tx.persist(interest);

        const consents = [
          {
            userId,
            consentType: 'tos',
            granted: dto.tos_accepted,
            grantedAt: now,
          },
          {
            userId,
            consentType: 'finance_disclaimer',
            granted: dto.finance_disclaimer_shown,
            grantedAt: now,
          },
        ].map((c) => tx.create(Consent, c, { partial: true }));
        tx.persist(consents);

        await tx.flush();
      });
    } catch (err) {
      if (err instanceof UniqueConstraintViolationException) {
        // Double-submit: a concurrent second call's UserOnboarding insert
        // (user_onboardings_user_id_unique) hits this once the winner has
        // already committed onboardingCompleted=true. Surface the same
        // AUTH-003 the sequential pre-check above throws, instead of leaking
        // a raw 500.
        throw new AppException('AUTH-003', 403);
      }
      throw err;
    }

    // Fire-and-forget AHA_MOMENT generation (F05). Isolated: any failure must
    // NOT roll back or fail onboarding, so it's swallowed here — but logged,
    // so a failure is still visible instead of disappearing silently. Runs
    // after the onboarding transaction commits.
    void this.lifeMap.generateAhaMoment(userId).catch((err: unknown) => {
      this.logger.warn(
        `generateAhaMoment failed for user ${userId} after onboarding: ${
          err instanceof Error ? err.stack : String(err)
        }`,
      );
    });

    return {
      onboarding_completed: true,
      access_mode: accessMode,
      birthData: birthDataDto,
    };
  }

  /**
   * birth_time_known=false — writes BirthData directly (no chart, birthTime
   * left unset). Own UniqueConstraintViolationException handling (mirrors
   * `CustomerChartResolverService.bootstrap()`'s pattern) since this now runs
   * outside `complete()`'s DB transaction.
   */
  private async createBirthDataDirect(
    userId: string,
    dto: CompleteOnboardingDto,
  ): Promise<BirthData> {
    const birthData = this.em.create(
      BirthData,
      {
        ownerUserId: userId,
        birthDate: dto.birth_date,
        birthCity: dto.birth_city,
        timezone: dto.timezone,
      },
      { partial: true },
    );
    this.em.persist(birthData);
    try {
      await this.em.flush();
    } catch (err) {
      if (err instanceof UniqueConstraintViolationException) {
        // Concurrent complete() calls for the same user lost the race on
        // birth_data's owner_user_id unique constraint — return the winner's
        // row instead of leaking the raw MikroORM exception.
        const existing = await this.em.findOne(BirthData, {
          ownerUserId: userId,
        });
        if (existing) {
          return existing;
        }
      }
      throw err;
    }
    return birthData;
  }

  private toBirthDataDto(b: {
    birthDate?: string;
    birthTime?: string;
    birthCity?: string;
    timezone?: string;
    timeVerified?: boolean;
    chartId?: string;
    customerId?: string;
    chartResult?: unknown;
  }): BirthDataDto {
    const d = new BirthDataDto();
    d.birthDate = b.birthDate;
    d.birthTime = b.birthTime;
    d.birthCity = b.birthCity;
    d.timezone = b.timezone;
    d.timeVerified = b.timeVerified;
    d.chartId = b.chartId;
    d.customerId = b.customerId;
    d.chartResult = b.chartResult;
    return d;
  }

  /**
   * Post-onboarding style/length change (REQ-ONBD-005
   * change-preferences-in-settings). No IAP/entitlement purchase check — the
   * only gating is the Free-tier length cap, same rule as `complete()`.
   */
  async updatePreferences(
    userId: string,
    dto: UpdatePreferencesDto,
  ): Promise<PreferencesResponseDto> {
    const user = await this.em.findOne(User, { id: userId });
    if (!user) {
      throw new UnauthorizedException('No valid JWT token provided');
    }

    if (dto.preferred_interpretation_style !== undefined) {
      user.preferredInterpretationStyle = dto.preferred_interpretation_style;
    }
    if (dto.preferred_interpretation_length !== undefined) {
      user.preferredInterpretationLength = await this.capInterpretationLength(
        userId,
        dto.preferred_interpretation_length,
      );
    }
    await this.em.flush();

    return {
      preferred_interpretation_style: user.preferredInterpretationStyle,
      preferred_interpretation_length: user.preferredInterpretationLength,
    };
  }

  /**
   * REQ-ONBD-005 — Free tier is capped to `brief` regardless of what was
   * requested; Pro/Lifetime may pick any of the 3 lengths. No entitlement
   * reader wired (e.g. a unit test without PaymentModule) fails safe to the
   * cap, same as `QuotaService`'s `@Optional()` pattern.
   */
  private async capInterpretationLength(
    userId: string,
    requested: InterpretationLength,
  ): Promise<InterpretationLength> {
    if (
      requested !== InterpretationLength.BRIEF &&
      !(await this.entitlement?.isPremium(userId))
    ) {
      return InterpretationLength.BRIEF;
    }
    return requested;
  }
}
