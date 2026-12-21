import { Injectable, UnauthorizedException } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';

import { AppException } from '@common/exceptions';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { CustomerChartResolverService } from '@/modules/identity/services/customer-chart-resolver.service';
import { LifeMapService } from '@/modules/life-map/services/life-map.service';
import { User } from '@/modules/users/entities/user.entity';
import { UsersService } from '@/modules/users/services/users.service';
import type { CanonicalUserSnapshot } from '@/modules/users/interfaces';
import type { PartnerGender } from '@/modules/vedic/interfaces';

import { UserOnboarding } from '../entities/user-onboarding.entity';
import type { CompleteBirthTimeDto } from '../dto';

/**
 * Same collapse as `onboarding.service.ts` / `rectification.service.ts`:
 * `USER.gender` → the partner API's `PartnerGender`. Both existing copies are
 * module-private, so this one-liner is repeated rather than coupling modules.
 */
function mapGender(gender?: string): PartnerGender {
  return gender === 'male' || gender === 'female' ? gender : 'other';
}

/**
 * Completes the missing birth time of a legacy journal user (onboarding done,
 * no verified chart): stores the time (and the place, when its coordinates were
 * never captured), rebuilds a verified chart and unlocks `life_map`. Mirrors
 * `RectificationService.apply` without a rectification session.
 */
@Injectable()
export class LegacyBirthTimeService {
  constructor(
    private readonly em: EntityManager,
    private readonly identity: CustomerChartResolverService,
    private readonly lifeMap: LifeMapService,
    private readonly users: UsersService,
  ) {}

  async completeBirthTime(
    userId: string,
    dto: CompleteBirthTimeDto,
  ): Promise<CanonicalUserSnapshot> {
    const user = await this.em.findOne(User, { id: userId });
    if (!user) {
      throw new UnauthorizedException('No valid JWT token provided');
    }
    // Users still inside the checkpoint flow must use `PATCH onboarding`.
    if (!user.onboardingCompleted) {
      throw new AppException('RES-002', 409);
    }

    const birthData = await this.em.findOne(BirthData, {
      ownerUserId: userId,
    });
    if (
      user.accessMode === 'life_map' &&
      birthData?.timeVerified &&
      birthData.birthTime &&
      birthData.customerId &&
      birthData.chartId
    ) {
      throw new AppException('RES-002', 409);
    }

    const place = [
      dto.birth_city,
      dto.timezone,
      dto.birth_latitude,
      dto.birth_longitude,
    ];
    const providedPlaceFields = place.filter((value) => value != null).length;
    if (providedPlaceFields !== 0 && providedPlaceFields !== place.length) {
      throw new AppException('VAL-001', 400);
    }
    if (!birthData) {
      throw new AppException('VAL-001', 400);
    }
    if (providedPlaceFields > 0) {
      // Flushed before the rebuild: `updateBirthTime` reads the coordinates
      // back from the database.
      birthData.birthCity = dto.birth_city;
      birthData.timezone = dto.timezone;
      birthData.latitude = dto.birth_latitude;
      birthData.longitude = dto.birth_longitude;
      await this.em.flush();
    } else if (birthData.latitude == null || birthData.longitude == null) {
      throw new AppException('VAL-001', 400);
    }

    try {
      await this.identity.updateBirthTime(
        userId,
        {
          birthTime: dto.birth_time,
          gender: mapGender(user.gender),
          mode: user.conversationMode,
        },
        (em) => this.lifeMap.invalidateInterpretations(userId, em),
      );
    } catch {
      throw new AppException('SRV-001', 500);
    }

    user.accessMode = 'life_map';
    const onboarding = await this.em.findOne(UserOnboarding, { userId });
    if (onboarding) {
      onboarding.birthTimeKnown = true;
      onboarding.entryMode = 'life_map';
    }
    await this.em.flush();

    // Fire-and-forget AHA_MOMENT generation, isolated like rectification.
    void this.lifeMap.generateAhaMoment(userId).catch(() => undefined);

    return this.users.getCanonicalSnapshot(userId);
  }
}
