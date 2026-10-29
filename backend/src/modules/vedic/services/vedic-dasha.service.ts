import { Injectable } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';

import { AppException } from '@common/exceptions';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { User } from '@/modules/users/entities/user.entity';
import type { PratyantardashaDto } from '../dto';
import type { PratyantardashaResult } from '../interfaces';
import { VedicRestError } from './vedic-rest-client.service';
import { VedicPeriodCacheService } from './vedic-period-cache.service';
import { resolvePeriodLanguage } from '../helpers/period-meanings.helper';

/** Computes periods using only the authenticated user's saved natal chart. */
@Injectable()
export class VedicDashaService {
  constructor(
    private readonly em: EntityManager,
    private readonly periods: VedicPeriodCacheService,
  ) {}

  async computePratyantardasha(
    userId: string,
    dto: PratyantardashaDto,
  ): Promise<PratyantardashaResult> {
    const [birthData, user] = await Promise.all([
      this.em.findOne(
        BirthData,
        { ownerUserId: userId },
        {
          fields: [
            'chartId',
            'chartResultExpiresAt',
            'birthTime',
            'timeVerified',
          ],
        },
      ),
      this.em.findOne(
        User,
        { id: userId },
        { fields: ['language', 'accessMode'] },
      ),
    ]);
    if (
      user?.accessMode !== 'life_map' ||
      birthData?.timeVerified !== true ||
      !birthData.birthTime
    ) {
      throw new AppException('AUTH-003', 401);
    }
    try {
      return await this.periods.computePratyantardasha(
        {
          antarPlanet: dto.antarPlanet,
          antarStartDate: dto.antarStartDate,
          antarEndDate: dto.antarEndDate,
          ...(dto.mode === undefined ? {} : { mode: dto.mode }),
          ...(birthData?.chartId ? { chartId: birthData.chartId } : {}),
        },
        birthData?.chartId
          ? {
              userId,
              language: dto.language ?? resolvePeriodLanguage(user?.language),
              accountLanguage: resolvePeriodLanguage(user?.language),
              chartResultExpiresAt: birthData.chartResultExpiresAt,
            }
          : undefined,
      );
    } catch (error) {
      if (!(error instanceof VedicRestError)) throw error;
      if (error.status === 400) throw new AppException('VAL-001', 400);
      if (error.status === 429) throw new AppException('QUOTA-001', 429);
      // The partner key is server-owned, so upstream auth failures are gateway errors.
      throw new AppException('SRV-001', error.status === 504 ? 504 : 502);
    }
  }
}
