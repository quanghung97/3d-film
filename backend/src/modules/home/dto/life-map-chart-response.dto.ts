import { ApiProperty } from '@nestjs/swagger';

import type { PartnerChartResult } from '@/modules/vedic/interfaces';

/** `GET /home/lifemap/chart` — the authenticated user's stored chart. */
export class LifeMapChartResponseDto {
  @ApiProperty({
    nullable: true,
    type: 'object',
    additionalProperties: true,
    description:
      'The stored partner chart result, or null when chart data is unavailable',
  })
  chartResult!: PartnerChartResult | null;
}
