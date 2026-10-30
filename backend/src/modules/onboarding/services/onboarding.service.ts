import {
  Inject,
  Injectable,
  Logger,
  Optional,
  UnauthorizedException,
} from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';

import { AppException } from '@common/exceptions';
import { advisoryLockKeys } from '@common/sqs/helpers';
import {
  ENTITLEMENT_READER,
  type EntitlementReader,
} from '@common/security/entitlement-reader';
import { User } from '@/modules/users/entities/user.entity';
import { UsersService } from '@/modules/users/services/users.service';
import { UserNameSource } from '@/modules/users/enums';
import type { CanonicalUserSnapshot } from '@/modules/users/interfaces';
import { AuthService } from '@/modules/auth/services/auth.service';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { CustomerChartResolverService } from '@/modules/identity/services/customer-chart-resolver.service';
import type { BootstrapBirthInput } from '@/modules/identity/interfaces';
import type { PartnerGender } from '@/modules/vedic/interfaces';
import { localizeChartSignatures } from '@/modules/vedic/helpers/chart-signatures.helper';
import { VEDIC_PERIOD_CACHE_TTL_MS } from '@/modules/vedic/constants';
import {
  localizeChartPeriodMeanings,
  resolvePeriodLanguage,
} from '@/modules/vedic/helpers/period-meanings.helper';
import { UserOnboarding } from '../entities/user-onboarding.entity';
import { Interest } from '../entities/interest.entity';
import { Consent } from '../entities/consent.entity';
import {
  InterpretationLength,
  InterpretationStyle,
  ProfileGender,
  OnboardingCheckpoint,
} from '../enums';
import { LifeMapService } from '@/modules/life-map/services/life-map.service';
import type {
  PreferencesResponseDto,
  UpdateOnboardingDto,
  UpdatePreferencesDto,
} from '../dto';
import type {
  OnboardingCheckpointResult,
  OnboardingCompletionResult,
} from '../interfaces';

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

