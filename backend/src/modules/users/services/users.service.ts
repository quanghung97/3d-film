import { Injectable, NotFoundException } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';

import { User } from '@/modules/users/entities/user.entity';
import { UserActionStatus } from '../enums';
import type { AppConfigResult, DeleteAccountResult } from '../interfaces';

/**
 * Users feature service: soft-delete and the public bootstrap config.
 */
@Injectable()
export class UsersService {
  constructor(private readonly em: EntityManager) {}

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
}
