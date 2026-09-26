import { Injectable, UnauthorizedException } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';

import { User } from '@/modules/users/entities/user.entity';
import {
  NotificationPreferencesDto,
  UpdateNotificationPreferencesDto,
} from '../dto';

/** Reads and updates the account-level push delivery preference. */
@Injectable()
export class NotificationPreferenceService {
  constructor(private readonly em: EntityManager) {}

  async get(userId: string): Promise<NotificationPreferencesDto> {
    const user = await this.findUser(userId);
    return this.toDto(user.pushNotificationsEnabled);
  }

  async update(
    userId: string,
    dto: UpdateNotificationPreferencesDto,
  ): Promise<NotificationPreferencesDto> {
    const user = await this.findUser(userId);
    user.pushNotificationsEnabled = dto.push_notifications_enabled;
    await this.em.flush();
    return this.toDto(user.pushNotificationsEnabled);
  }

  /**
   * Checks the preference at send time so an already queued job cannot bypass
   * a preference change made after its notification was persisted.
   */
  async canReceivePush(userId: string): Promise<boolean> {
    const user = await this.em.findOne(
      User,
      { id: userId },
      { fields: ['pushNotificationsEnabled'] },
    );
    return user?.pushNotificationsEnabled ?? false;
  }

  private async findUser(userId: string): Promise<User> {
    const user = await this.em.findOne(User, { id: userId });
    if (!user) {
      throw new UnauthorizedException('No valid JWT token provided');
    }
    return user;
  }

  private toDto(enabled: boolean): NotificationPreferencesDto {
    return { push_notifications_enabled: enabled };
  }
}
