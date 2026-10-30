import { ApiProperty } from '@nestjs/swagger';
import { IsEnum } from 'class-validator';

import { Language } from '@common/enums';

/** Account content language; the application's available UI locales may be narrower. */
export class UpdateUserLanguageDto {
  @ApiProperty({ enum: Language, example: Language.EN })
  @IsEnum(Language, { message: 'VAL-001' })
  language!: Language;
}
