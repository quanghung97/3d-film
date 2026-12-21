import {
  Inject,
  Injectable,
  NotFoundException,
  UnauthorizedException,
} from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';

import { AppException } from '@common/exceptions';
import type { AppConfig } from '@/config/app.config';
import { ENTITLEMENT_READER } from '@common/security/entitlement-reader';
import type { EntitlementReader } from '@common/security/entitlement-reader';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { Consent } from '@/modules/onboarding/entities/consent.entity';
import { UserOnboarding } from '@/modules/onboarding/entities/user-onboarding.entity';
import { InterpretationLength } from '@/modules/onboarding/enums';
import { ConversationMode } from '@/modules/conversation/enums';
import { User } from '@/modules/users/entities/user.entity';
import { AccountDeletionState } from '@/modules/account-deletion/enums';
import { notificationPlanInvalidation } from '@/modules/notifications/helpers/notification-planning.helper';
import { UserActionStatus } from '../enums';
import type {
  UpdateInterpretationPreferencesDto,
  UpdateUserTimezoneDto,
  UpdateUserLanguageDto,
} from '../dto';
import type {
  AppConfigResult,
  CanonicalUserSnapshot,
  DeleteAccountResult,
  NextRequiredCheckpoint,
} from '../interfaces';

/**
 * Users feature service: current-user profile, soft-delete, and public config.
 */
@Injectable()
export class UsersService {
  constructor(
    private readonly em: EntityManager,
    @Inject(ENTITLEMENT_READER)
    private readonly entitlementReader: EntitlementReader,
    @Inject('APP_CONFIG') private readonly config: AppConfig,
  ) {}

  /**
   * Return the authenticated user's persisted profile in the mobile API shape.
   */
  async getMe(userId: string): Promise<CanonicalUserSnapshot> {
    return this.getCanonicalSnapshot(userId);
  }

  /** Update only the device timezone, never a stale copy of the user's profile. */
  async updateTimezone(
    userId: string,
    dto: UpdateUserTimezoneDto,
  ): Promise<CanonicalUserSnapshot> {
    const where = { id: userId, deletionState: AccountDeletionState.ACTIVE };
    const user = await this.em.findOne(User, where, {
      fields: ['id', 'timezone'],
      refresh: true,
    });
    if (!user) {
      throw new AppException('AUTH-009', 401);
    }

    if (user.timezone !== dto.timezone) {
      const updated = await this.em.nativeUpdate(User, where, {
        timezone: dto.timezone,
        updatedAt: new Date(),
        ...notificationPlanInvalidation(),
      });
      if (!updated) {
        throw new AppException('AUTH-009', 401);
      }
    }

    return this.getCanonicalSnapshot(userId, true);
  }

  /** Update only the account language and invalidate future notification planning. */
  async updateLanguage(
    userId: string,
    dto: UpdateUserLanguageDto,
  ): Promise<CanonicalUserSnapshot> {
    const where = { id: userId, deletionState: AccountDeletionState.ACTIVE };
    const user = await this.em.findOne(User, where, {
      fields: ['id', 'language'],
      refresh: true,
    });
    if (!user) {
      throw new AppException('AUTH-009', 401);
    }

    if (user.language !== String(dto.language)) {
      const updated = await this.em.nativeUpdate(User, where, {
        language: dto.language,
        updatedAt: new Date(),
        ...notificationPlanInvalidation(),
      });
      if (!updated) {
        throw new AppException('AUTH-009', 401);
      }
    }

    return this.getCanonicalSnapshot(userId, true);
  }

