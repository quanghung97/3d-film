import { Injectable } from '@nestjs/common';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import { EntityManager } from '@mikro-orm/postgresql';

import { AppException } from '@common/exceptions';
import { User } from '@/modules/users/entities/user.entity';
import { UserProfile } from '@/modules/users/entities/user-profile.entity';
import { SELF_DESCRIPTION_MAX, SELF_DESCRIPTION_MIN } from '../constants';
import type { OnboardingDto } from '../dto';
import { UserActionStatus } from '../enums';
import type {
  AppConfigResult,
  DeleteAccountResult,
  OnboardingResult,
} from '../interfaces';

/**
 * Users feature service: onboarding (encrypted 1:1 profile), soft-delete,
 * and the public bootstrap config.
 */
@Injectable()
export class UsersService {
  constructor(
    @InjectPinoLogger(UsersService.name) private readonly logger: PinoLogger,
    private readonly em: EntityManager,
  ) {}

  /**
   * Persist the USER_PROFILE atomically after onboarding. Only self_description
   * is kept; all other personalization fields have been stripped.
   */
  async onboarding(
    userId: string,
    dto: OnboardingDto,
  ): Promise<OnboardingResult> {
    const description = dto.self_description;
    if (description != null) {
      if (
        typeof description !== 'string' ||
        description.length < SELF_DESCRIPTION_MIN ||
        description.length > SELF_DESCRIPTION_MAX
      ) {
        throw new AppException('VAL-004', 400);
      }
    }

    try {
      const profile = await this.em.transactional(async (tx) => {
        // 1:1 upsert — replace any existing profile row for this user so a
        // re-run of onboarding doesn't violate the unique user_id.
        const existing = await tx.findOne(UserProfile, { userId });
        if (existing) {
          await tx.nativeDelete(UserProfile, { userId });
        }

        const created = tx.create(
          UserProfile,
          {
            userId,
            selfDescription: description,
          },
          { partial: true },
        );
        tx.persist(created);
        await tx.flush();
        return created;
      });

      return {
        status: UserActionStatus.ONBOARDING_SAVED,
        profile_id: profile.id,
      };
    } catch (error: unknown) {
      if (error instanceof AppException) {
        throw error;
      }
      const errorMessage =
        error instanceof Error ? (error.stack ?? error.message) : String(error);
      this.logger.error('Failed to save onboarding profile', errorMessage);
      throw new AppException('SRV-001', 500);
    }
  }

  /**
   * Soft-delete the account (30-day undelete window). Loads the managed USER
   * and sets `deletedAt` so the `updatedAt` audit hook fires; the global
   * softDelete filter hides the row thereafter.
   */
  async deleteAccount(userId: string): Promise<DeleteAccountResult> {
    const user = await this.em.findOne(User, { id: userId });
    if (user) {
      user.deletedAt = new Date();
      await this.em.flush();
    }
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
}
