import { Injectable } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';

import { DeviceToken } from '../entities/device-token.entity';
import { DevicePlatform } from '../enums';

@Injectable()
export class DeviceTokenService {
  constructor(private readonly em: EntityManager) {}

  async register(
    userId: string,
    token: string,
    platform: DevicePlatform,
  ): Promise<DeviceToken> {
    const existing = await this.em.findOne(DeviceToken, { token });

    if (existing) {
      existing.userId = userId;
      existing.platform = platform;
      existing.lastUsedAt = new Date();
      await this.em.flush();
      return existing;
    }

    const dt = this.em.create(
      DeviceToken,
      { userId, token, platform, lastUsedAt: new Date() },
      { partial: true },
    );
    this.em.persist(dt);
    await this.em.flush();
    return dt;
  }

  async unregister(userId: string, token: string): Promise<void> {
    await this.em.nativeDelete(DeviceToken, { userId, token });
  }

  async findByUser(userId: string): Promise<DeviceToken[]> {
    return this.em.find(DeviceToken, { userId });
  }

  async removeDeadTokens(tokens: string[]): Promise<void> {
    if (tokens.length === 0) return;
    await this.em.nativeDelete(DeviceToken, { token: { $in: tokens } });
  }
}
