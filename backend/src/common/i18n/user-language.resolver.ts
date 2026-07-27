import { ExecutionContext, Injectable } from '@nestjs/common';
import { I18nResolver } from 'nestjs-i18n';
import { Language } from '@common/enums';

const LANGUAGE_VALUES = Object.values(Language) as string[];

@Injectable()
export class UserLanguageResolver implements I18nResolver {
  resolve(context: ExecutionContext): string | undefined {
    const req = context
      .switchToHttp()
      .getRequest<{ user?: { language?: string } }>();
    const lang = req.user?.language;
    if (lang !== undefined && LANGUAGE_VALUES.includes(lang)) {
      return lang;
    }
    return undefined;
  }
}