  /**
   * Build the authoritative current-user snapshot shared by user-me,
   * onboarding checkpoints, and final session issuance.
   */
  async getCanonicalSnapshot(
    userId: string,
    refresh = false,
  ): Promise<CanonicalUserSnapshot> {
    const user = await this.em.findOne(
      User,
      { id: userId },
      {
        // Native preference updates need to bypass the existing identity map.
        ...(refresh ? { refresh: true } : {}),
        fields: [
          'id',
          'language',
          'timezone',
          'email',
          'name',
          'nameSource',
          'avatarUrl',
          'conversationMode',
          'accessMode',
          'gender',
          'onboardingCompleted',
          'preferredInterpretationStyle',
          'preferredInterpretationLength',
          'journalAiOptin',
          'journalPinHash',
        ],
      },
    );
    if (!user) {
      throw new UnauthorizedException('No valid JWT token provided');
    }

    const [birthData, onboarding, consents, isPro] = await Promise.all([
      this.em.findOne(
        BirthData,
        { ownerUserId: userId },
        {
          fields: [
            'birthDate',
            'birthTime',
            'birthCity',
            'timezone',
            'latitude',
            'longitude',
            'timeVerified',
            'customerId',
            'chartId',
          ],
        },
      ),
      this.em.findOne(UserOnboarding, { userId }),
      this.em.find(Consent, {
        userId,
        consentType: { $in: ['tos', 'finance_disclaimer'] },
      }),
      this.entitlementReader.isPremium(userId),
    ]);
    const birthTime = this.mapBirthTime(birthData?.birthTime);

    return {
      user_id: user.id,
      is_new_user: false,
      has_completed_onboarding: user.onboardingCompleted,
      language: user.language,
      timezone: user.timezone,
      email: user.email ?? null,
      name: user.name ?? null,
      name_source: user.nameSource ?? null,
      avatar_url: user.avatarUrl ?? null,
      mode:
        isPro || user.conversationMode !== ConversationMode.VEDIC
          ? (user.conversationMode ?? ConversationMode.WESTERN)
          : ConversationMode.WESTERN,
      access_mode: user.accessMode ?? null,
      gender: user.gender ?? null,
      birth_date: birthData?.birthDate ?? null,
      birth_city: birthData?.birthCity ?? null,
      birth_timezone: birthData?.timezone ?? null,
      birth_latitude: birthData?.latitude ?? null,
      birth_longitude: birthData?.longitude ?? null,
      birth_time_knowledge: this.mapBirthTimeKnowledge(
        onboarding?.birthTimeKnown,
      ),
      birth_hour: birthTime.hour,
      birth_minute: birthTime.minute,
      interests: onboarding?.selectedInterest
        ? [onboarding.selectedInterest]
        : [],
      reading_voice: user.preferredInterpretationStyle ?? null,
      reading_length: user.preferredInterpretationLength ?? null,
      consent_accepted: this.hasRequiredConsent(consents),
      profile_submitted_at:
        onboarding?.profileSubmittedAt?.toISOString() ?? null,
      last_submitted_checkpoint: onboarding?.lastSubmittedCheckpoint ?? null,
      next_required_checkpoint: this.getNextRequiredCheckpoint(
        user,
        onboarding,
        birthData,
      ),
      is_pro: isPro,
      has_journal_pin: Boolean(user.journalPinHash),
      journal_ai_optin: user.journalAiOptin,
      has_verified_chart:
        user.accessMode === 'life_map' &&
        birthData?.timeVerified === true &&
        Boolean(
          birthData.birthTime && birthData.customerId && birthData.chartId,
        ),
    };
  }

  /**
   * Partial update of `mode`/`reading_voice`/`reading_depth` (nav_profile
   * settings screen) — PATCH semantics: a field omitted from `dto` is left
   * untouched.
   * Vedic mode is Pro-only; Free callers remain on Western mode.
   * Reuses onboarding's REQ-ONBD-005 Free-tier cap so this route can't be
   * used to bypass the `reading_depth` paywall enforced on `PATCH
   * /users/me/preferences`.
   */
  async updateInterpretationPreferences(
    userId: string,
    dto: UpdateInterpretationPreferencesDto,
  ): Promise<CanonicalUserSnapshot> {
    const user = await this.em.findOne(User, { id: userId });
    if (!user) {
      throw new UnauthorizedException('No valid JWT token provided');
    }

    if (
      dto.mode === ConversationMode.VEDIC &&
      !(await this.entitlementReader.isPremium(userId))
    ) {
      throw new AppException('PREMIUM_REQUIRED', 403);
    }

    if (dto.reading_voice !== undefined) {
      user.preferredInterpretationStyle = dto.reading_voice;
    }
    if (dto.reading_depth !== undefined) {
      user.preferredInterpretationLength = await this.capInterpretationLength(
        userId,
        dto.reading_depth,
      );
    }
    if (dto.mode !== undefined) {
      user.conversationMode = dto.mode;
    }
    await this.em.flush();

    return this.getCanonicalSnapshot(userId);
  }

