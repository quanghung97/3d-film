import {
  Inject,
  Injectable,
  NotFoundException,
  UnauthorizedException,
} from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';

import { ENTITLEMENT_READER } from '@common/security/entitlement-reader';
import type { EntitlementReader } from '@common/security/entitlement-reader';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { Consent } from '@/modules/onboarding/entities/consent.entity';
import { Interest } from '@/modules/onboarding/entities/interest.entity';
import { User } from '@/modules/users/entities/user.entity';
import { UserActionStatus } from '../enums';
import type {
  AppConfigResult,
  DeleteAccountResult,
  UserMeResult,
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
  ) {}

  /**
   * Return the authenticated user's persisted profile in the mobile API shape.
   */
  async getMe(userId: string): Promise<UserMeResult> {
    const user = await this.em.findOne(User, { id: userId });
    if (!user) {
      throw new UnauthorizedException('No valid JWT token provided');
    }

    const [birthData, interests, consents, isPro] = await Promise.all([
      this.em.findOne(BirthData, { ownerUserId: userId }),
      this.em.find(Interest, { userId }),
      this.em.find(Consent, { userId }),
      this.entitlementReader.isPremium(userId),
    ]);
    const birthTime = this.mapBirthTime(birthData?.birthTime);

    return {
      success: true,
      message: 'User profile retrieved',
      data: {
        user_id: user.id,
        is_new_user: false,
        has_completed_onboarding: user.onboardingCompleted,
        language: user.language,
        name: user.name ?? null,
        avatar_url: user.avatarUrl ?? null,
        access_mode: user.accessMode ?? null,
        gender: user.gender ?? null,
        sexual_orientation: user.sexualOrientation ?? null,
        birth_date: birthData?.birthDate ?? null,
        birth_time_knowledge: birthTime.knowledge,
        birth_hour: birthTime.hour,
        birth_minute: birthTime.minute,
        interests: interests.map((interest) => interest.interestKey),
        reading_voice: user.preferredInterpretationStyle ?? null,
        reading_length: user.preferredInterpretationLength ?? null,
        is_pro: isPro,
        consent_accepted: this.hasRequiredConsent(consents),
      },
    };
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
      default_language: 'en',
      min_app_version: '1.0.0',
      feature_flags: {},
    };
  }

  private mapBirthTime(birthTime?: string): {
    knowledge: 'known' | 'unknown' | null;
    hour: number | null;
    minute: number | null;
  } {
    if (birthTime === undefined) {
      return { knowledge: null, hour: null, minute: null };
    }

    if (!birthTime) {
      return { knowledge: 'unknown', hour: null, minute: null };
    }

    const [hour, minute] = birthTime.split(':').map(Number);
    return {
      knowledge: 'known',
      hour: Number.isFinite(hour) ? hour : null,
      minute: Number.isFinite(minute) ? minute : null,
    };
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
