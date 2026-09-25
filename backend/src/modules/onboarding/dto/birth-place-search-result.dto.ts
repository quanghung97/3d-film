import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';

/** A geocoded place candidate returned by the birthplace search endpoint. */
export class BirthPlaceSearchResultDto {
  @ApiProperty({ example: 123456 })
  placeId!: number;

  @ApiProperty({ example: 'Tiên Điền, Hà Tĩnh, Việt Nam' })
  displayName!: string;

  @ApiProperty({ example: 18.4806 })
  latitude!: number;

  @ApiProperty({ example: 105.7512 })
  longitude!: number;

  @ApiProperty({ example: 'Asia/Ho_Chi_Minh' })
  timezone!: string;

  @ApiPropertyOptional({ example: 'Tiên Điền' })
  city?: string;

  @ApiPropertyOptional({ example: 'Việt Nam' })
  country?: string;
}
