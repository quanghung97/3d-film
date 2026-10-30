import { ApiPropertyOptional } from '@nestjs/swagger';
import { IsEnum, IsOptional } from 'class-validator';

import { Language } from '@common/enums';

export class UpcomingTransitsQueryDto {
  @ApiPropertyOptional({
    enum: Language,
    description:
      'App content language. Overrides the saved user language; defaults to the supported saved language, then English.',
  })
  @IsOptional()
  @IsEnum(Language)
  language?: Language;
}
