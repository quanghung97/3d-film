import { ApiProperty } from '@nestjs/swagger';

import type {
  LocalizedChartSignature,
  PartnerChartResult,
} from '@/modules/vedic/interfaces';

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

  @ApiProperty({
    type: 'array',
    items: {
      type: 'object',
      required: ['id', 'kind', 'insight', 'question', 'evidence'],
      properties: {
        id: { type: 'string' },
        kind: {
          type: 'string',
          enum: [
            'house_cluster',
            'ascendant',
            'ascendant_segment',
            'relationship_pattern',
            'house_influence',
          ],
        },
        insight: { type: 'string' },
        question: { type: 'string' },
        evidence: { type: 'object', additionalProperties: true },
      },
    },
    description:
      'Core-owned signatures in the current user language; empty for provisional or unavailable charts and legacy results',
  })
  signatures!: LocalizedChartSignature[];
}
