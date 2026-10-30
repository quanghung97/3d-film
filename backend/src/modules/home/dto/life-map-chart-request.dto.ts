import { ApiPropertyOptional } from '@nestjs/swagger';
import { IsEnum, IsIn, IsOptional } from 'class-validator';
import { Language } from '@common/enums';

export class LifeMapChartRequestDto {
  @ApiPropertyOptional({
    enum: Language,
    description: 'Content language; defaults to the saved account language.',
  })
  @IsOptional()
  @IsEnum(Language, { message: 'VAL-001' })
  language?: Language;

  @ApiPropertyOptional({
    enum: ['vedic', 'western'],
    description:
      'Must match the saved chart mode; defaults to that chart mode.',
  })
  @IsOptional()
  @IsIn(['vedic', 'western'], { message: 'VAL-001' })
  mode?: 'vedic' | 'western';
}
