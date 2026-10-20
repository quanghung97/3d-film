import { Injectable } from '@nestjs/common';
import { I18nService } from 'nestjs-i18n';
import type {
  BasicInfoCatalog,
  BasicInfoGroup,
  BasicInfoLanguage,
  BasicInfoMode,
  BasicInfoQuery,
  BasicInfoSource,
} from '../interfaces';

@Injectable()
export class VedicBasicInfoService {
  private readonly cache = new Map<string, BasicInfoSource>();

  constructor(private readonly i18n: I18nService) {}

  getCatalog(
    group: BasicInfoGroup,
    query: BasicInfoQuery<number | string>,
    language: BasicInfoLanguage,
  ): BasicInfoCatalog {
    const source = this.source(query.mode, language)[group];
    const ids = [...new Set(query.ids ?? Object.keys(source))];
    return {
      mode: query.mode,
      language,
      items: ids.map((id) => {
        const item = source[id];
        return {
          id: group === 'planets' ? id : Number(id),
          name: item.name,
          meaning: item.meaning,
          ...(group === 'mansions'
            ? {
                segments: Object.entries(item.segments!).map(
                  ([number, meaning]) => ({ number: Number(number), meaning }),
                ),
              }
            : {}),
        };
      }),
    };
  }

  private source(
    mode: BasicInfoMode,
    language: BasicInfoLanguage,
  ): BasicInfoSource {
    const key = `${mode}:${language}`;
    let source = this.cache.get(key);
    if (!source) {
      source = this.i18n.translate<string, BasicInfoSource>(
        `basic-info-${mode}`,
        {
          lang: language,
        },
      );
      this.cache.set(key, source);
    }
    return source;
  }
}
