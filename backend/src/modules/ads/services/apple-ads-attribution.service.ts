import { EntityManager } from '@mikro-orm/postgresql';
import { Injectable } from '@nestjs/common';
import { AppleAdsAttribution } from '../entities/apple-ads-attribution.entity';
import { AppleAdServicesClient } from './apple-ad-services-client.service';

@Injectable()
export class AppleAdsAttributionService {
  constructor(
    private readonly em: EntityManager,
    private readonly apple: AppleAdServicesClient,
  ) {}

  async record(
    userId: string,
    installationId: string,
    token: string,
  ): Promise<void> {
    if (
      await this.em.findOne(
        AppleAdsAttribution,
        { installationId },
        { fields: ['id'] },
      )
    ) {
      return;
    }
    const attribution = await this.apple.exchange(token);
    await this.em.upsert(
      AppleAdsAttribution,
      { installationId, userId, ...attribution },
      { onConflictFields: ['installationId'], onConflictAction: 'ignore' },
    );
  }
}