/** Onboarding checkpoint persistence and post-onboarding preferences. */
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
    private readonly users: UsersService,
    private readonly auth: AuthService,
  ) {}

  /** Read only the caller's saved chart; never bootstrap, heal or regenerate it. */
  async getFirstGlimpse(userId: string) {
    const user = await this.em.findOne(
      User,
      { id: userId },
      {
        fields: ['id', 'language', 'onboardingCompleted', 'accessMode'],
      },
    );
    if (!user) {
      throw new UnauthorizedException('No valid JWT token provided');
    }
    if (!user.onboardingCompleted || user.accessMode !== 'life_map') {
      return { signatures: [] };
    }

    const birthData = await this.em.findOne(
      BirthData,
      { ownerUserId: userId },
      {
        fields: ['id', 'birthTime', 'timeVerified', 'chartResult'],
      },
    );
    if (!birthData?.birthTime || birthData.timeVerified !== true) {
      return { signatures: [] };
    }
    return {
      signatures: localizeChartSignatures(
        birthData?.chartResult?.signatures,
        user.language,
      ),
    };
  }

  /** Persist a single onboarding checkpoint without advancing client state locally. */
  async update(
    userId: string,
    dto: UpdateOnboardingDto,
  ): Promise<OnboardingCheckpointResult | OnboardingCompletionResult> {
    if (dto.checkpoint === OnboardingCheckpoint.CONSENT) {
      await this.hydrateConsentSnapshot(userId, dto);
      const hydrated = await this.users.getCanonicalSnapshot(userId);
      this.assertCheckpointCanBeSubmitted(
        dto.checkpoint,
        hydrated.next_required_checkpoint,
      );
      return this.completeConsent(userId, dto, hydrated);
    }

    const current = await this.users.getCanonicalSnapshot(userId);
    this.assertCheckpointCanBeSubmitted(
      dto.checkpoint,
      current.next_required_checkpoint,
    );

    switch (dto.checkpoint) {
      case OnboardingCheckpoint.PROFILE:
        await this.saveProfile(userId, dto);
        break;
      case OnboardingCheckpoint.BIRTH_DATE:
        await this.saveBirthDate(userId, dto);
        break;
      case OnboardingCheckpoint.BIRTH_PLACE:
        await this.saveBirthPlace(userId, dto);
        break;
      case OnboardingCheckpoint.BIRTH_TIME_KNOWLEDGE:
        await this.saveBirthTimeKnowledge(userId, dto);
        break;
      case OnboardingCheckpoint.BIRTH_TIME:
        await this.saveBirthTime(userId, dto);
        break;
      case OnboardingCheckpoint.PREFERENCES:
        await this.savePreferences(userId, dto);
        break;
      case OnboardingCheckpoint.READING_LENGTH:
        await this.saveReadingLength(userId, dto);
        break;
      default:
        throw new AppException('VAL-001', 400);
    }

    return this.users.getCanonicalSnapshot(userId);
  }

  private async hydrateConsentSnapshot(
    userId: string,
    dto: UpdateOnboardingDto,
  ): Promise<void> {
    const hasProfile = dto.name != null && dto.gender != null;
    const hasBirthDate = dto.birth_date != null;
    const hasBirthPlace = dto.birth_city != null && dto.timezone != null;
    const hasBirthTimeKnowledge = dto.birth_time_knowledge != null;
    const hasPreferences =
      dto.selected_interest != null && dto.reading_voice != null;
    const hasReadingLength = dto.reading_length != null;

    if (
      !hasProfile &&
      !hasBirthDate &&
      !hasBirthPlace &&
      !hasBirthTimeKnowledge &&
      !hasPreferences &&
      !hasReadingLength
    ) {
      return;
    }

    await this.em.transactional(async (tx) => {
      await this.lockOnboardingMutation(tx, userId);
      const user = await tx.findOne(User, { id: userId });
      if (!user) {
        throw new UnauthorizedException('No valid JWT token provided');
      }
      if (user.onboardingCompleted) {
        throw new AppException('AUTH-003', 403);
      }

      let onboarding = await tx.findOne(UserOnboarding, { userId });
      let birthData = await tx.findOne(BirthData, { ownerUserId: userId });

      if (hasProfile) {
        if (!onboarding) {
          onboarding = tx.create(UserOnboarding, { userId }, { partial: true });
          tx.persist(onboarding);
        }
        user.name = dto.name!.trim();
        user.nameSource = UserNameSource.ONBOARDING;
        user.gender = dto.gender!;
        onboarding.profileSubmittedAt ??= new Date();
      }

      if (hasBirthDate || hasBirthPlace || hasBirthTimeKnowledge) {
        if (!onboarding?.profileSubmittedAt) {
          throw new AppException('VAL-001', 400);
        }
        if (!birthData) {
          birthData = tx.create(
            BirthData,
            { ownerUserId: userId },
            { partial: true },
          );
          tx.persist(birthData);
        }
      }

      if (hasBirthDate) birthData!.birthDate = dto.birth_date!;
      if (hasBirthPlace) {
        if ((dto.birth_latitude == null) !== (dto.birth_longitude == null)) {
          throw new AppException('VAL-001', 400);
        }
        birthData!.birthCity = dto.birth_city!.trim();
        birthData!.timezone = dto.timezone!;
        birthData!.latitude = dto.birth_latitude;
        birthData!.longitude = dto.birth_longitude;
      }
      if (hasBirthTimeKnowledge) {
        if (
          !birthData?.birthDate ||
          !birthData.birthCity ||
          !birthData.timezone
        ) {
          throw new AppException('VAL-001', 400);
        }
        onboarding!.birthTimeKnown = dto.birth_time_knowledge === 'known';
        if (!onboarding!.birthTimeKnown) {
          birthData.birthTime = undefined;
          birthData.timeVerified = false;
        }
      }
      if (dto.birth_time != null) {
        if (!onboarding?.birthTimeKnown || !birthData) {
          throw new AppException('VAL-001', 400);
        }
        birthData.birthTime = dto.birth_time;
      }

      if (hasPreferences) {
        if (!onboarding?.profileSubmittedAt) {
          throw new AppException('VAL-001', 400);
        }
        await tx.nativeDelete(Interest, { userId });
        tx.persist(
          tx.create(
            Interest,
            { userId, interestKey: dto.selected_interest! },
            { partial: true },
          ),
        );
        onboarding.selectedInterest = dto.selected_interest!;
        user.preferredInterpretationStyle = dto.reading_voice!;
      }
      if (hasReadingLength) {
        if (!onboarding?.selectedInterest) {
          throw new AppException('VAL-001', 400);
        }
        user.preferredInterpretationLength = await this.capInterpretationLength(
          userId,
          dto.reading_length!,
        );
        onboarding.readingLengthSubmittedAt = new Date();
      }

      await tx.flush();
    });
  }

  private async saveProfile(
    userId: string,
    dto: UpdateOnboardingDto,
  ): Promise<void> {
    await this.em.transactional(async (tx) => {
      await this.lockOnboardingMutation(tx, userId);
      const user = await tx.findOne(User, { id: userId });
      if (!user) {
        throw new UnauthorizedException('No valid JWT token provided');
      }
      if (user.onboardingCompleted) {
        throw new AppException('AUTH-003', 403);
      }

      const name = dto.name?.trim();
      if (!name || !dto.gender) {
        throw new AppException('VAL-001', 400);
      }

      let onboarding = await tx.findOne(UserOnboarding, { userId });
      if (!onboarding) {
        onboarding = tx.create(UserOnboarding, { userId }, { partial: true });
        tx.persist(onboarding);
      }

      user.name = name;
      user.nameSource = UserNameSource.ONBOARDING;
      if (dto.gender !== undefined) {
        Object.assign(user, { gender: dto.gender });
      }
      onboarding.profileSubmittedAt ??= new Date();
      onboarding.lastSubmittedCheckpoint = OnboardingCheckpoint.PROFILE;
      await tx.flush();
    });
  }

  private async saveBirthDate(
    userId: string,
    dto: UpdateOnboardingDto,
  ): Promise<void> {
    await this.em.transactional(async (tx) => {
      await this.lockOnboardingMutation(tx, userId);
      const user = await tx.findOne(User, { id: userId });
      if (!user) {
        throw new UnauthorizedException('No valid JWT token provided');
      }
      if (user.onboardingCompleted) {
        throw new AppException('AUTH-003', 403);
      }

      const onboarding = await tx.findOne(UserOnboarding, { userId });
      if (!onboarding?.profileSubmittedAt || !dto.birth_date) {
        throw new AppException('VAL-001', 400);
      }

      let birthData = await tx.findOne(BirthData, { ownerUserId: userId });
      if (!birthData) {
        birthData = tx.create(
          BirthData,
          { ownerUserId: userId },
          { partial: true },
        );
        tx.persist(birthData);
      }
      birthData.birthDate = dto.birth_date;
      onboarding.lastSubmittedCheckpoint = OnboardingCheckpoint.BIRTH_DATE;
      await tx.flush();
    });
  }

  private async saveBirthPlace(
    userId: string,
    dto: UpdateOnboardingDto,
  ): Promise<void> {
    await this.em.transactional(async (tx) => {
      await this.lockOnboardingMutation(tx, userId);
      const user = await tx.findOne(User, { id: userId });
      const onboarding = await tx.findOne(UserOnboarding, { userId });
      if (!user) {
        throw new UnauthorizedException('No valid JWT token provided');
      }
      if (user.onboardingCompleted) {
        throw new AppException('AUTH-003', 403);
      }
      if (
        !onboarding?.profileSubmittedAt ||
        !dto.birth_city?.trim() ||
        !dto.timezone
      ) {
        throw new AppException('VAL-001', 400);
      }
      if ((dto.birth_latitude == null) !== (dto.birth_longitude == null)) {
        throw new AppException('VAL-001', 400);
      }

      let birthData = await tx.findOne(BirthData, { ownerUserId: userId });
      if (!birthData) {
        birthData = tx.create(
          BirthData,
          { ownerUserId: userId },
          { partial: true },
        );
        tx.persist(birthData);
      }
      birthData.birthCity = dto.birth_city.trim();
      birthData.timezone = dto.timezone;
      birthData.latitude = dto.birth_latitude;
      birthData.longitude = dto.birth_longitude;
      onboarding.lastSubmittedCheckpoint = OnboardingCheckpoint.BIRTH_PLACE;
      await tx.flush();
    });
  }

  private async saveBirthTimeKnowledge(
    userId: string,
    dto: UpdateOnboardingDto,
  ): Promise<void> {
    await this.em.transactional(async (tx) => {
      await this.lockOnboardingMutation(tx, userId);
      const user = await tx.findOne(User, { id: userId });
      const onboarding = await tx.findOne(UserOnboarding, { userId });
      const birthData = await tx.findOne(BirthData, { ownerUserId: userId });
      if (!user) {
        throw new UnauthorizedException('No valid JWT token provided');
      }
      if (user.onboardingCompleted) {
        throw new AppException('AUTH-003', 403);
      }
      if (
        !onboarding?.profileSubmittedAt ||
        !birthData?.birthDate ||
        !birthData.birthCity ||
        !birthData.timezone ||
        !dto.birth_time_knowledge
      ) {
        throw new AppException('VAL-001', 400);
      }

      onboarding.birthTimeKnown = dto.birth_time_knowledge === 'known';
      if (!onboarding.birthTimeKnown) {
        birthData.birthTime = undefined;
        birthData.timeVerified = false;
      }
      onboarding.lastSubmittedCheckpoint =
        OnboardingCheckpoint.BIRTH_TIME_KNOWLEDGE;
      await tx.flush();
    });
  }

  private async saveBirthTime(
    userId: string,
    dto: UpdateOnboardingDto,
  ): Promise<void> {
    await this.em.transactional(async (tx) => {
      await this.lockOnboardingMutation(tx, userId);
      const user = await tx.findOne(User, { id: userId });
      const onboarding = await tx.findOne(UserOnboarding, { userId });
      const birthData = await tx.findOne(BirthData, { ownerUserId: userId });
      if (!user) {
        throw new UnauthorizedException('No valid JWT token provided');
      }
      if (user.onboardingCompleted) {
        throw new AppException('AUTH-003', 403);
      }
      if (!onboarding?.birthTimeKnown || !birthData || !dto.birth_time) {
        throw new AppException('VAL-001', 400);
      }

      birthData.birthTime = dto.birth_time;
      onboarding.lastSubmittedCheckpoint = OnboardingCheckpoint.BIRTH_TIME;
      await tx.flush();
    });
  }

  private async savePreferences(
    userId: string,
    dto: UpdateOnboardingDto,
  ): Promise<void> {
    await this.em.transactional(async (tx) => {
      await this.lockOnboardingMutation(tx, userId);
      const user = await tx.findOne(User, { id: userId });
      const onboarding = await tx.findOne(UserOnboarding, { userId });
      if (!user) {
        throw new UnauthorizedException('No valid JWT token provided');
      }
      if (user.onboardingCompleted) {
        throw new AppException('AUTH-003', 403);
      }
      if (
        !onboarding?.profileSubmittedAt ||
        !dto.selected_interest ||
        !dto.reading_voice
      ) {
        throw new AppException('VAL-001', 400);
      }

      await tx.nativeDelete(Interest, { userId });
      tx.persist(
        tx.create(
          Interest,
          { userId, interestKey: dto.selected_interest },
          { partial: true },
        ),
      );
      onboarding.selectedInterest = dto.selected_interest;
      onboarding.lastSubmittedCheckpoint = OnboardingCheckpoint.PREFERENCES;
      user.preferredInterpretationStyle = dto.reading_voice;
      await tx.flush();
    });
  }

  private async saveReadingLength(
    userId: string,
    dto: UpdateOnboardingDto,
  ): Promise<void> {
    if (!dto.reading_length) {
      throw new AppException('VAL-001', 400);
    }
    const cappedLength = await this.capInterpretationLength(
      userId,
      dto.reading_length,
    );

    await this.em.transactional(async (tx) => {
      await this.lockOnboardingMutation(tx, userId);
      const user = await tx.findOne(User, { id: userId });
      const onboarding = await tx.findOne(UserOnboarding, { userId });
      if (!user) {
        throw new UnauthorizedException('No valid JWT token provided');
      }
      if (user.onboardingCompleted) {
        throw new AppException('AUTH-003', 403);
      }
      if (!onboarding?.selectedInterest || !onboarding.profileSubmittedAt) {
        throw new AppException('VAL-001', 400);
      }

      user.preferredInterpretationLength = cappedLength;
      onboarding.readingLengthSubmittedAt = new Date();
      onboarding.lastSubmittedCheckpoint = OnboardingCheckpoint.READING_LENGTH;
      await tx.flush();
    });
  }

  private assertCheckpointCanBeSubmitted(
    checkpoint: OnboardingCheckpoint,
    nextRequired: string | null,
  ): void {
    if (nextRequired == null) {
      throw new AppException('AUTH-003', 403);
    }

    const order: OnboardingCheckpoint[] = [
      OnboardingCheckpoint.PROFILE,
      OnboardingCheckpoint.BIRTH_DATE,
      OnboardingCheckpoint.BIRTH_PLACE,
      OnboardingCheckpoint.BIRTH_TIME_KNOWLEDGE,
      OnboardingCheckpoint.BIRTH_TIME,
      OnboardingCheckpoint.PREFERENCES,
      OnboardingCheckpoint.READING_LENGTH,
      OnboardingCheckpoint.CONSENT,
    ];
    if (
      order.indexOf(checkpoint) >
      order.indexOf(nextRequired as OnboardingCheckpoint)
    ) {
      throw new AppException('VAL-001', 400);
    }
  }

  private async lockOnboardingMutation(
    tx: EntityManager,
    userId: string,
  ): Promise<void> {
    const [lockA, lockB] = advisoryLockKeys(`onboarding-consent:${userId}`);
    await tx
      .getConnection()
      .execute(
        'select pg_advisory_xact_lock(?, ?)',
        [lockA, lockB],
        'all',
        tx.getTransactionContext(),
      );
  }

  private async completeConsent(
    userId: string,
    dto: UpdateOnboardingDto,
    snapshot: CanonicalUserSnapshot,
  ): Promise<OnboardingCompletionResult> {
    this.assertConsentPrerequisites(snapshot, dto);
    const birthTimeKnown = snapshot.birth_time_knowledge === 'known';

    // The partner calls may take seconds. Keep them outside the final database
    // lock, then revalidate every persisted prerequisite after acquiring it.
    const bootstrapInput: BootstrapBirthInput = {
      name: snapshot.name!,
      gender: mapGender(
        (snapshot.gender as ProfileGender | null) ?? ProfileGender.OTHER,
      ),
      mode: snapshot.mode,
      birthDate: snapshot.birth_date!,
      // Midnight supports provisional Home data; actual unknown time stays unset.
      birthTime: birthTimeKnown
        ? this.formatBirthTime(snapshot.birth_hour, snapshot.birth_minute)
        : '00:00:00',
      birthCity: snapshot.birth_city!,
      timezone: snapshot.birth_timezone!,
      latitude: snapshot.birth_latitude ?? undefined,
      longitude: snapshot.birth_longitude ?? undefined,
    };
    const chartRef = await this.identity.bootstrap(userId, bootstrapInput);

    await this.em.transactional(async (tx) => {
      // PostgreSQL advisory locks are the narrowest way to serialize this
      // per-user, multi-row completion decision without holding a lock during
      // the preceding partner chart bootstrap.
      await this.lockOnboardingMutation(tx, userId);

      const [user, onboarding, birthData, interests] = await Promise.all([
        tx.findOne(User, { id: userId }),
        tx.findOne(UserOnboarding, { userId }),
        tx.findOne(BirthData, { ownerUserId: userId }),
        tx.find(Interest, { userId }),
      ]);
      this.assertPersistedConsentPrerequisites(
        user,
        onboarding,
        birthData,
        interests,
        dto,
      );
      // The assertion above throws for either missing row; retain this narrow
      // check so TypeScript can safely use their persisted fields below.
      if (!onboarding || !birthData) {
        throw new AppException('VAL-001', 400);
      }
      if (
        !chartRef ||
        onboarding.birthTimeKnown !== birthTimeKnown ||
        !this.matchesBootstrapInput(user, onboarding, birthData, bootstrapInput)
      ) {
        throw new AppException('VAL-001', 400);
      }

      const accessMode = onboarding.birthTimeKnown ? 'life_map' : 'journal';
      const now = new Date();
      user.onboardingCompleted = true;
      user.accessMode = accessMode;
      onboarding.entryMode = accessMode;
      onboarding.tosAccepted = true;
      onboarding.financeDisclaimerShown = true;
      onboarding.completedAt = now;
      onboarding.lastSubmittedCheckpoint = OnboardingCheckpoint.CONSENT;
      if (chartRef) {
        birthData.customerId = chartRef.customerId;
        birthData.chartId = chartRef.chartId;
        const language = resolvePeriodLanguage(user.language);
        birthData.chartResult = chartRef.chartResult
          ? localizeChartPeriodMeanings(chartRef.chartResult, language)
          : undefined;
        if (!birthTimeKnown && birthData.chartResult) {
          birthData.chartResult = { ...birthData.chartResult, signatures: [] };
        }
        birthData.chartResultLanguage = language;
        birthData.chartResultExpiresAt = new Date(
          now.getTime() + VEDIC_PERIOD_CACHE_TTL_MS,
        );
        birthData.timeVerified = birthTimeKnown;
      } else {
        birthData.timeVerified = false;
      }

      tx.persist([
        tx.create(
          Consent,
          {
            userId,
            consentType: 'tos',
            granted: true,
            grantedAt: now,
          },
          { partial: true },
        ),
        tx.create(
          Consent,
          {
            userId,
            consentType: 'finance_disclaimer',
            granted: true,
            grantedAt: now,
          },
          { partial: true },
        ),
      ]);
      await tx.flush();
    });

    // Only verified-time onboarding schedules personalized content. The
    // best-effort generation stays outside the committed consent transaction.
    if (birthTimeKnown) {
      void this.lifeMap.generateAhaMoment(userId).catch((err: unknown) => {
        this.logger.warn(
          `generateAhaMoment failed for user ${userId} after onboarding: ${
            err instanceof Error ? err.stack : String(err)
          }`,
        );
      });
    }

    const session = await this.auth.issueSession(userId);
    return {
      ...session,
      signatures: birthTimeKnown
        ? localizeChartSignatures(
            chartRef?.chartResult?.signatures,
            snapshot.language,
          )
        : [],
    };
  }

  private assertConsentPrerequisites(
    snapshot: CanonicalUserSnapshot,
    dto: UpdateOnboardingDto,
  ): void {
    if (
      dto.tos_accepted !== true ||
      dto.finance_disclaimer_shown !== true ||
      snapshot.next_required_checkpoint !== OnboardingCheckpoint.CONSENT ||
      !snapshot.profile_submitted_at ||
      !snapshot.name ||
      !snapshot.birth_date ||
      !snapshot.birth_city ||
      !snapshot.birth_timezone ||
      !snapshot.birth_time_knowledge ||
      snapshot.interests.length !== 1 ||
      !snapshot.reading_voice ||
      !snapshot.reading_length
    ) {
      throw new AppException('VAL-001', 400);
    }

    if (
      snapshot.birth_time_knowledge === 'known' &&
      (snapshot.birth_hour == null ||
        snapshot.birth_minute == null ||
        snapshot.birth_latitude == null ||
        snapshot.birth_longitude == null)
    ) {
      throw new AppException('VAL-001', 400);
    }
  }

  private matchesBootstrapInput(
    user: User,
    onboarding: UserOnboarding,
    birthData: BirthData,
    input: BootstrapBirthInput,
  ): boolean {
    return (
      (onboarding.birthTimeKnown === true
        ? birthData.birthTime === input.birthTime
        : !birthData.birthTime && input.birthTime === '00:00:00') &&
      user.name === input.name &&
      mapGender(
        (user.gender as ProfileGender | null) ?? ProfileGender.OTHER,
      ) === input.gender &&
      birthData.birthDate === input.birthDate &&
      birthData.birthCity === input.birthCity &&
      birthData.timezone === input.timezone &&
      birthData.latitude === input.latitude &&
      birthData.longitude === input.longitude
    );
  }

  private assertPersistedConsentPrerequisites(
    user: User | null,
    onboarding: UserOnboarding | null,
    birthData: BirthData | null,
    interests: Interest[],
    dto: UpdateOnboardingDto,
  ): asserts user is User {
    if (!user) {
      throw new UnauthorizedException('No valid JWT token provided');
    }
    if (user.onboardingCompleted) {
      throw new AppException('AUTH-003', 403);
    }
    if (
      dto.tos_accepted !== true ||
      dto.finance_disclaimer_shown !== true ||
      !user.name ||
      !user.preferredInterpretationStyle ||
      !user.preferredInterpretationLength ||
      !onboarding?.profileSubmittedAt ||
      onboarding.birthTimeKnown == null ||
      !onboarding.selectedInterest ||
      !onboarding.readingLengthSubmittedAt ||
      !birthData?.birthDate ||
      !birthData.birthCity ||
      !birthData.timezone ||
      interests.length !== 1 ||
      interests[0]?.interestKey !== onboarding.selectedInterest
    ) {
      throw new AppException('VAL-001', 400);
    }
    if (
      onboarding.birthTimeKnown &&
      (!birthData.birthTime ||
        birthData.latitude == null ||
        birthData.longitude == null)
    ) {
      throw new AppException('VAL-001', 400);
    }
  }

  private formatBirthTime(hour: number | null, minute: number | null): string {
    if (hour == null || minute == null) {
      throw new AppException('VAL-001', 400);
    }
    return `${String(hour).padStart(2, '0')}:${String(minute).padStart(2, '0')}:00`;
  }

  /**
   * Post-onboarding style/length change (REQ-ONBD-005
   * change-preferences-in-settings). No IAP/entitlement purchase check — the
   * only gating is the Free-tier length cap, same rule as onboarding `readingLength`.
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
   * requested; Pro may pick any of the 3 lengths. No entitlement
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