  /**
   * REQ-ONBD-005 — Free tier is capped to `brief` regardless of what was
   * requested; Pro may pick any of the 3 lengths.
   */
  private async capInterpretationLength(
    userId: string,
    requested: InterpretationLength,
  ): Promise<InterpretationLength> {
    if (
      requested !== InterpretationLength.BRIEF &&
      !(await this.entitlementReader.isPremium(userId))
    ) {
      return InterpretationLength.BRIEF;
    }
    return requested;
  }

  /**
   * Soft-delete the account (30-day undelete window). Loads the managed USER
   * and sets `deletedAt` so the `updatedAt` audit hook fires; the global
   * softDelete filter hides the row thereafter.
   */
  async deleteAccount(userId: string): Promise<DeleteAccountResult> {
    const user = await this.em.findOne(User, { id: userId });
    if (!user) {
      throw new NotFoundException('User not found');
    }
    user.deletedAt = new Date();
    await this.em.flush();
    return { status: UserActionStatus.ACCOUNT_DELETED };
  }

  /**
   * Public bootstrap config served before onboarding (no JWT).
   */
  getAppConfig(): AppConfigResult {
    return {
      default_language: this.config.defaultLanguage,
      min_app_version: this.config.minAppVersion,
      feature_flags: {},
    };
  }

  private mapBirthTime(birthTime?: string): {
    hour: number | null;
    minute: number | null;
  } {
    if (!birthTime) {
      return { hour: null, minute: null };
    }

    const [hour, minute] = birthTime.split(':').map(Number);
    return {
      hour: Number.isFinite(hour) ? hour : null,
      minute: Number.isFinite(minute) ? minute : null,
    };
  }

  private mapBirthTimeKnowledge(
    birthTimeKnown?: boolean,
  ): 'known' | 'unknown' | null {
    if (birthTimeKnown === undefined || birthTimeKnown === null) {
      return null;
    }

    return birthTimeKnown ? 'known' : 'unknown';
  }

  private getNextRequiredCheckpoint(
    user: Pick<
      User,
      'onboardingCompleted' | 'preferredInterpretationStyle' | 'gender'
    >,
    onboarding: UserOnboarding | null,
    birthData: Pick<
      BirthData,
      'birthDate' | 'birthCity' | 'timezone' | 'birthTime'
    > | null,
  ): NextRequiredCheckpoint {
    if (user.onboardingCompleted) {
      return null;
    }

    if (!onboarding?.profileSubmittedAt || !user.gender) {
      return 'profile';
    }

    if (!birthData?.birthDate) {
      return 'birthDate';
    }

    if (!birthData.birthCity || !birthData.timezone) {
      return 'birthPlace';
    }

    if (onboarding.birthTimeKnown == null) {
      return 'birthTimeKnowledge';
    }

    // The canonical unknown marker plus the latest time-knowledge checkpoint
    // means this branch was revised; retained preferences need reconfirmation.
    if (
      onboarding.birthTimeKnown === false &&
      onboarding.lastSubmittedCheckpoint === 'birthTimeKnowledge'
    ) {
      return 'preferences';
    }

    if (onboarding.birthTimeKnown && !birthData.birthTime) {
      return 'birthTime';
    }

    if (!user.preferredInterpretationStyle || !onboarding.selectedInterest) {
      return 'preferences';
    }

    if (!onboarding.readingLengthSubmittedAt) {
      return 'readingLength';
    }

    return 'consent';
  }

  private hasRequiredConsent(
    consents: Array<{ consentType: string; granted: boolean }>,
  ): boolean {
    return (
      consents.some(
        (consent) => consent.consentType === 'tos' && consent.granted,
      ) &&
      consents.some(
        (consent) =>
          consent.consentType === 'finance_disclaimer' && consent.granted,
      )
    );
  }
}
