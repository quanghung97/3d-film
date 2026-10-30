import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';

import { WesternEquivalentAspectType } from '../enums';

/**
 * One transit-transit Parashara Drishti aspect cycle, as served to clients.
 *
 * Every field except [westernEquivalentAspectType] and [aspectSource] is a
 * passthrough of the partner's `PanchangaAspect` (`@/modules/vedic/interfaces`).
 * Those two are derived here for display only — see the enum's doc comment.
 */
export class TransitAspectDto {
  @ApiProperty({
    example: 'Saturn:Venus:7th House',
    description: 'Partner identity for the pair + aspect, stable per cycle',
  })
  pairKey!: string;

  @ApiProperty({ example: 'Saturn' })
  aspectingPlanet!: string;

  @ApiProperty({ example: 'Venus' })
  aspectedPlanet!: string;

  @ApiProperty({
    example: '7th House',
    description:
      'Partner prose for the Drishti. Structured callers want [aspectHouse]',
  })
  aspectType!: string;

  @ApiProperty({
    example: 7,
    description:
      'Whole-sign Drishti house. The structured form of [aspectType]; render and localize from this, not the prose string',
  })
  aspectHouse!: number;

  @ApiProperty({
    enum: WesternEquivalentAspectType,
    example: WesternEquivalentAspectType.OPPOSITION,
    description:
      'Display-level Western equivalent DERIVED from [aspectHouse]. NOT a longitude-based Western aspect calculation — the timings and orb below remain Drishti values',
  })
  westernEquivalentAspectType!: WesternEquivalentAspectType;

  @ApiProperty({
    example: 'PARASHARA_DRISHTI',
    description:
      'Provenance of this row. Marks [westernEquivalentAspectType] as derived, not engine-calculated',
  })
  aspectSource!: string;

  @ApiProperty({ example: '2026-09-21T00:56:00.000Z' })
  entryAtUtc!: string;

  @ApiProperty({ example: '2026-09-21T07:56:00+07:00' })
  entryAtLocal!: string;

  @ApiProperty({
    example: '2026-09-21T02:50:00.000Z',
    description:
      'Exact DRISHTI moment — not the exact moment of a Western aspect',
  })
  exactAtUtc!: string;

  @ApiProperty({ example: '2026-09-21T09:50:00+07:00' })
  exactAtLocal!: string;

  @ApiProperty({ example: '2026-09-21T04:45:00.000Z' })
  exitAtUtc!: string;

  @ApiProperty({ example: '2026-09-21T11:45:00+07:00' })
  exitAtLocal!: string;

  @ApiProperty({ example: 'Asia/Ho_Chi_Minh' })
  timezone!: string;

  @ApiProperty({
    example: 0.0000567,
    description: 'Drishti orb in degrees, straight from the partner',
  })
  orb!: number;

  @ApiProperty({ example: false })
  aspectingRetrograde!: boolean;

  @ApiProperty({ example: true })
  aspectedRetrograde!: boolean;

  @ApiProperty({ example: 'Aries' })
  aspectingSign!: string;

  @ApiProperty({ example: 'Libra' })
  aspectedSign!: string;

  @ApiPropertyOptional({
    example: '### Transit\n\nA **Markdown** description of this aspect.',
    description: 'Partner-provided Markdown description of the transit',
  })
  description?: string;
}
