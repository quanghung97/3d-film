import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsBoolean, IsIn, IsOptional } from 'class-validator';

export class ChartFilmDto {
  @ApiProperty({ enum: ['en', 'vi'] })
  @IsIn(['en', 'vi'])
  locale!: 'en' | 'vi';

  @ApiPropertyOptional({ default: false })
  @IsOptional()
  @IsBoolean()
  retry?: boolean;
}
