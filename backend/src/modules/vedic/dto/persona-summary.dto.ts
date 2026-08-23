import { ApiProperty } from '@nestjs/swagger';

/** GET /vedic/personas response — one entry in the core-vedic persona
 *  catalog (verbatim mirror of the SDK `PersonaSummary`). */
export class PersonaSummaryDto {
  @ApiProperty({ example: 'digital-soulmate' })
  id!: string;

  @ApiProperty({ example: 'Digital Soulmate' })
  label!: string;

  @ApiProperty({
    example: 'A warm, intuitive guide for your life-map journey.',
  })
  description!: string;
}
